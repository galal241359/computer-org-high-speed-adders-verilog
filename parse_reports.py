# Usage:  python parse_reports.py      (run from the project root)
# Reads synth/work/aA_nN_sS/output_files/*.fit.summary and *.sta.summary
# Writes results/results.csv   columns: arch,N,seed,fmax_mhz,alms,tmin_ns
import re, glob, os, csv

ARCH = {0: "RCA", 1: "CLA", 2: "CSELA", 3: "PLUS", 4: "CLA-H"}
sdc = open("synth/clk.sdc").read()
PERIOD = float(re.search(r"-period\s+([\d.]+)", sdc).group(1))

def pick(folder, suffix):
    hits = glob.glob(os.path.join(folder, "output_files", f"*{suffix}"))
    return hits[0] if hits else None

rows = []
for d in sorted(glob.glob("synth/work/a*_n*_s*")):
    m = re.search(r"a(\d+)_n(\d+)_s(\d+)$", d.replace("\\", "/"))
    if not m: continue
    a, n, s = map(int, m.groups())
    fit, sta = pick(d, "fit.summary"), pick(d, "sta.summary")
    if not (fit and sta):
        print("missing reports:", d); continue
    ftxt, stxt = open(fit).read(), open(sta).read()
    alms = int(re.search(r"Logic utilization \(in ALMs\)\s*:\s*([\d,]+)", ftxt).group(1).replace(",", ""))
    slacks = [float(x) for x in re.findall(r"Slow 1100mV (?:85C|0C) Model Setup 'clk'\s+Slack\s*:\s*(-?[\d.]+)", stxt)]
    if not slacks:
        print("no slow-model setup slack in", sta); continue
    tmin = PERIOD - min(slacks)          # worst of the two slow-corner models
    rows.append(dict(arch=ARCH[a], N=n, seed=s, fmax_mhz=round(1000.0 / tmin, 2), alms=alms, tmin_ns=round(tmin, 3)))

os.makedirs("results", exist_ok=True)
with open("results/results.csv", "w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=["arch", "N", "seed", "fmax_mhz", "alms", "tmin_ns"])
    w.writeheader(); w.writerows(rows)
print(f"{len(rows)} rows written to results/results.csv (expected 48 for 4 archs x 4 widths x 3 seeds)")
