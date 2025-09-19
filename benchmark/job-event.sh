#!/bin/zsh

#SBATCH --time 05:00:00
#SBATCH --cpus-per-task=96
#SBATCH --gpus-per-node=4
#SBATCH --exclusive
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --job-name=event
#SBATCH --output=event.log

source ~/.zshrc

ml purge
ml Clang/event

export FOLDER="event-redo"
export ITERATIONS=10

./job-common.sh
