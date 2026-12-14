HOMEWORK 9 - ITITDK22137
Ma nguon, testbench va lenh chay theo tung cau cua Homework 9.

EDA Playground: Giai nen ZIP. Chon tung thu muc theo ma cau.
Dan noi dung file thiet ke (.v khong co tien to tb_) vao Design,
va file tb_*.v vao Testbench. Neu cau co nhieu module thiet ke,
co the dan chung cac module can cho bai test vao o Design.
Chon Verilog/SystemVerilog va Icarus Verilog. Bat dau tu C3.
I1 doc file decoder.tv. Dat file nay cung thu muc chay mo phong.
Khi can VCD, them +wave vao sau lenh vvp cho cac cau C3–J3.
F4 va K tu tao VCD. Vi du: vvp c3 +wave tao c3.vcd.
Cau K dung lock_core.v va debounce.v cho testbench tb_lock.v.
K4 dung DE2 Cyclone II. Mo K/DE2/HW9_DE2.qpf trong Quartus II.
Xem K/DE2/README.txt de bien dich, nap board va chup minh chung.

Terminal: Chuyen vao thu muc cua cau, sau do chay cac lenh duoi day.
I2 co hai lan chay. Lan i2_bad du kien phat hien loi va tra ve loi.
Xem I2/tutorial_test.txt de chay tb_seq.v goc khi co ma tutorial.

Chay lint tu thu muc goc bang bash H3/run_lint.sh.
Log mo phong, waveform va minh chung chay board duoc chen vao bao cao sau.

[C3]
iverilog -g2012 -s tb_bcd_ge5 -o c3 bcd_ge5.v tb_bcd_ge5.v
vvp c3

[D6]
iverilog -g2012 -s tb_mux8 -o d6 mux8_case.v mux8_tree.v tb_mux8.v
vvp d6

[D7]
iverilog -g2012 -s tb_comparator4 -o d7 comparator4.v tb_comparator4.v
vvp d7

[E4]
iverilog -g2012 -s tb_counter60 -o e4 counter60.v tb_counter60.v
vvp e4

[F2]
iverilog -g2012 -s tb_detect1010 -o f2 moore1010.v mealy1010.v tb_detect1010.v
vvp f2

[F4]
iverilog -g2012 -s tb_traffic -o f4 traffic_min3.v tb_traffic.v
vvp f4
# Bai test bo sung, tao traffic_extended.vcd
vvp f4 +extend_green

[H1]
iverilog -g2012 -s tb_corrected -o h1 corrected.v tb_corrected.v
vvp h1

[I1]
iverilog -g2012 -s tb_decoder24 -o i1 decoder24.v tb_decoder24.v
vvp i1

[I2]
iverilog -g2012 -s tb_bcd -o i2_ok bcd_counter.v tb_bcd.v
vvp i2_ok

iverilog -g2012 -s tb_bcd -Ptb_bcd.FAULTY=1 -o i2_bad bcd_counter.v tb_bcd.v
vvp i2_bad

[J3]
iverilog -g2012 -s tb_gcd6 -o j3 gcd6.v tb_gcd6.v
vvp j3

[K]
iverilog -g2012 -s tb_lock -o k3 lock_core.v debounce.v tb_lock.v
vvp k3
