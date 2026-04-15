#!/bin/bash
#SBATCH --mem=10000M
#SBATCH --nodes=1
#SBATCH --gres=gpu:1
#SBATCH --partition=gpu-s_free
#SBATCH --ntasks-per-node=1
#SBATCH --time=1-00:00:00
#SBATCH --job-name=bs_pabb_md
#SBATCH --account=rockhpc_jsbs

source /nobackup/shared/containers/ambermd.24.25.sh

# Continue cyc15b_apo production MD from the completed 100 ns restart.
DIR="/nobackup/proj/rockhpc_jsbs/Yang/MD_simulation/cyc15b/cyc15b_apo"
SYSTEM_NAME="cyc15b_apo"
RUNDIR="$DIR/long_MD/run1"

TOP="$DIR/${SYSTEM_NAME}.top"
MD_IN="$DIR/MD_scripts/md_pro.in"

RESTART_IN="$RUNDIR/md_pro.rst"
LOG_OUT="$RUNDIR/md_pro_200.log"
RESTART_OUT="$RUNDIR/md_pro_200.rst"
TRAJ_OUT="$RUNDIR/md_pro_200.nc"

mkdir -p "$RUNDIR"
cd "$RUNDIR" || { echo "Failed to change directory to $RUNDIR"; exit 1; }

for required_file in "$TOP" "$MD_IN" "$RESTART_IN"; do
    if [[ ! -f "$required_file" ]]; then
        echo "Required file not found: $required_file" >&2
        exit 1
    fi
done

container.run pmemd.cuda -O \
    -i "$MD_IN" \
    -o "$LOG_OUT" \
    -p "$TOP" \
    -c "$RESTART_IN" \
    -r "$RESTART_OUT" \
    -x "$TRAJ_OUT"
