# CPE202 Track 3 - Adder Architectures (RCA, CLA, CSELA, PLUS) on a Cyclone V FPGA

**Author:** Mohamed Galal (mg694855@gmail.com)

## Tools
* **Simulation:** ModelSim 10.1b
* **Synthesis:** Quartus Prime 25.1std.0 Build 1129 Lite Edition
* **Target Device:** Cyclone V `5CGXFC7C7F23C8`
* **Analysis & Plotting:** Python 3 with `matplotlib`

## Layout
```text
├── rtl/
│   ├── rca.v
│   ├── cla4.v
│   ├── cla.v
│   ├── lcu4.v
│   ├── cla16.v
│   ├── cla_h.v
│   ├── csela.v
│   ├── addr_plus.v
│   └── top_reg.v
├── tb/
│   └── tb_all.v          # Exhaustive for N=8; corner cases + 100,000 random vectors for wider N
├── synth/
│   ├── clk.sdc           # 1.0 ns clock constraint
│   ├── run_one.tcl
│   └── run_all.bat
├── results/
│   ├── results.csv
│   ├── raw_reports/
│   └── plots/
├── paper/
│   └── main.tex          # IEEE-style paper
├── parse_reports.py
├── analyze_results.py
└── plot_results.py
