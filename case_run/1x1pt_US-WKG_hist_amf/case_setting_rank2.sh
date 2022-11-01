#!/bin/bash
export CTSMROOT=/home/u22/chopinsong/CTSM_SONG
export PREVIOUS_SITE=1x1pt_US-WKG_spinup_amf
export PREVIOUS_CASE=$CTSMROOT/case_run/$PREVIOUS_SITE
cp $PREVIOUS_CASE/case_setting.sh  previous_case_setting_rank1.sh
sh case_setting_rank1.sh

export SITE=US-WKG_spinup_final_amf
export PREVIOUS_SITE=1x1pt_US-WKG_spinup_amf
export MYCASE=$CTSMROOT/case_run/1x1pt_$SITE
export PREVIOUS_RUN=/groups/chopinsong/CTSM_projects/$PREVIOUS_SITE/run
export MYDATAFILES=/xdisk/chopinsong/chopinsong/CTSM_inputdata/lnd/clm2/mydatafile/

cp $PREVIOUS_RUN/rpointer.atm .
cp $PREVIOUS_RUN/rpointer.drv .
cp $PREVIOUS_RUN/rpointer.lnd .
cp $PREVIOUS_RUN/$PREVIOUS_SITE.cpl.r.*.nc .
cp $PREVIOUS_RUN/$PREVIOUS_SITE.clm2.r.*.nc .
cp $PREVIOUS_RUN/$PREVIOUS_SITE.datm.rs1.*.bin .

./xmlchange CLM_ACCELERATED_SPINUP=off 
./xmlchange JOB_WALLCLOCK_TIME=07:00:00

