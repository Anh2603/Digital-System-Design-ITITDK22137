# ModelSim script; run e.g. "do sim/ex1.do" from lab8 directory.
# Normalizes paths from this file location.
set _lab5_dir [file normalize [file join [file dirname [info script]] ..]]
cd $_lab5_dir
if {![file exists work]} { vlib work }
vmap work work
onfinish stop
vlog [glob rtl/*.v]
vlog tb/tb_controller.v
vsim work.tb_controller
view wave
add wave sim:/tb_controller/*
radix hex
run -all
wave zoomfull
