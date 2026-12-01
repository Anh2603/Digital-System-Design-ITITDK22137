# ModelSim script; run e.g. "do sim/ex1.do" from lab8 directory.
# Normalizes paths from this file location.
set _lab5_dir [file normalize [file join [file dirname [info script]] ..]]
cd $_lab5_dir
if {![file exists work]} { vlib work }
vmap work work
# Program files are kept at project root so Verilog $readmemh works.
if {![file exists alu.tv]} {file copy tb/alu.tv alu.tv}
eval vlog [glob rtl/*.v]
eval vlog [glob tb/tb_*.v]
foreach test {tb_mux2 tb_adder tb_signext tb_flopenr tb_regfile tb_aludec tb_maindec tb_mem} {
    puts "========== $test =========="
    vsim work.$test
    run -all
    quit -sim
}
puts "========== tb_alu (E1.2 and E1.3) =========="
vsim work.tb_alu
view wave
add wave sim:/tb_alu/alucontrol
add wave sim:/tb_alu/a
add wave sim:/tb_alu/b
add wave sim:/tb_alu/result
add wave sim:/tb_alu/zero
add wave sim:/tb_alu/exp_result
add wave sim:/tb_alu/exp_zero
radix hex
run -all
wave zoomfull
