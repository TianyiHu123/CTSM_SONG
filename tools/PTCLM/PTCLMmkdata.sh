#!/bin/bash

export machine="UA-puma"
pwd
cd /home/u22/chopinsong/CTSM_SONG/tools/PTCLM
export CTSMDATA="/xdisk/chopinsong/chopinsong/CTSM_inputdata"
export CTSM_ROOT="/home/u22/chopinsong/CTSM_SONG"
export outputdatapath="/xdisk/chopinsong/chopinsong/PTCLM"
export REGRID_PROC=28
export sitename='US-UMB'
export datagdate=250609

#eval "$(micromamba shell hook --shell bash)"
#micromamba activate /home/u22/chopinsong/.local/share/mamba/envs/ncl_env
#export NCARG_ROOT="/home/u22/chopinsong/.local/share/mamba/envs/ncl_env"
#export PATH=$NCARG_ROOT/bin:$PATH

##=======example 1: extract pft and soil information from global data + general crop + allow no urban data check case=======================
#./PTCLMsublist --ctsm_root=${CTSM_ROOT} -l $sitename -d $CTSMDATA --account=chopinsong --mach=$machine -o "--map_gdate $datagdate --mksurfdata_opts -urban_skip_abort_on_invalid_data_check --no-crop --pftgrid --soilgrid --mydatadir=$outputdatapath"
##=======example 2: extract pft and soil information from global data + general crop ======================================
#./PTCLMsublist --ctsm_root=${CTSM_ROOT} -l $sitename -d $CTSMDATA --account=chopinsong --mach=$machine -o "--map_gdate $datagdate --no-crop --pftgrid --mydatadir=$outputdatapath"
##=======example 3: exact pft and soil information from user-prepared txt file + general crop ==============================
#./PTCLMsublist --ctsm_root=${CTSM_ROOT} -l $sitename -d $CTSMDATA --account=chopinsong --mach=$machine -o "--map_gdate $datagdate --no-crop --mydatadir=$outputdatapath"
##=======example 4: extract pft and soil information from global data + general crop + allow lack of some surface file ======================
./PTCLMsublist --ctsm_root=${CTSM_ROOT} -l $sitename -d $CTSMDATA --account=chopinsong --mach=$machine -o "--map_gdate $datagdate --mksurfdata_opts -allownofile --no-crop --pftgrid --soilgrid --mydatadir=$outputdatapath"
##=======example 5: extract pft and soil information from global data + prognostic crop =======================
#./PTCLMsublist --ctsm_root=${CTSM_ROOT} -l $sitename -d $CTSMDATA --account=chopinsong --mach=$machine -o "--map_gdate $datagdate --crop  --soilgrid --mydatadir=$outputdatapath --clmnmlusecase=clmnmlusecase_2000-2001_transient"
##=======example 6: extract pft and soil information from global data + prognostic crop + land use change =======================
#./PTCLMsublist --ctsm_root=${CTSM_ROOT} -l $sitename -d $CTSMDATA --account=chopinsong --mach=$machine -o "--map_gdate $datagdate --crop --soilgrid --mydatadir=$outputdatapath --clmnmlusecase=1850-2000_transient"
echo "finish running"
