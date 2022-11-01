#!/bin/bash
./xmlchange JOB_WALLCLOCK_TIME=20:00:00
./xmlchange RUN_TYPE=startup
./xmlchange RUN_STARTDATE="2005-01-01"
./xmlchange STOP_N=15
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
./xmlchange DATM_CLMNCEP_YR_END=2020
./xmlchange CCSM_BGC=CO2A,CLM_CO2_TYPE=diagnostic
echo "finidat='/home/u32/tianyihu/CTSM_SONG/case_run/1x1_US-WKG_hist_amf/1x1_US-WKG_final_amf.clm2.r.2155-01-01-00000.nc'" >> user_nl_clm
cat >> user_nl_datm <<EOF
dtlimit = 1.5,1.5,1.5,1.5
fillalgo = "nn", "nn", "nn","nn"
fillmask = "nomask", "nomask", "nomask","nomask"
fillread = "NOT_SET", "NOT_SET", "NOT_SET", "NOT_SET"
fillwrite = "NOT_SET", "NOT_SET", "NOT_SET","NOT_SET"
mapalgo = "nn", "nn", "nn","nn"
mapmask = "nomask", "nomask", "nomask","nomask"
mapread = "NOT_SET", "NOT_SET", "NOT_SET","NOT_SET"
mapwrite = "NOT_SET", "NOT_SET", "NOT_SET","NOT_SET"
readmode = "single", "single", "single","single"
streams = "datm.streams.txt.CLM1PT.CLM_USRDAT 2005 2005 2020",
      "datm.streams.txt.presaero.clim_2000 1 2000 2000",
      "datm.streams.txt.topo.observed 1 1 1",
      "datm.streams.txt.co2tseries 1750 1750 2015"
taxmode = "cycle", "cycle", "cycle","extend"
tintalgo = "nearest", "linear", "lower","linear"
EOF
