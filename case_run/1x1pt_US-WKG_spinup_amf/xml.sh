#!/bin/bash
./xmlchange JOB_WALLCLOCK_TIME=20:00:00
./xmlchange CLM_ACCELERATED_SPINUP="on"
./xmlchange RUN_TYPE=startup
./xmlchange RUN_STARTDATE="2005-01-01"
./xmlchange STOP_N=120
./xmlchange STOP_OPTION=nyears
./xmlchange STOP_DATE=-999
./xmlchange TPROF_TOTAL=1 
./xmlchange HIST_OPTION=nyears
./xmlchange HIST_N=1
./xmlchange AVGHIST_OPTION=nyears 
./xmlchange AVGHIST_N=1
./xmlchange MPILIB=openmpi
./xmlchange walltime=20:00:00
./xmlchange DEBUG=TRUE
./xmlchange CLM_BLDNML_OPTS="-bgc bgc -mask navy -no-crop"
./xmlchange DATM_CLMNCEP_YR_START=2005
./xmlchange DATM_CLMNCEP_YR_END=2010
./xmlquery -l
echo "taxmode='cycle','cycle','cycle'" >> user_nl_datm
