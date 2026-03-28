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

DIR="/nobackup/proj/rockhpc_jsbs/Yang/MD_simulation/af_pabb"
RUNDIR="$DIR/long_MD/run1"

mkdir -p "$RUNDIR"
cd "$RUNDIR" || exit 1

container.run pmemd.cuda -O \
  -i "$DIR/MD_scripts/heat.in" \
  -o "$RUNDIR/heat.log" \
  -p "$DIR/af_pabb.top" \
  -c "$DIR/min2.rst" \
  -r "$RUNDIR/heat.rst" \
  -x "$RUNDIR/heat.nc"

container.run pmemd.cuda -O \
  -i "$DIR/MD_scripts/equil.in" \
  -o "$RUNDIR/equil.log" \
  -p "$DIR/af_pabb.top" \
  -c "$RUNDIR/heat.rst" \
  -r "$RUNDIR/equil.rst" \
  -x "$RUNDIR/equil.nc"

container.run pmemd.cuda -O \
  -i "$DIR/MD_scripts/md_pro.in" \
  -o "$RUNDIR/md_pro.log" \
  -p "$DIR/af_pabb.top" \
  -c "$RUNDIR/equil.rst" \
  -r "$RUNDIR/md_pro.rst" \
  -x "$RUNDIR/md_pro.nc"