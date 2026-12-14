# CPE202 Track 3 - Adder architectures (RCA, CLA, CSELA, PLUS) on a Cyclone V FPGA

Author: Mohamed Galal (241359@eru.edu.eg)

## Tools
- ModelSim 10.1b (simulation)
- Quartus Prime 25.1std.0 Build 1129 Lite Edition
- Device: Cyclone V 5CGXFC7C7F23C8
- Python 3 with matplotlib (plots)

## Layout
rtl/      rca.v cla4.v cla.v lcu4.v cla16.v cla_h.v csela.v addr_plus.v top_reg.v
tb/       tb_all.v  (exhaustive for N=8; corner cases + 100,000 random vectors for wider)
synth/    clk.sdc (1.0 ns clock), run_one.tcl, run_all.bat
results/  results.csv, raw_reports/, plots/
paper/    main.tex (IEEE-style paper)
parse_reports.py, analyze_results.py, plot_results.py

## Reproduce
1. Simulation (from the project root):
   vlib work
   vlog rtl/*.v tb/tb_all.v
   vsim -c work.tb_all -G N=8 -do "run -all; quit"      (repeat for N=16, 32, 64; expect errors=0)
2. Synthesis: edit QBIN in synth/run_all.bat, then run it (4 architectures x 4 widths x 3 seeds = 48 compiles).
   ARCH: 0=RCA 1=CLA 2=CSELA 3=PLUS (4=CLA-H, optional).
3. python parse_reports.py      -> results/results.csv
   python analyze_results.py    -> results/summary.txt, fills Table II
   python plot_results.py       -> results/plots/*.png

## Measurement method
Inputs and outputs are registered (top_reg.v). Clock constrained at 1.0 ns (deliberately unachievable).
T_min = 1.0 ns - worst setup slack over the two Slow 1100mV models (85C and 0C).
Area = ALMs from the fitter summary. Mean of three fitter seeds.
