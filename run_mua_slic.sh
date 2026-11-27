#!/usr/bin/env bash
# Reproduce the MUA-SLIC runs with HySUPP (https://github.com/BehnoodRasti/HySUPP, MIT License).
#
# The results in this repository were obtained with HySUPP commit d957591 (September 2023),
# whose requirements pin MLXP 0.1.0. Later HySUPP commits moved `mode` into the model
# configuration and need a different MLXP release, so MUA_SLIC does not run unchanged there.
#
# Environment (Python 3.10), for example:
#   conda create -n hysupp python=3.10 && conda activate hysupp
#   pip install -r HySUPP/requirements.txt
#   (if `spams` fails to build, run: pip install spams-bin)
set -euo pipefail

HYSUPP_COMMIT=d957591bb6df08aa445865b109cbb6f3ac15a091

if [ ! -d HySUPP ]; then
  git clone https://github.com/BehnoodRasti/HySUPP.git
fi
git -C HySUPP checkout --quiet "$HYSUPP_COMMIT"
# This commit ships without config/mlxp.yaml, so MLXP would stop and ask interactively
# for a job scheduler. Reuse the file from HySUPP's later commit (scheduler disabled).
if [ ! -f HySUPP/config/mlxp.yaml ]; then
  git -C HySUPP show cb7d633:config/mlxp.yaml > HySUPP/config/mlxp.yaml
fi

export USER="${USER:-user}"   # MLXP 0.1.0 reads $USER from the environment
mkdir -p results
cd HySUPP
for ds in DC1 DC2 DC3 Cuprite; do
  python unmixing.py mode=semi data="$ds" model=MUA_SLIC 2>&1 | tee "../results/log_${ds}.txt"
done
