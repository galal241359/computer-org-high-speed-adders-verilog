# High-Speed Adder Architectures on a Cyclone V FPGA (CPE202 Track 3)

**Author:** Mohamed Galal (`mg694855@gmail.com`)  
**Course:** CPE202 — Computer Organization (Fall 2026)  
**Repository:** [galal241359/computer-org-high-speed-adders-verilog](https://github.com/galal241359/computer-org-high-speed-adders-verilog)

---

## Overview

This project investigates the hardware trade-offs between **critical-path delay ($T_{\min}$)**, **logic utilization (ALMs)**, and **Delay–Area Product ($\text{DAP} = T_{\min} \times \text{ALMs}$)** across multiple $N$-bit binary adder architectures ($N \in \{8, 16, 32, 64\}$) synthesized on an Intel Cyclone V FPGA.

### Evaluated Architectures
| Code | Architecture | Description |
| :---: | :--- | :--- |
| `0` | **RCA** | Ripple-Carry Adder (`rca.v`) — linear $O(N)$ carry propagation baseline |
| `1` | **CLA** | Block-Ripple Carry-Lookahead Adder (`cla.v`, `cla4.v`) — 4-bit lookahead blocks with ripple carry between groups |
| `2` | **CSELA** | Carry-Select Adder (`csela.v`) — speculative dual-chain addition with carry-selected multiplexing |
| `3` | **PLUS** | Vendor-Inferred Adder (`addr_plus.v`) — behavioral `a + b + cin` mapped to dedicated Cyclone V carry chains |
| `4` | **CLA-H** *(optional)* | Hierarchical Multi-Level Carry-Lookahead Adder (`cla_h.v`, `cla16.v`, `lcu4.v`) for $N \in \{16, 32, 64\}$ |

---

## Tools & Target Hardware

* **RTL Simulation:** ModelSim 10.1b
* **FPGA Synthesis & Timing Analysis:** Intel Quartus Prime 25.1std.0 Build 1129 Lite Edition
* **Target FPGA Device:** Cyclone V `5CGXFC7C7F23C8`
* **Data Parsing, Statistics & Plotting:** Python 3 (`csv`, `statistics`, `matplotlib`)

---

## Repository Structure

```text
├── rtl/
│   ├── rca.v             # Parameterized N-bit Ripple-Carry Adder
│   ├── cla4.v            # 4-bit Carry-Lookahead block with group P/G outputs
│   ├── cla.v             # Block-ripple Carry-Lookahead Adder
│   ├── lcu4.v            # 4-bit Lookahead Carry Unit
│   ├── cla16.v           # 16-bit two-level Carry-Lookahead Adder
│   ├── cla_h.v           # Hierarchical Carry-Lookahead Adder (N = 16, 32, 64)
│   ├── csela.v           # Carry-Select Adder
│   ├── addr_plus.v       # Behavioral '+' adder (FPGA carry-chain baseline)
│   └── top_reg.v         # Registered wrapper for accurate register-to-register STA
├── tb/
│   └── tb_all.v          # Self-checking testbench (exhaustive for N=8; corner cases + 100k random vectors for N>8)
├── synth/
│   ├── clk.sdc           # 1.0 ns target clock constraint for worst-case slack extraction
│   ├── run_one.tcl       # Quartus Tcl script for single (N, ARCH, SEED) compilation
│   └── run_all.bat       # Batch script running 48 syntheses (4 architectures x 4 widths x 3 seeds)
├── results/
│   ├── results.csv       # Extracted F_max, ALMs, and T_min across all runs
│   ├── summary.txt       # Statistical summary (mean, min/max across seeds, scaling slopes, DAP)
│   ├── table_II_rows.tex # Auto-generated LaTeX table rows for the IEEE paper
│   ├── raw_reports/      # Archived Fitter and STA summary reports
│   └── plots/            # High-resolution (300 DPI) Delay, Area, and DAP plots
├── paper/
│   └── main.tex          # 4–6 page IEEE double-column conference paper source
├── parse_reports.py      # Extracts ALMs and worst-corner setup slack into results/results.csv
├── analyze_results.py    # Computes seed statistics, scaling slopes, and updates Table II in paper/main.tex
└── plot_results.py       # Generates fig_delay.png, fig_area.png, and fig_adp.png├── analyze_results.py
└── plot_results.py
