#!/bin/bash

export CTSMROOT=/home/u22/chopinsong/CTSM_SONG
export SITE=US-WKG_spinup_amf
export MYCASE=$CTSMROOT/case_run/1x1pt_$SITE
export CIMEROOT=/home/u22/chopinsong/CTSM_SONG/cime
export MYDATAFILES=/xdisk/chopinsong/chopinsong/CTSM_inputdata/lnd/clm2/mydatafile/

./xmlchange JOB_WALLCLOCK_TIME=20:00:00
./xmlchange CLM_ACCELERATED_SPINUP="on"
./xmlchange RUN_TYPE=startup
./xmlchange RUN_STARTDATE="2005-01-01"
./xmlchange STOP_N=120
./xmlchange STOP_OPTION=nyears
./xmlchange STOP_DATE=-999
./xmlchange TPROF_TOTAL=1
./xmlchange HIST_OPTION=nyears
./xmlchange HIST_N=50
./xmlchange AVGHIST_OPTION=nyears
./xmlchange AVGHIST_N=50
./xmlchange MPILIB=openmpi
./xmlchange DEBUG=TRUE
./xmlchange DATM_CLMNCEP_YR_START=2005
./xmlchange DATM_CLMNCEP_YR_END=2010
./xmlchange DATM_CLMNCEP_YR_ALIGN=2005
./xmlchange CLM_BLDNML_OPTS="-bgc bgc -mask navy -no-crop"
echo "taxmode='cycle','cycle','cycle'" >> user_nl_datm



