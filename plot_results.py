"""Plot the MUA-SLIC results stored in results/*.csv.

Usage: python plot_results.py
"""
from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd

HERE = Path(__file__).resolve().parent
summary = pd.read_csv(HERE / "results" / "metrics_summary.csv")
per_em = pd.read_csv(HERE / "results" / "armse_per_endmember.csv")
out = HERE / "figures"
out.mkdir(exist_ok=True)

fig, axes = plt.subplots(1, 3, figsize=(13, 3.8))
labels = [f"{d}\n({e} EM)" for d, e in zip(summary.dataset, summary.endmembers)]
axes[0].bar(labels, summary.aRMSE_percent, color="#3b6ea5")
axes[0].set_ylabel("aRMSE (%)")
axes[0].set_title("Abundance error (lower is better)")
axes[1].bar(labels, summary.SRE_dB, color="#d08c2c")
axes[1].set_ylabel("SRE (dB)")
axes[1].set_title("Reconstruction (higher is better)")
axes[2].bar(labels, summary.runtime_s, color="#5b8c5a")
axes[2].set_ylabel("Runtime (s)")
axes[2].set_title("Runtime on a laptop CPU")
for ax in axes:
    ax.spines[["top", "right"]].set_visible(False)
fig.tight_layout()
fig.savefig(out / "mua_slic_summary.png", dpi=120)

fig, ax = plt.subplots(figsize=(10, 3.6))
x = 0
ticks, ticklabels = [], []
colors = {"DC1": "#3b6ea5", "DC2": "#d08c2c", "DC3": "#5b8c5a"}
for ds, grp in per_em.groupby("dataset", sort=False):
    xs = range(x, x + len(grp))
    ax.bar(xs, grp.aRMSE_percent, color=colors[ds], label=ds)
    ticks += list(xs)
    ticklabels += [f"#{e}" for e in grp.endmember]
    x += len(grp) + 1
ax.set_xticks(ticks, ticklabels, fontsize=8)
ax.set_ylabel("aRMSE (%)")
ax.set_title("MUA-SLIC abundance error per endmember")
ax.legend(frameon=False)
ax.spines[["top", "right"]].set_visible(False)
fig.tight_layout()
fig.savefig(out / "mua_slic_per_endmember.png", dpi=120)
print("figures written to", out)
