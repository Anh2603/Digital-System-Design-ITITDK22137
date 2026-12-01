# ModelSim script; run e.g. "do sim/ex1.do" from lab8 directory.
# Normalizes paths from this file location.
set _lab5_dir [file normalize [file join [file dirname [info script]] ..]]
cd $_lab5_dir
if {![file exists work]} { vlib work }
vmap work work
onfinish stop
vlog [glob rtl/*.v]
vlog tb/tb_top_manual.v tb/tb_top.v
puts "==== E4 tb_top_manual  ===="
vsim work.tb_top_manual
run -all
quit -sim
puts "==== E4 tb_top memfile ===="
vsim -GPROG=memfile work.tb_top
run -all
quit -sim
puts "==== E4 tb_top fib ===="
vsim -GPROG=fib work.tb_top
run -all
quit -sim
