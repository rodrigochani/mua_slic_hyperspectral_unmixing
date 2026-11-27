# MUA-SLIC hyperspectral unmixing

Semi-supervised (library-based) sparse unmixing of hyperspectral images with the **Multiscale sparse Unmixing Algorithm (MUA)**, run through the open-source [HySUPP](https://github.com/BehnoodRasti/HySUPP) package on its three simulated benchmarks (DC1–DC3) and on the AVIRIS Cuprite scene.

Group work for the **[Machine Learning for Earth Observation and Data Fusion](https://en.unipv.it/en/node/1412)** programme (University of Pavia, 2025).

**Authors:** Anahí Bianco, Bernardita Rivera, Camilo Barra, Guadalupe Escalante, Julieta Motter, Manuel Zeballos, Rodrigo José Chani, Silvana Palavecino and Sofía Paná.

## Method

Each pixel spectrum is modelled as a sparse, non-negative combination of spectra from a large library of mineral spectra from the USGS spectral library (Kokaly et al., 2017), as distributed with HySUPP. MUA (Borsoi et al., 2019) makes this ill-posed regression faster and more robust in two stages:

1. **Coarse scale.** The image is segmented into SLIC superpixels (Achanta et al., 2012), the spectra inside each superpixel are averaged, and the averages are unmixed with SUnSAL, sparse regression solved with ADMM (Bioucas-Dias & Figueiredo, 2010).
2. **Original scale.** The coarse abundances are mapped back to the pixel grid and used as a spatial regulariser for a second SUnSAL run on every pixel, which recovers pixel-level detail.

| Parameter | Value |
|---|---|
| HySUPP version | commit `d957591` (September 2023), MLXP 0.1.0 |
| Sparsity, coarse / fine (λ1 / λ2) | 0.03 / 0.1 |
| Spatial regularisation (β) | 30 |
| SLIC size / regularity | 6 / 0.005 |
| Projection | off |
| Seed | 0 |

These are HySUPP's default `MUA_SLIC` settings.

## Results

Runs from 9 April 2025 on a laptop CPU (`results/run_log_excerpt.txt`). Re-running `run_mua_slic.sh` on 27 November 2026 reproduced the DC1–DC3 metrics exactly; runtimes depend on the machine.

| Dataset | Pixels | Endmembers | aRMSE (%) ↓ | SRE (dB) ↑ | Runtime (s) |
|---|---:|---:|---:|---:|---:|
| DC1 | 5,625 | 5 | **7.59** | **9.98** | 14.1 |
| DC2 | 10,000 | 9 | 18.56 | 3.62 | 46.7 |
| DC3 | 11,025 | 6 | 15.39 | 1.62 | 93.8 |
| Cuprite | 47,750 | 16 | no ground truth | – | 570.3 |

![Summary metrics](figures/mua_slic_summary.png)

![aRMSE per endmember](figures/mua_slic_per_endmember.png)

**Takeaways**
- DC1 is unmixed consistently: per-endmember errors range from 5.4% to 10.8%.
- DC2 is harder, with an overall aRMSE of 18.6%. Two endmembers exceed 24% error and one stays below 5%, which is consistent with spectrally similar library atoms (high mutual coherence) rather than a uniform failure.
- Runtime is dominated by the spatially regularised second stage and grows with image size and library size.

## Repository structure

```text
.
├─ run_mua_slic.sh            # clones HySUPP at the commit used and runs MUA-SLIC on every dataset
├─ plot_results.py            # regenerates the figures from the CSV files
├─ results/
│  ├─ metrics_summary.csv     # aRMSE, SRE and runtime per dataset
│  ├─ armse_per_endmember.csv
│  └─ run_log_excerpt.txt     # dataset descriptions, runtimes and metrics as printed by HySUPP
├─ figures/
└─ LICENSE
```

## Quick start

```bash
# 1. Python 3.10 environment with HySUPP's pinned requirements (see the header of run_mua_slic.sh)
# 2. Re-run the unmixing (clones HySUPP at the commit used; logs go to results/log_<dataset>.txt)
bash run_mua_slic.sh

# 3. Plot the stored results
pip install -r requirements.txt
python plot_results.py
```

## References

- Achanta, R., Shaji, A., Smith, K., Lucchi, A., Fua, P., & Süsstrunk, S. (2012). SLIC superpixels compared to state-of-the-art superpixel methods. *IEEE Transactions on Pattern Analysis and Machine Intelligence*, 34(11), 2274–2282. https://doi.org/10.1109/TPAMI.2012.120
- Bioucas-Dias, J. M., & Figueiredo, M. A. T. (2010). Alternating direction algorithms for constrained sparse regression: Application to hyperspectral unmixing. *2nd Workshop on Hyperspectral Image and Signal Processing: Evolution in Remote Sensing (WHISPERS)*. https://doi.org/10.1109/WHISPERS.2010.5594963
- Borsoi, R. A., Imbiriba, T., Bermudez, J. C. M., & Richard, C. (2019). A fast multiscale spatial regularization for sparse hyperspectral unmixing. *IEEE Geoscience and Remote Sensing Letters*, 16(4), 598–602. https://doi.org/10.1109/LGRS.2018.2878394
- Kokaly, R. F., et al. (2017). *USGS Spectral Library Version 7*. U.S. Geological Survey Data Series 1035. https://doi.org/10.3133/ds1035
- Rasti, B., Zouaoui, A., Mairal, J., & Chanussot, J. (2024). Image processing and machine learning for hyperspectral unmixing: An overview and the HySUPP Python package. *IEEE Transactions on Geoscience and Remote Sensing*, 62, 1–31. https://doi.org/10.1109/TGRS.2024.3393570

## Data and software credits

- HySUPP (code, simulated datasets DC1–DC3, spectral library and the Cuprite scene) © Behnood Rasti et al., MIT License: https://github.com/BehnoodRasti/HySUPP. Nothing from HySUPP is copied into this repository; `run_mua_slic.sh` downloads it.
- The Cuprite scene was acquired by NASA/JPL's AVIRIS sensor and is used here as distributed with HySUPP.

## License

Code in this repository: MIT License, © 2025 the authors listed above (see `LICENSE`).
