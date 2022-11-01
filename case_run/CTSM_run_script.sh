#!/bin/bash

Monitor_job() {

    #Job_id: An array of job id

    local Job_type=$1
    shift
    local Job_id=("$@")
    local n=${#Job_id[@]}

    echo "================Start Monitoring Job===================="
    echo "Job type: $Job_type"
    echo "Job size: $n"
    while true
    do
        Running=0
        Pending=0
        Completed=0
        Failed=0
        for ((i = 0; i < $n; i++))
        do
            State[$i]=$(sacct -j ${Job_id[$i]} | head -n 3 | tail -1 | awk '{print $6}')
            echo "Job $i with State ${State[$i]}"
            if [[ ${State[$i]} == "RUNNING" ]]; then
                Running=$((${Running} + 1))
            elif [[ ${State[$i]} == "PENDING" ]]; then
                Pending=$((${Pending} + 1))
            elif [[ ${State[$i]} == "COMPLETED" ]]; then
                Completed=$((${Completed} + 1))
            elif [[ ${State[$i]} == "FAILED" ]]; then
                Failed=$((${Failed} + 1))
            else
                echo "Job ${State[$i]}"
            fi
            echo "Pending   Job number is ${Pending}"
            echo "Running   Job number is ${Running}"
            echo "Completed Job number is ${Completed}"
            echo "Failed    Job number is ${Failed}"
        done

        if [[ $((${Completed} + ${Failed})) == ${n} ]]
        then
            echo "All job finished"

            if [[ ${Failed} > =0 ]]; then
                echo "Some job failed"
                exit 0
            else
                return ${State[@]}
                break
            fi
        fi

        sleep 1m

    done

    echo "===================Monitor ${Job_type} over===================="
    echo ""

}

echo "begin: spinup, final, hist"
echo "================== Setting script running options================="
case_revised_src=0
case_running_spinup=(1 1 1)
case_running_final=(0 0 0)
case_running_hist=(0 0 0)

echo "=================== Setting env variable ====================="
export machine="UA-puma"
export queue="standard"
export myhome="/home/u22/chopinsong"
export CTSM_folder="${myhome}/CTSM_SONG"
export OUTPUT_folder="/groups/chopinsong/CTSM_projects"
export compset="I1PtClm50SpRs"

# CASE_NAME: Name of the case: 1x1_${Site}_${CASE_NAME}_${Run}
# Project_folder: Folder of this Project Case in $CTSM/case_run
# Case_folder: Folder of this case
# CASE_SRC: Folder of Modified Source Code and other files needed
export CASE_NAME="SRG_test2"
export Project_folder="Bioclimate"
export Run_folder="1x1pt_RainManSR"
export Case_folder="${CTSM_folder}/case_run/${Project_folder}/${Run_folder}"
#(1)if using revised code from a specific case (e.g., specific code that implemented PSIImax-temperature
# relationship, set case_revised_src==1; and then give the specific pathway where the case specific source code
# is located. For the BioClimate project, all Tianyi's revised code is in the following pathway
#(2)if using model defaul source case, setting case_revised_src=0, and don't need to setting CASE_SRC variable. 
echo "case_revised_src=$case_revised_src"
if ((case_revised_src == 1))
then
	export CASE_SRC="${CTSM_folder}/case_run/${Project_folder}/SourceMods"
	echo "====source code is from $CASE_SRC========="
else
	export CASE_SRC=" "
	echo "====useing model default code=============="
fi

#Surface_data: Pathway of surface data folder
export Surface_data="${OUTPUT_folder}/PTCLM/mydatafile"
export Surface_data_spinup="${Surface_data}/Rainman_srgpft/1x1pt_RainManSR"
export Surface_data_final="${Surface_data}/Rainman_srgpft/1x1pt_RainManSR"
export Surface_data_hist="${Surface_data}/Rainman_srgpft/1x1pt_RainManSR"
export fsurf_data="surfdata_1x1pt_RainManSR_hist_78pfts_CMIP6_simyr2000_c211127.nc"
export fatmdomain="domain.lnd.1x1pt_RainManSR_navy.211127.nc"
export Forcing="/home/u32/tianyihu/data/Rainman/S1"

#XML Options
export RUN_STARTDATE_spinup="2009-01-01"

export STOP_N_spinup=1
export RUN_TYPE_spinup=startup
export STOP_OPTION_spinup=nyears
export DATM_CLMNCEP_YR_START_spinup=2009
export DATM_CLMNCEP_YR_END_spinup=2013
export DATM_CLMNCEP_YR_ALIGN_spinup=2009
export JOB_WALLCLOCK_TIME_spinup=00:20:00
export walltime_spinup=00:20:00

export RUN_STARTDATE_final="2009-01-01"
export STOP_OPTION_final=nyears
export STOP_N_final=1
export RUN_TYPE_final=startup
export DATM_CLMNCEP_YR_START_final=2009
export DATM_CLMNCEP_YR_END_final=2013
export DATM_CLMNCEP_YR_ALIGN_final=2009
export JOB_WALLCLOCK_TIME_final=00:20:00
export walltime_final=00:20:00

export RUN_STARTDATE_hist="2009-01-01"
export STOP_OPTION_hist=nmonths
export STOP_N_hist=1
export RUN_TYPE_hist=startup
export DATM_CLMNCEP_YR_START_hist=2009
export DATM_CLMNCEP_YR_END_hist=2021
export DATM_CLMNCEP_YR_ALIGN_hist=2009
export JOB_WALLCLOCK_TIME_hist=00:10:00
export walltime_hist=00:10:00

export BLDNML_OPTS="-bgc bgc -mask navy -no-crop"
export paramfile="clm50_params.nc"


echo "=================Setting env variable over===================="
echo ""
echo "====================Create Case folder========================"
mkdir -v ${Case_folder}
echo "=============================================================="

cd ${CTSM_folder}/cime/scripts/
Run_type=("spinup" "final" "hist")
for v in "${Run_type[@]}"
do
    if [ ! -d ${Case_folder}/1x1_${CASE_NAME}_${v} ];then
    echo "==================Creating ${v} case==========================="
    surfdata="Surface_data_${v}"
    echo "create_newcase --user-mods-dir ${!surfdata} --case ${Case_folder}/1x1_${CASE_NAME}_${v} \
    --compset ${compset} --res CLM_USRDAT --machine ${machine} -q ${queue}"
    ./create_newcase --user-mods-dir ${!surfdata} --case ${Case_folder}/1x1_${CASE_NAME}_${v} \
        --compset ${compset} --res CLM_USRDAT --machine ${machine} -q ${queue}

    if [ $? -ne 0 ]
    then
        echo "ERROR: Case could not be created."
        exit -1
    fi


    echo "=====================Copy Source Code to each case======================"
    if (( case_revised_src == 1 ))
    then
    	cp -v ${CASE_SRC}/*.F90 ${Case_folder}/1x1_${CASE_NAME}_${v}/SourceMods/src.clm
    fi 
    echo "========================================================================"
    fi
done

echo "======================Go to accelerated spinup case========================="
cd ${Case_folder}/1x1_${CASE_NAME}_spinup
echo $(pwd)

./xmlchange CIME_OUTPUT_ROOT="${OUTPUT_folder}/${Project_folder}/${Run_folder}/${CASE_NAME}"
if (( ${case_running_spinup[0]} == 1 ));then
 checkfile=Macros.cmake
 if [ -f "$checkfile" ];then
  echo "==================== case.setup has been run,and thus reset it========"
  ./case.setup --reset
 else
  echo "======================Accelerated spinup case set up========================="
  ./case.setup
 fi
fi
echo "=================set namelist variables for accelerated spinup case building================"
./xmlchange JOB_WALLCLOCK_TIME=${JOB_WALLCLOCK_TIME_spinup}
./xmlchange walltime=${walltime_spinup}
./xmlchange CLM_ACCELERATED_SPINUP="on"
./xmlchange ATM_NCPL=24
./xmlchange RUN_TYPE=${RUN_TYPE_spinup}
./xmlchange RUN_STARTDATE=${RUN_STARTDATE_spinup}
./xmlchange STOP_N=${STOP_N_spinup}
./xmlchange STOP_OPTION=${STOP_OPTION_spinup}
./xmlchange STOP_DATE=-999
#Instataneous output
./xmlchange HIST_OPTION=nyears
./xmlchange HIST_N=1000
#driver average history file frequency 
./xmlchange AVGHIST_OPTION=nyears
./xmlchange AVGHIST_N=1000
./xmlchange MPILIB=openmpi
./xmlchange DEBUG=TRUE
./xmlchange CLM_BLDNML_OPTS="${BLDNML_OPTS}"
./xmlchange DATM_CLMNCEP_YR_START=${DATM_CLMNCEP_YR_START_spinup}
./xmlchange DATM_CLMNCEP_YR_END=${DATM_CLMNCEP_YR_END_spinup}
./xmlchange DATM_CLMNCEP_YR_ALIGN=${DATM_CLMNCEP_YR_ALIGN_spinup}
./xmlchange DIN_LOC_ROOT_CLMFORC="${Forcing}"
./xmlchange LND_DOMAIN_PATH="${Surface_data_spinup}"
./xmlchange LND_DOMAIN_FILE="${fatmdomain}"
./xmlchange ATM_DOMAIN_PATH="${Surface_data_spinup}"
./xmlchange ATM_DOMAIN_FILE="${fatmdomain}"
./xmlchange CLM_USRDAT_NAME="${Run_folder}"
cat >> user_nl_clm <<EOF
fsurdat = '${Surface_data_spinup}/${fsurf_data}'
hist_nhtfrq = 0
hist_mfilt  = 1200
use_fertilizer = .false.
use_init_interp = .true.
use_crop = .false.
use_hydrstress = .true.
use_cn         = .true.
use_luna       = .false.
do_harvest = .false.
do_transient_crops = .false.
do_transient_pfts = .false.
constrain_stress_deciduous_onset=.false.
soil_layerstruct_predefined = '10SL_3.5m'
EOF
#paramfile='${CASE_SRC}/${paramfile}'
cat >> user_nl_datm << EOF 
taxmode='cycle','cycle','cycle'
EOF

if ((${case_running_spinup[1]} == 1));then
echo "================Accelerated spinup case Build script submitting=================="
./case.build > build.log
echo "============model is built sucessfully================"
fi

if ((${case_running_spinup[2]} == 1));then
echo "===================Run accelerated spinup script submitting====================="
./case.submit -a "--nodes=1 --ntasks=1 --mem-per-cpu=1gb" > Run.log
echo "=====================Accelerated spinup case Start to Run======================="
log_file="Run.log"
Job_id[1]=$(tail --l 1 ${log_file} | grep -Eo "[0-9]+$")
echo "Job id is ${Job_id[1]}"
Monitor_job "Model Run" ${Job_id[@]}
sleep 1m
fi
echo "=======================Accelerated spinup JOB Successed=========================="

echo "====================== Go to final spinup case============================"
cd ${Case_folder}/1x1_${CASE_NAME}_final
echo $(pwd)
cp -v /${OUTPUT_folder}/${Project_folder}/${Run_folder}/${CASE_NAME}/1x1_${CASE_NAME}_spinup/run/1x1_*clm2.r.* ./
Restart_f=$(basename -a \
$(ls /${OUTPUT_folder}/${Project_folder}/${Run_folder}/${CASE_NAME}/1x1_${CASE_NAME}_spinup/run/1x1_*clm2.r.*))
echo "${Restart_f}"

./xmlchange CIME_OUTPUT_ROOT="${OUTPUT_folder}/${Project_folder}/${Run_folder}/${CASE_NAME}"
 
if (( ${case_running_final[0]} == 1 ));then
checkfile=Macros.cmake
if [ -f "$checkfile" ];then
  echo "==================== case.setup has been run,and thus reset final spinup setup case========"
  ./case.setup --reset
else
  echo "======================Final spinup case set up========================="
  ./case.setup
fi
fi

echo "================Final spinup case build namelist setting==========="
./xmlchange JOB_WALLCLOCK_TIME=${JOB_WALLCLOCK_TIME_final}
./xmlchange walltime=${walltime_final}
./xmlchange RUN_TYPE=${RUN_TYPE_final}
./xmlchange RUN_STARTDATE=${RUN_STARTDATE_final}
./xmlchange STOP_N=${STOP_N_final}
./xmlchange STOP_OPTION=${STOP_OPTION_final}
./xmlchange STOP_DATE=-999
./xmlchange CLM_ACCELERATED_SPINUP="off"
./xmlchange ATM_NCPL=24
#Instataneous output
./xmlchange HIST_OPTION=nyears
./xmlchange HIST_N=1000
#driver average history file frequency 
./xmlchange AVGHIST_OPTION=nyears
./xmlchange AVGHIST_N=1000
./xmlchange MPILIB=openmpi
./xmlchange DEBUG=TRUE
./xmlchange CLM_BLDNML_OPTS="${BLDNML_OPTS}"
./xmlchange DATM_CLMNCEP_YR_START=${DATM_CLMNCEP_YR_START_final}
./xmlchange DATM_CLMNCEP_YR_END=${DATM_CLMNCEP_YR_END_final}
./xmlchange DATM_CLMNCEP_YR_ALIGN=${DATM_CLMNCEP_YR_ALIGN_final}
./xmlchange DIN_LOC_ROOT_CLMFORC="${Forcing}"
./xmlchange LND_DOMAIN_PATH="${Surface_data_final}"
./xmlchange LND_DOMAIN_FILE="${fatmdomain}"
./xmlchange ATM_DOMAIN_PATH="${Surface_data_final}"
./xmlchange ATM_DOMAIN_FILE="${fatmdomain}"
./xmlchange CLM_USRDAT_NAME="${Run_folder}"
cat >> user_nl_clm <<EOF
hist_nhtfrq = 0
hist_mfilt  = 1200
use_fertilizer = .false.
use_init_interp = .true.
use_crop = .false.
use_hydrstress = .true.
use_cn         = .true.
use_dynroot    = .false.
use_luna       = .false.
do_harvest = .false.
do_transient_crops = .false.
do_transient_pfts = .false.
constrain_stress_deciduous_onset=.false.
soil_layerstruct_predefined = '10SL_3.5m'
fsurdat = '${Surface_data_final}/${fsurf_data}'
finidat='${Case_folder}/1x1_${CASE_NAME}_final/${Restart_f}'
EOF
#paramfile="${CASE_SRC}/${paramfile}"

cat >> user_nl_datm << EOF 
taxmode='cycle','cycle','cycle'
EOF

if (( ${case_running_final[1]} == 1)); then
echo "================Final spinup case Build script submitting=================="
./case.build>build.log
echo "========= model is built sucessfully=============="
fi

if (( ${case_running_final[2]} == 1)); then
echo "===================Run final spinup script submitting====================="
./case.submit -a "--nodes=1 --ntasks=1 --mem-per-cpu=1gb" > Run.log
echo "=====================Final spinup case Start to Run======================="
log_file="Run.log"
Job_id[1]=$(tail --l 1 ${log_file} | grep -Eo "[0-9]+$")
echo "Job id is ${Job_id[1]}"
Monitor_job "Model Run" ${Job_id[@]}
sleep 1m
echo "=======================Final spinup JOB Successed=========================="
fi

echo "====================Go to historical run======================="
cd ${Case_folder}/1x1_${CASE_NAME}_hist
echo $(pwd)
cp -v /${OUTPUT_folder}/${Project_folder}/${Run_folder}/${CASE_NAME}/1x1_${CASE_NAME}_final/run/1x1_*clm2.r.* ./
Restart_f=$(basename -a \
$(ls /${OUTPUT_folder}/${Project_folder}/${Run_folder}/${CASE_NAME}/1x1_${CASE_NAME}_final/run/1x1_*clm2.r.*))
echo "${Restart_f}"

./xmlchange CIME_OUTPUT_ROOT="${OUTPUT_folder}/${Project_folder}/${Run_folder}/${CASE_NAME}"

if ((${case_running_hist[0]} == 1));then
checkfile=Macros.cmake
if [ -f "$checkfile" ];then
  echo "==================== case.setup has been run,and thus reset historical setup case========"
  ./case.setup --reset
else
  echo "======================Historical case set up========================="
  ./case.setup
fi
fi

echo "=====================Historical build case namelist setting======================"
cp -v ${CTSM_folder}/case_run/datm.streams.txt.co2tseries \
/${OUTPUT_folder}/${Project_folder}/${Run_folder}/${CASE_NAME}/1x1_${CASE_NAME}_hist/run/

./xmlchange JOB_WALLCLOCK_TIME=${JOB_WALLCLOCK_TIME_hist}
./xmlchange walltime=${walltime_hist}
./xmlchange RUN_TYPE=${RUN_TYPE_hist}
./xmlchange RUN_STARTDATE=${RUN_STARTDATE_hist}
./xmlchange STOP_N=${STOP_N_hist}
./xmlchange STOP_OPTION=${STOP_OPTION_hist}
./xmlchange STOP_DATE=-999
./xmlchange CLM_ACCELERATED_SPINUP="off"
./xmlchange ATM_NCPL=24
#Instataneous output
./xmlchange HIST_OPTION=nyears
./xmlchange HIST_N=13
./xmlchange AVGHIST_OPTION=nmonths
./xmlchange AVGHIST_N=130
./xmlchange MPILIB=openmpi
./xmlchange DEBUG=TRUE
./xmlchange CLM_BLDNML_OPTS="${BLDNML_OPTS}"
./xmlchange DATM_CLMNCEP_YR_START=${DATM_CLMNCEP_YR_START_hist}
./xmlchange DATM_CLMNCEP_YR_END=${DATM_CLMNCEP_YR_END_hist}
./xmlchange DATM_CLMNCEP_YR_ALIGN=${DATM_CLMNCEP_YR_ALIGN_hist}
./xmlchange DIN_LOC_ROOT_CLMFORC="${Forcing}"
./xmlchange LND_DOMAIN_PATH="${Surface_data_spinup}"
./xmlchange LND_DOMAIN_FILE="${fatmdomain}"
./xmlchange ATM_DOMAIN_PATH="${Surface_data_spinup}"
./xmlchange ATM_DOMAIN_FILE="${fatmdomain}"
./xmlchange CLM_USRDAT_NAME="${Run_folder}"
./xmlchange CCSM_BGC=CO2A,CLM_CO2_TYPE=diagnostic

cat >> user_nl_clm <<EOF
hist_empty_htapes = .true.
hist_fincl1 = 'GPP:A','SR:A','ER:A','NEE:A','QSOIL:A','QVEGE:A','QVEGT:A','TLAI:A',
              'TOTVEGC:A','HTOP:A','AGNPP:A','BGNPP:A','ROOTR:A'
hist_fincl2 = 'GPP:A','TLAI:A'
hist_fincl3 = 'TSOI:A','H2OSOI:A','SMP:A'
hist_fincl4 = 'VEGWP:A'
hist_fincl5 = 'EFLX_LH_TOT:A','QFLX_EVAP_TOT:A','RAIN_FROM_ATM:A','FGEV:A','FCEV:A','FCTR:A',
              'QDRIP:A','QTOPSOIL:A','QINFL:A','QOVER:A','QDRAI:A','QRUNOFF:A'
hist_fincl6 = 'LEAFC_LOSS:A','LEAFC_ALLOC:A','FROOTC_ALLOC:A','FROOTC_LOSS:A','LEAFC_XFER_TO_LEAFC:A',
              'FROOTC_XFER_TO_FROOTC:A','PSNSUN_TO_CPOOL:A','PSNSHADE_TO_CPOOL:A','CPOOL_TO_LEAFC:A',
              'CPOOL_TO_LEAFC_STORAGE:A','CPOOL_TO_FROOTC:A','CPOOL_TO_FROOTC_STORAGE:A','CPOOL_TO_LIVESTEMC:A',
              'CPOOL_TO_LIVESTEMC_STORAGE:A','CPOOL_TO_GRESP_STORAGE:A','CPOOL_LEAF_GR:A','CPOOL_LEAF_STORAGE_GR:A',
              'TRANSFER_LEAF_GR:A','CPOOL_FROOT_GR:A','CPOOL_FROOT_STORAGE_GR:A','TRANSFER_FROOT_GR:A',
              'LEAFC_STORAGE_TO_XFER:A','FROOTC_STORAGE_TO_XFER:A','GRESP_STORAGE_TO_XFER:A','CURRENT_GR:A',
              'TRANSFER_GR:A','STORAGE_GR:A','AVAILC:A','PLANT_CALLOC:A',
              'LEAFC:A','FROOTC:A','LEAFN:A','FROOTN:A'
hist_fincl7 = 'EFLX_LH_TOT:A','FSH_G:A','TSOI:A','H2OSOI:A','EFLX_SOIL_GRND:A'
hist_dov2xy = .true.,.false.,.true.,.false.,.true.,.false.,.true.
hist_type1d_pertape = ' ', 'PFTS', ' ', 'PFTS', ' ', 'PFTS', ' '
hist_nhtfrq = -24,-24,-1,-1,-24,-1,-1
hist_mfilt  = 100000,100000,2400000,2400000,100000,2400000,2400000
use_init_interp = .true.
use_fertilizer  = .false.
use_crop        = .false.
use_hydrstress  = .true.
use_cn          = .true.
use_luna        = .false.
do_harvest         = .false.
do_transient_crops = .false.
do_transient_pfts  = .false.
constrain_stress_deciduous_onset=.false.
soil_layerstruct_predefined = '10SL_3.5m'
finidat='${Case_folder}/1x1_${CASE_NAME}_hist/${Restart_f}'
fsurdat = '${Surface_data_hist}/${fsurf_data}'
EOF

#paramfile='${CASE_SRC}/${paramfile}'

cat >> user_nl_datm <<EOF
dtlimit = 1.5,1.5,1.5,1.5
fillalgo = "nn", "nn", "nn", "nn"
fillmask = "nomask", "nomask", "nomask","nomask"
fillread = "NOT_SET", "NOT_SET", "NOT_SET", "NOT_SET"
fillwrite = "NOT_SET", "NOT_SET", "NOT_SET","NOT_SET"
mapalgo = "nn", "nn", "nn","nn"
mapmask = "nomask", "nomask", "nomask","nomask"
mapread = "NOT_SET", "NOT_SET", "NOT_SET","NOT_SET"
mapwrite = "NOT_SET", "NOT_SET", "NOT_SET","NOT_SET"
readmode = "single", "single", "single","single"
streams = "datm.streams.txt.CLM1PT.CLM_USRDAT 2009 2009 2021",
      "datm.streams.txt.presaero.clim_2000 1 2000 2000",
      "datm.streams.txt.topo.observed 1 1 1",
      "datm.streams.txt.co2tseries 1750 1750 2015"
taxmode = "cycle", "cycle", "cycle","extend"
tintalgo = "nearest", "linear", "lower","linear"
EOF
if ((${case_running_hist[1]} == 1));then
echo "================Hist Case Build script submitting=================="
./case.build > build.log
echo "========== Model is built sucessfully==============="
fi

if ((${case_running_hist[2]} == 1));then
echo "===================Hist Run script submitting====================="
./case.submit -a "--nodes=1 --ntasks=1 --mem-per-cpu=1gb" > Run.log
echo "=====================Hist Case Start to Run======================="
log_file="Run.log"
Job_id[1]=$(tail --l 1 ${log_file} | grep -Eo "[0-9]+$")
echo "Job id is ${Job_id[1]}"
Monitor_job "Model Run" ${Job_id[@]}
sleep 1m
echo "====================Historical Run Over========================"
fi
echo "====================Finish All Three Cases======================"
