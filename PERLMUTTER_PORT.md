# CTSM 5.1 Perlmutter CPU port log

This log tracks one tested checkpoint per Git commit. The port uses the older
CIME 5.8.32 configuration in this checkout. Case directories and model output
live outside the source tree.

| Phase | Goal | Status |
| --- | --- | --- |
| 1 | Define the CPU machine and create a CIME case | Complete |
| 2 | Fetch required externals and build the smoke-test case | Pending |
| 3 | Run and inspect a two-day global CLM5 SP smoke test | Pending |
| 4 | Build and run a science-supported 1850 SP case with MOSART | Pending |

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

**Known follow-up:** This checkout lacks its required external component
directories, which phase 2 must fetch. The configured CPRNC executable is
also absent until built. `create_newcase` warns that its hostname probe picks
`UA-puma`, whose existing hostname regex matches the Perlmutter login node;
the explicit `--machine perlmutter-cpu` selects the intended configuration.
The login environment's Python 3.13 fails to import this CIME release's
`imp` dependency, so CIME commands currently use Python 3.11 explicitly.

## Phase 2: dependency checkout and build

Pending.

## Phase 3: two-day global SP smoke test

Pending.

## Phase 4: 1850 SP case with MOSART

Pending.
