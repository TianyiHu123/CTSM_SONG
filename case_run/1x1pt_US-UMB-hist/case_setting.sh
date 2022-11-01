#!/bin/bash

export CTSMROOT=/home/u22/chopinsong/CTSM_SONG
export SITE=US-UMB-spinup2
export MYCASE=$CTSMROOT/case_run/1x1pt_$SITE-hist
export CIMEROOT=/home/u22/chopinsong/CTSM_SONG/cime
export MYDATAFILES=/xdisk/chopinsong/chopinsong/CTSM_inputdata/lnd/clm2/mydatafiles

./xmlchange JOB_WALLCLOCK_TIME=01:00:00
./xmlchange MPILIB="openmpi"
#customrize path of input forcing data: copy and then modify the path in user_xxx files
#cp CaseDocs/datm.streams.txt.CLM1PT.CLM_USRDAT user_datm.streams.txt.CLM1PT.CLM_USRDAT
./xmlchange DIN_LOC_ROOT_CLMFORC=$MYDATAFILES
./xmlchange CLM_BLDNML_OPTS="-bgc bgc -mask navy -no-crop"
./xmlchange CLM_NML_USE_CASE=1850_control
#setting for the second normal spinup case
./xmlchange RUN_TYPE=branch

cp /groups/chopinsong/CTSM_projects/1x1pt_$SITE/run/rpointer.atm /$MYCASE
cp /groups/chopinsong/CTSM_projects/1x1pt_$SITE/run/rpointer.drv /$MYCASE
cp /groups/chopinsong/CTSM_projects/1x1pt_$SITE/run/rpointer.lnd /$MYCASE
