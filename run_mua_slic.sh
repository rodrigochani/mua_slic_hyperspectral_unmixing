#!/usr/bin/env bash
# Reproduce the MUA-SLIC runs with HySUPP (https://github.com/BehnoodRasti/HySUPP, MIT License).
# The course runs used commit cb7d633 and the default MUA_SLIC configuration
# (lambda1=0.03, lambda2=0.1, beta=30, slic_size=6, slic_reg=0.005, projection=False, seed=0).
set -euo pipefail

if [ ! -d HySUPP ]; then
  git clone https://github.com/BehnoodRasti/HySUPP.git
  git -C HySUPP checkout cb7d633a3b4a458504e31d1e5fcd3f6a00be688d
fi
cd HySUPP
# Install the dependencies first, following HySUPP's README (conda env with python 3.10):
#   pip install -r requirements.txt

for ds in DC1 DC2 DC3 Cuprite; do
  python unmixing.py mode=semi data="$ds" model=MUA_SLIC 2>&1 | tee "../results/log_${ds}.txt"
done
