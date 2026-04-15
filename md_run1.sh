#!/bin/bash
#SBATCH --mem=10000M
#SBATCH --nodes=1
#SBATCH --gres=gpu:1
#SBATCH --partition=gpu-s_free
#SBATCH --ntasks-per-node=1
#SBATCH --time=1-00:00:00
#SBATCH --job-name=bs_pabb_md
#SBATCH --account=rockhpc_jsbs

#source ~/pmemd24/amber.sh
source /nobackup/shared/containers/ambermd.24.25.sh

# Usage:
# 1. Set DIR to the system folder that contains <system>.top and the MD_scripts folder.
# 2. If the topology basename differs from the directory name, set SYSTEM_NAME.
# 3. Submit with: sbatch md_run1.sh
#
# Example:
# DIR="/nobackup/proj/rockhpc_jsbs/Yang/MD_simulation/af_pabb"
# SYSTEM_NAME="af_pabb"

DIR="/nobackup/proj/rockhpc_jsbs/Yang/MD_simulation/af_pabb"
SYSTEM_NAME="${SYSTEM_NAME:-$(basename "$DIR")}"
RUNDIR="$DIR/long_MD/run1"

TOP="$DIR/${SYSTEM_NAME}.top"
MIN_RST="$DIR/min2.rst"
HEAT_IN="$DIR/MD_scripts/heat.in"
EQUIL_IN="$DIR/MD_scripts/equil.in"
MD_IN="$DIR/MD_scripts/md_pro.in"

mkdir -p "$RUNDIR"
cd "$RUNDIR" || { echo "Failed to change directory to $RUNDIR"; exit 1; }

for required_file in "$TOP" "$MIN_RST" "$HEAT_IN" "$EQUIL_IN" "$MD_IN"; do
    if [[ ! -f "$required_file" ]]; then
        echo "Required file not found: $required_file" >&2
        exit 1
    fi
done

container.run pmemd.cuda -O   -i "$HEAT_IN"   -o "$RUNDIR/heat.log"   -p "$TOP"   -c "$MIN_RST"   -r "$RUNDIR/heat.rst"   -x "$RUNDIR/heat.nc"

container.run pmemd.cuda -O   -i "$EQUIL_IN"   -o "$RUNDIR/equil.log"   -p "$TOP"   -c "$RUNDIR/heat.rst"   -r "$RUNDIR/equil.rst"   -x "$RUNDIR/equil.nc"

container.run pmemd.cuda -O   -i "$MD_IN"   -o "$RUNDIR/md_pro.log"   -p "$TOP"   -c "$RUNDIR/equil.rst"   -r "$RUNDIR/md_pro.rst"   -x "$RUNDIR/md_pro.nc"
