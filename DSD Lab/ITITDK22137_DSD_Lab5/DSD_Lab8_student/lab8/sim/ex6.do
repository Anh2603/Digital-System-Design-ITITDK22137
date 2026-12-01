# ModelSim script; run e.g. "do sim/ex1.do" from lab8 directory.
# Normalizes paths from this file location.
set _lab5_dir [file normalize [file join [file dirname [info script]] ..]]
cd $_lab5_dir
if {![file exists work]} { vlib work }
vmap work work
onfinish stop
# Critical: do not compile base and experiment-6 decoder/datapath together.
# Remove stale units from work library by using a fresh work_exp6 library.
if {![file exists work_exp6]} {vlib work_exp6}
vmap work_exp6 work_exp6
vlog -work work_exp6 rtl/adder.v
vlog -work work_exp6 rtl/alu.v
vlog -work work_exp6 rtl/dmem.v
vlog -work work_exp6 rtl/flopenr.v
vlog -work work_exp6 rtl/imem.v
vlog -work work_exp6 rtl/mux2.v
vlog -work work_exp6 rtl/regfile.v
vlog -work work_exp6 rtl/sl2.v
vlog -work work_exp6 exp6/immext.v
vlog -work work_exp6 exp6/aludec.v
vlog -work work_exp6 exp6/controller.v
vlog -work work_exp6 exp6/datapath.v
vlog -work work_exp6 exp6/maindec.v
vlog -work work_exp6 exp6/mips.v
vlog -work work_exp6 rtl/top.v tb/tb_controller_x.v tb/tb_top.v
puts "==== E6 controller bne/ori ===="
vsim work_exp6.tb_controller_x
run -all
quit -sim
puts "==== E6 test_ext ===="
vsim -GPROG=test_ext work_exp6.tb_top
run -all
quit -sim
puts "==== E6 lab6_prog1 ===="
vsim -GPROG=lab6_prog1 work_exp6.tb_top
run -all
quit -sim
puts "==== E6 lab6_prog2 ===="
vsim -GPROG=lab6_prog2 work_exp6.tb_top
run -all
quit -sim
puts "==== E6 memfile ===="
vsim -GPROG=memfile work_exp6.tb_top
run -all
quit -sim
