#!/bin/bash
#SBATCH --job-name=bs_pabb_md
#SBATCH --partition=gpu-s_free
#SBATCH --account=rockhpc_jsbs
#SBATCH --ntasks-per-node=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=10G
#SBATCH --gres=gpu:L40:1
#SBATCH --time=06:00:00

#source ~/pmemd24/amber.sh
source /nobackup/shared/containers/ambermd.24.25.sh

export DIR="/nobackup/proj/rockhpc_jsbs/Yang/MD_simulation/pabb_C263S"

mkdir -p $DIR/long_MD
cd $DIR/long_MD || { echo "Failed to change directory to $DIR/long_MD"; exit 1; }

# Run first minimization step
container.run sander -O -i ../MD_scripts/min1.in -o "min1.log" -p ../pabb_C263S.top -c ../pabb_C263S.rst -ref ../pabb_C263S.rst -x ../min1.nc -r ../min1.rst

# Run second minimization step
container.run sander -O -i ../MD_scripts/min2.in -o "min2.log" -p ../pabb_C263S.top -c ../min1.rst -x ../min2.nc -r ../min2.rst

