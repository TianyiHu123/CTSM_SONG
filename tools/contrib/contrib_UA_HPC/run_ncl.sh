#!/bin/bash
#Added by Yang Song for local ncl use
# Usage: ./run_ncl_env.sh /path/to/script.ncl

# Check if NCL script path is provided
if [ -z "$1" ]; then
  echo "Usage: $0 /path/to/script.ncl"
  exit 1
fi

NCL_SCRIPT="$1"

# Activate micromamba and run the NCL script
bash -c 'eval "$(micromamba shell hook --shell bash)" && \
  micromamba activate /home/u22/chopinsong/.local/share/mamba/envs/ncl_env && \
  ncl '"$NCL_SCRIPT"' && \
  micromamba deactivate'

