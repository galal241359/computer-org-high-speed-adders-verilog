# usage (run from an empty work folder):
#   quartus_sh -t run_one.tcl <N> <ARCH> <SEED> <project_base_dir>
# ARCH: 0=RCA 1=CLA 2=CSELA 3=PLUS 4=CLA-H
package require ::quartus::project
package require ::quartus::flow

set N    [lindex $quartus(args) 0]
set ARCH [lindex $quartus(args) 1]
set SEED [lindex $quartus(args) 2]
set BASE [file normalize [lindex $quartus(args) 3]]

project_new top_reg -overwrite
set_global_assignment -name FAMILY "Cyclone V"
set_global_assignment -name DEVICE 5CGXFC7C7F23C8
set_global_assignment -name TOP_LEVEL_ENTITY top_reg
foreach f [lsort [glob -directory "$BASE/rtl" *.v]] {
    set_global_assignment -name VERILOG_FILE $f
}
set_global_assignment -name SDC_FILE "$BASE/synth/clk.sdc"
set_global_assignment -name SEED $SEED
set_parameter -name N $N
set_parameter -name ARCH $ARCH
execute_flow -compile
project_close
