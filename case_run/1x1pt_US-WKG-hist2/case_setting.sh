#!/bin/bash

export CTSMROOT=/home/u22/chopinsong/CTSM_SONG
export SITE=US-WKG-hist2
export MYCASE=$CTSMROOT/case_run/1x1pt_$SITE
export CIMEROOT=/home/u22/chopinsong/CTSM_SONG/cime
export MYDATAFILES=/xdisk/chopinsong/chopinsong/CTSM_inputdata/lnd/clm2/mydatafiles/

./xmlchange JOB_WALLCLOCK_TIME=01:20:00
./xmlchange MPILIB="openmpi"
#customrize path of input forcing data: copy and then modify the path in user_xxx files
#cp CaseDocs/datm.streams.txt.CLM1PT.CLM_USRDAT user_datm.streams.txt.CLM1PT.CLM_USRDAT

#./xmlchange CLM_BLDNML_OPTS="-bgc bgc -mask navy -no-crop"
