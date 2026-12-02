# CTSM 5.1 Perlmutter CPU port log

This log tracks one tested checkpoint per Git commit. The port uses the older
CIME 5.8.32 configuration in this checkout. Case directories and model output
live outside the source tree.

| Phase | Goal | Status |
| --- | --- | --- |
| 1 | Define the CPU machine and create a CIME case | Complete |
| 2 | Build the smoke-test case with its bundled components | Complete |
| 3 | Run and inspect a two-day global CLM5 SP smoke test | Complete |
| 4 | Fetch MOSART, then build and run a science-supported 1850 SP case | Complete |

## How to run CTSM with this port

### What changed

The `perlmutter-cpu` entries in the legacy CIME `config_machines.xml`,
`config_compilers.xml`, and `config_batch.xml` select Perlmutter CPU nodes,
GNU 12.3, Cray MPICH and compiler wrappers, parallel NetCDF, the shared CESM
input tree, and Slurm account `m4803`. The reusable DATM stream at
`porting/perlmutter/user_datm.streams.txt.topo.observed` points to the exact
topography file present in E3SM's shared input tree. The CLM science source
was not changed. Cases and model output are written to shared scratch outside
this checkout.

This CIME release needs Python 3.11 for its commands; the login environment's
Python 3.13 fails on its `imp` import. Always specify
`--machine perlmutter-cpu`, because the existing `UA-puma` hostname expression also
matches Perlmutter login nodes. Set `CTSM_ACCOUNT` to your CPU allocation if
it differs from `m4803`.

### Two-day global SP smoke test

Run these commands on a Perlmutter login node, choosing a new `CASE_ROOT`:

```bash
CTSM_ROOT=/pscratch/sd/t/tianyihu/CTSM_SONG
CTSM_ACCOUNT=m4803
CASE_ROOT=$PSCRATCH/ctsm_cases/my_pm_cpu_sp
mkdir -p "$PSCRATCH/ctsm_cases"

cd "$CTSM_ROOT"
/usr/bin/python3.11 cime/scripts/create_newcase \
  --case "$CASE_ROOT" --machine perlmutter-cpu \
  --compiler gnu --mpilib mpich --project "$CTSM_ACCOUNT" \
  --compset I2000Clm50SpRs --res f19_g17 --driver mct \
  --pecount 16 --queue debug --walltime 00:20:00 --run-unsupported

cd "$CASE_ROOT"
/usr/bin/python3.11 ./case.setup
/usr/bin/python3.11 ./xmlchange STOP_OPTION=ndays,STOP_N=2,RESUBMIT=0,DOUT_S=FALSE
cp "$CTSM_ROOT/porting/perlmutter/user_datm.streams.txt.topo.observed" .
printf '%s\n' 'hist_nhtfrq = -24' 'hist_mfilt = 1' >> user_nl_clm
/usr/bin/python3.11 ./preview_namelists
/usr/bin/python3.11 ./check_input_data
```

Build on a CPU compute node:

```bash
sbatch -A "$CTSM_ACCOUNT" -C cpu -q debug -N 1 -n 1 -c 8 -t 00:30:00 \
  --chdir="$CASE_ROOT" --output="$CASE_ROOT/build.%j.out" \
  --wrap='/usr/bin/python3.11 ./case.build'
```

Wait for this job to finish with exit code `0:0`. Then confirm
`BUILD_COMPLETE: TRUE` and submit the model run:

```bash
/usr/bin/python3.11 ./xmlquery BUILD_COMPLETE
/usr/bin/python3.11 ./case.submit
```

`case.submit` prints the run job ID. After it completes, check `CaseStatus`
for `model execution success` and inspect the CLM history and restart files
in `$PSCRATCH/ctsm_scratch/my_pm_cpu_sp/run`:

```bash
tail -20 CaseStatus
ls "$PSCRATCH/ctsm_scratch/my_pm_cpu_sp/run/"*.clm2.h0.*.nc
```

The two-day test used debug QOS; select regular QOS and an appropriate
walltime for longer runs.

### Active MOSART variant

Fetch the external source before creating the case:

```bash
cd "$CTSM_ROOT"
/usr/bin/python3.11 manage_externals/checkout_externals mosart
```

Choose a new case path and use `--compset I1850Clm50Sp` in the
`create_newcase` command above. This compset is science-supported at
`f19_g17`, so omit `--run-unsupported`. Follow the same setup, DATM stream,
daily history, build, and submit steps. For the short port check, add
`CLM_FORCE_COLDSTART=on` to the `xmlchange` command because the requested
1850 initial-state file is absent from the shared input trees:

```bash
/usr/bin/python3.11 ./xmlchange STOP_OPTION=ndays,STOP_N=2,RESUBMIT=0,DOUT_S=FALSE,CLM_FORCE_COLDSTART=on
```

The 1850 compset defaults to model date `0001-01-01`. A science experiment
needs a deliberate start date, forcing choice, and spun-up initial state or
spin-up procedure; the two-day cold-start run recorded in Phase 4 verifies
the port only.

## Phase 1: machine configuration and case setup

**Date:** 2026-12-02

**Changes:** Added `perlmutter-cpu` to the legacy CIME machine, GNU compiler,
and Slurm batch XML files. The machine selects CPU nodes, Cray MPICH and I/O
modules, GNU 12.3, Python 3.11, the shared CESM input data, and the `m4803`
CPU account. The compiler entry uses Cray's `cc`, `CC`, and `ftn` wrappers.

**Validation:** The three XML files parsed, `query_config` recognized the new
machine, and `git diff --check` passed. A temporary case was created at
`/tmp/ctsm_pm_phase1_tianyihu_20261202c` with:

```bash
/usr/bin/python3.11 cime/scripts/create_newcase \
  --case /tmp/ctsm_pm_phase1_tianyihu_20261202c \
  --machine perlmutter-cpu --compiler gnu --mpilib mpich --project m4803 \
  --compset I2000Clm50SpRs --res f19_g17 --driver mct \
  --pecount 16 --queue debug --walltime 00:20:00 --run-unsupported
```

`case.setup` and `preview_run` passed. The preview requests one CPU node,
16 MPI tasks, one thread per task, 20 minutes in debug QOS, and `m4803`; it
launches with `srun --label -n 16 --cpu-bind=cores`. Generated make and CMake
macros use `ftn`, the Cray NetCDF and PnetCDF prefixes, and the same linker
libraries. The generated Slurm script contains `#SBATCH -C cpu`.

**Summary:** CIME can create and set up the chosen global CLM5 SP case on the
new machine. The build and model run remain untested.

**Known follow-up:** This checkout lacks external component directories. The
SP smoke case uses bundled stub components, while the MOSART case in phase 4
will need an external checkout. The configured CPRNC executable is also absent
until built. `create_newcase` warns that its hostname probe picks
`UA-puma`, whose existing hostname regex matches the Perlmutter login node;
the explicit `--machine perlmutter-cpu` selects the intended configuration.
The login environment's Python 3.13 fails to import this CIME release's
`imp` dependency, so CIME commands currently use Python 3.11 explicitly.

## Phase 2: global SP build

**Date:** 2026-12-02

**Changes:** Created a persistent case at
`/pscratch/sd/t/tianyihu/ctsm_cases/pm_cpu_sp_smoke_2000` using the phase-one
case settings. No source or machine configuration change was needed.

**Validation:** `case.setup` passed. A build was submitted on one CPU node
with eight allocated build CPUs. The first regular-QOS job (`62412540`) was
canceled while still pending for resources. The debug-QOS job (`62412623`)
completed in 1 minute 33 seconds with exit code 0:

```bash
sbatch -A m4803 -C cpu -q debug -N 1 -n 1 -c 8 -t 00:30:00 \
  -J ctsm_pm_build \
  -o /pscratch/sd/t/tianyihu/ctsm_cases/pm_cpu_sp_smoke_2000/build.%j.out \
  --wrap='cd /pscratch/sd/t/tianyihu/ctsm_cases/pm_cpu_sp_smoke_2000 && /usr/bin/python3.11 ./case.build'
```

CIME reported `MODEL BUILD HAS FINISHED SUCCESSFULLY` and
`BUILD_COMPLETE=TRUE`. The 25 MB executable is at
`/pscratch/sd/t/tianyihu/ctsm_scratch/pm_cpu_sp_smoke_2000/bld/cesm.exe`.
The final link succeeded. The build emitted nonfatal compiler warnings,
including an unused `finclude` search directory in the driver build.

**Summary:** The MCT global SP case compiles with GNU 12.3, Cray MPICH, and
the selected I/O modules. It uses the bundled stub runoff and glacier
components, so external checkout is deferred until the MOSART case.

## Phase 3: two-day global SP smoke test

**Date:** 2026-12-02

**Changes:** In the persistent smoke case, set `STOP_N=2`, kept
`STOP_OPTION=ndays` and `RESUBMIT=0`, and set `DOUT_S=FALSE`. Added
`hist_nhtfrq=-24` and `hist_mfilt=1` to the case's `user_nl_clm` so each day
has a history file. The shared CESM input tree lacks one DATM topography file.
Added the reusable `porting/perlmutter/user_datm.streams.txt.topo.observed`
override, copied it into the case, and pointed both domain and field paths to
the exact file already present in E3SM's shared input tree.

**Validation:** The first `check_input_data` found only
`topodata_0.9x1.25_USGS_070110_stream_c151201.nc` missing. After
`preview_namelists` applied the stream override, `check_input_data` passed.
`case.submit` passed its own input check and submitted Slurm job `62412776`.
Slurm reported `COMPLETED`, elapsed `00:01:32`, exit code `0:0`; CIME's
`CaseStatus` recorded `model execution success` and `case.run success`.

The run directory contains daily CLM history files dated January 1, 2, and 3
of 2000, plus CLM, coupler, and DATM restart files dated January 3. The final
restart date agrees with two simulated days from `RUN_STARTDATE=2000-01-01`.

**Summary:** The port completes a two-day global CLM5 SP run on one
Perlmutter CPU node with 16 MPI tasks. The exact output remains in
`/pscratch/sd/t/tianyihu/ctsm_scratch/pm_cpu_sp_smoke_2000/run`.

## Phase 4: 1850 SP case with MOSART

**Date:** 2026-12-02

**Changes:** Fetched the pinned `mosart1_0_38` external with
`manage_externals/checkout_externals mosart`. Created
`/pscratch/sd/t/tianyihu/ctsm_cases/pm_cpu_sp_1850_mosart` using the
science-supported `I1850Clm50Sp` compset at `f19_g17`, MCT, GNU, Cray MPICH,
and 16 MPI tasks. Reused the case-local DATM topography override. Set a
two-day stop, disabled short-term archiving, and requested daily CLM history.

The shared CESM and E3SM trees lack the initial state requested by this
compset: `clmi.I1850Clm50Sp.0181-01-01.0.9x1.25_gx1v7_simyr1850_c200806.nc`.
For this port check, set `CLM_FORCE_COLDSTART=on`; `preview_namelists` and
`check_input_data` then passed.

**Validation:** Slurm build job `62413006` completed in 1 minute 37 seconds
with exit code `0:0`. CIME reported `MODEL BUILD HAS FINISHED SUCCESSFULLY`
and `BUILD_COMPLETE=TRUE`; the build included the active MOSART library.
`case.submit` passed its input check. Run job `62413062` completed in 44
seconds with exit code `0:0`, and CIME recorded `model execution success` and
`case.run success`. The run wrote three daily CLM history files, a CLM
restart, and a MOSART restart and restart-history file.

**Summary:** The legacy CTSM checkout now builds and runs a global CLM5 SP
case with active MOSART on Perlmutter CPU nodes. The output is in
`/pscratch/sd/t/tianyihu/ctsm_scratch/pm_cpu_sp_1850_mosart/run`.
The compset defaults to `RUN_STARTDATE=0001-01-01`, so the two-day files end
on `0001-01-03`. This cold-start run verifies the port; a science experiment
will need a suitable spun-up initial state or a deliberate spin-up protocol,
its intended calendar and forcing, and a regular-QOS run length.
