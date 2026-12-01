# ModelSim script; run e.g. "do sim/ex1.do" from lab8 directory.
# Normalizes paths from this file location.
set _lab5_dir [file normalize [file join [file dirname [info script]] ..]]
cd $_lab5_dir
if {![file exists work]} { vlib work }
vmap work work
onfinish stop
vlog [glob rtl/*.v]
vlog tb/tb_fetch.v tb/tb_top.v
vsim work.tb_fetch
view wave
add wave sim:/tb_fetch/*
radix hex
run -all
wave zoomfull
puts "===== E3 fetch waveform above ====="
quit -sim
puts "==== E3: prog_b_alu ===="
vsim -GPROG=prog_b_alu work.tb_top
run -all
quit -sim
puts "==== E3: prog_c_mem ===="
vsim -GPROG=prog_c_mem work.tb_top
run -all
quit -sim
puts "==== E3: prog_d_branch ===="
vsim -GPROG=prog_d_branch work.tb_top
run -all
quit -sim
