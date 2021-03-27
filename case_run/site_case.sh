#!/bin/bash

export CTSMROOT=/home/u22/chopinsong/CTSM_SONG
export SITE=US-UMB
export MYCASE=$CTSMROOT/case_run/1x1pt_$SITE-spinup2
export CIMEROOT=/home/u22/chopinsong/CTSM_SONG/cime
export MYDATAFILES=/xdisk/chopinsong/chopinsong/CTSM_inputdata/lnd/clm2/mydatafiles/

cd $CIMEROOT/scripts
./create_newcase --user-mods-dir $MYDATAFILES/1x1pt_$SITE --case $MYCASE --res CLM_USRDAT --compset I1PtClm51SpRs --run-unsupported --mach UA-ocelote -q standard
cd $MYCASE
cp $CTSMROOT/case_run/site_setting.sh . 
