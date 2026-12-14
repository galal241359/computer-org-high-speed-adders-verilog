# Deliberately tighter than any adder here can meet, so the fitter optimizes timing to its limit.
# T_min is later computed as: period - worst setup slack (see parse_reports.py).
create_clock -name clk -period 1.0 [get_ports clk]
derive_clock_uncertainty
