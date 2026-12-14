# Usage: python plot_results.py   (reads results/results.csv, writes results/plots/*.png)
# CSV columns: arch,N,seed,fmax_mhz,alms,tmin_ns
import csv, collections, statistics
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

rows = list(csv.DictReader(open("results/results.csv")))
data = collections.defaultdict(lambda: collections.defaultdict(list))
for r in rows:
    data[r["arch"]][int(r["N"])].append((float(r["tmin_ns"]), float(r["alms"])))

def stats(arch, f):
    ns = sorted(data[arch]); ys = [[f(v) for v in data[arch][n]] for n in ns]
    mean = [statistics.mean(y) for y in ys]
    return ns, mean, [m - min(y) for m, y in zip(mean, ys)], [max(y) - m for m, y in zip(mean, ys)]

for name, ylabel, f in [
    ("fig_delay", "Min. clock period (ns)", lambda v: v[0]),
    ("fig_area",  "ALMs",                   lambda v: v[1]),
    ("fig_adp",   "Period x ALMs (ns*ALM)", lambda v: v[0] * v[1]),
]:
    fig, ax = plt.subplots(figsize=(3.4, 2.6))
    for arch in data:
        ns, mean, lo, hi = stats(arch, f)
        ax.errorbar(ns, mean, yerr=[lo, hi], marker="o", capsize=2, linewidth=1, markersize=3.5, label=arch)
    ax.set_xscale("log", base=2); ax.set_xticks([8, 16, 32, 64]); ax.set_xticklabels(["8", "16", "32", "64"])
    ax.set_xlabel("Operand width N (bits)"); ax.set_ylabel(ylabel)
    ax.grid(True, alpha=0.3); ax.legend(fontsize=7)
    fig.tight_layout(); fig.savefig(f"results/plots/{name}.png", dpi=300); plt.close(fig)
print("plots written (marker = mean of seeds, bars = min/max)")
