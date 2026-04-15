#!/bin/bash
#SBATCH --job-name=pabb+a_min
#SBATCH --partition=gpu-s_paid
#SBATCH --account=rockhpc_jsbs
#SBATCH --ntasks-per-node=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=10G
#SBATCH --gres=gpu:L40:1
#SBATCH --time=06:00:00

#source ~/pmemd24/amber.sh
source /nobackup/shared/containers/ambermd.24.25.sh

# Usage:
# 1. Set DIR to the system folder that contains <system>.top and <system>.rst
# 2. If the topology/restart basename differs from the directory name, set SYSTEM_NAME
# 3. Submit with: sbatch md_min.sh
#
# Example:
# DIR="/nobackup/proj/rockhpc_jsbs/Yang/MD_simulation/PabB+PabA"
# SYSTEM_NAME="apo_pabb+paba"

export DIR="/nobackup/proj/rockhpc_jsbs/Yang/MD_simulation/PabB+PabA"
SYSTEM_NAME="apo_pabb+paba"

TOP="$DIR/${SYSTEM_NAME}.top"
RST="$DIR/${SYSTEM_NAME}.rst"
MD_INPUT_DIR="/nobackup/proj/rockhpc_jsbs/Yang/MD_simulation/long_MD_scripts/MD_scripts"
MIN1_IN="$MD_INPUT_DIR/min1.in"
MIN2_IN="$MD_INPUT_DIR/min2.in"

mkdir -p "$DIR/long_MD"
cd "$DIR/long_MD" || { echo "Failed to change directory to $DIR/long_MD"; exit 1; }

for required_file in "$TOP" "$RST" "$MIN1_IN" "$MIN2_IN"; do
    if [[ ! -f "$required_file" ]]; then
        echo "Required file not found: $required_file" >&2
        exit 1
    fi
done

# Run first minimization step
container.run sander -O -i "$MIN1_IN" -o "min1.log" -p "$TOP" -c "$RST" -ref "$RST" -x ../min1.nc -r ../min1.rst

# Run second minimization step
container.run sander -O -i "$MIN2_IN" -o "min2.log" -p "$TOP" -c ../min1.rst -x ../min2.nc -r ../min2.rst
