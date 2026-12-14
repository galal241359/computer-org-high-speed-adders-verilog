# Usage (from the project root):  python analyze_results.py
# Reads results/results.csv  (columns: arch,N,seed,fmax_mhz,alms,tmin_ns)
# Writes results/summary.txt, results/table_II_rows.tex and, if paper/main.tex exists,
# fills Table II in it (between the TABLE_II_ROWS_START/END markers).
import csv, re, os, collections, statistics as st

ARCHS = ["RCA", "CLA", "CSELA", "PLUS"]
NS = [8, 16, 32, 64]
rows = list(csv.DictReader(open("results/results.csv")))
data = collections.defaultdict(list)                       # (arch, N) -> [(tmin, alms), ...]
for r in rows:
    data[(r["arch"], int(r["N"]))].append((float(r["tmin_ns"]), float(r["alms"])))

out = []
def say(s=""): out.append(s); print(s)

say(f"rows read: {len(rows)} (expected 48)")
for a in ARCHS:
    for n in NS:
        k = len(data[(a, n)])
        if k != 3: say(f"WARNING: {a} N={n} has {k} seeds (expected 3)")

def stats(a, n, f):
    v = [f(x) for x in data[(a, n)]]
    return st.mean(v), min(v), max(v)

T   = lambda x: x[0]
A   = lambda x: x[1]
DAP = lambda x: x[0] * x[1]        # per seed, then averaged (same as plot_results.py)

for title, f, fmt in [("T_min (ns): mean [min, max]", T, "{:.3f} [{:.3f}, {:.3f}]"),
                      ("ALMs: mean [min, max]", A, "{:.1f} [{:.0f}, {:.0f}]"),
                      ("DAP (ns*ALM): mean [min, max]", DAP, "{:.1f} [{:.1f}, {:.1f}]")]:
    say(); say(title)
    say("arch   " + "".join(f"N={n:<28}" for n in NS))
    for a in ARCHS:
        say(f"{a:<7}" + "".join(f"{fmt.format(*stats(a, n, f)):<30}" for n in NS))

say(); say("Differences vs RCA (mean over seeds; 'overlap' = seed ranges overlap, i.e. NOT clearly different)")
for n in NS:
    r = stats("RCA", n, T); ra = stats("RCA", n, A)
    for a in ["CLA", "CSELA"]:
        m = stats(a, n, T); ma = stats(a, n, A)
        dt = (m[0] - r[0]) / r[0] * 100; da = (ma[0] - ra[0]) / ra[0] * 100
        overlap = not (m[2] < r[1] or r[2] < m[1])
        say(f"N={n:<3} {a:<6} T_min {dt:+6.2f}%  ALMs {da:+6.2f}%  -> {'OVERLAP (within seed variation)' if overlap else 'separated'}")

say(); say("PLUS vs best hand-written design (lowest mean T_min among RCA/CLA/CSELA)")
for n in NS:
    best = min(["RCA", "CLA", "CSELA"], key=lambda a: stats(a, n, T)[0])
    p = stats("PLUS", n, T)[0]; b = stats(best, n, T)[0]
    pa = stats("PLUS", n, A)[0]; ba = stats(best, n, A)[0]
    say(f"N={n:<3} best={best:<6} T_min ratio {b/p:.2f}x faster, ALMs {100*(1-pa/ba):.1f}% fewer")

say(); say("Delay slope (ns per bit)")
for a in ARCHS:
    xs = NS; ys = [stats(a, n, T)[0] for n in NS]
    mx, my = st.mean(xs), st.mean(ys)
    ls = sum((x - mx) * (y - my) for x, y in zip(xs, ys)) / sum((x - mx) ** 2 for x in xs)
    two = (ys[3] - ys[2]) / 32
    say(f"{a:<6} least-squares over all widths {ls:.4f} | N=32->64 only {two:.4f}")

say(); say("Lowest mean DAP per width: " + ", ".join(f"N={n}: {min(ARCHS, key=lambda a: stats(a, n, DAP)[0])}" for n in NS))

os.makedirs("results", exist_ok=True)
open("results/summary.txt", "w").write("\n".join(out) + "\n")

tex = []
for a in ARCHS:
    cells = [f"{stats(a, n, T)[0]:.2f}" for n in NS] + [f"{stats(a, n, A)[0]:.1f}" for n in NS]
    tex.append(f"{a:<6}& " + " & ".join(cells) + r" \\")
open("results/table_II_rows.tex", "w").write("\n".join(tex) + "\n")

p = "paper/main.tex"
if os.path.exists(p):
    t = open(p).read()
    pat = re.compile(r"(% TABLE_II_ROWS_START\n).*?(% TABLE_II_ROWS_END)", re.S)
    if pat.search(t):
        open(p, "w").write(pat.sub(lambda m: m.group(1) + "\n".join(tex) + "\n" + m.group(2), t))
        print("Table II in paper/main.tex filled.")
    else:
        print("markers not found in paper/main.tex: paste results/table_II_rows.tex by hand.")
