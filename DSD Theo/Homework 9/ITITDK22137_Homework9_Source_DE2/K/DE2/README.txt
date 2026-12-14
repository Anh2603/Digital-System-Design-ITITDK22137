HOMEWORK 9 K4 - DE2 CYCLONE II

1. Giai nen nguyen ZIP. Mo K/DE2/HW9_DE2.qpf trong Quartus II 13.0 SP1
   da cai goi Cyclone II. Project dat san device EP2C35F672C6, top
   lock_de2_top, pin assignments va clock 50 MHz (20 ns).
2. Chay Processing > Start Compilation. Chup Flow Summary (model chip,
   so logic elements, registers, pins) va TimeQuest Setup/Hold Summary.
   Dien slack thuc te vao bao cao. Tep nap la output_files/HW9_DE2.sof.
3. Trong Programmer, chon USB-Blaster, dung .sof trong che do JTAG va
   bat Program/Configure. Tren board, SW17 = 1 de reset, ha SW17 = 0 de chay.
4. Dung SW[3:0] nhap tung chu so BCD; nhan va nha KEY0 sau moi chu so.
   Nhap 2, 0, 2, 6 de mo khoa. LEDG0 sang va HEX3..0 hien 0PEn.
   Nhan bat ky KEY nao de khoa lai. Nhap sai ba lan lien tiep de xem
   cac LED do va xanh chop. Bat SW17 de xoa bao dong. Chup anh mo
   khoa va quay ngan che do bao dong de thay den dang chop.
5. K3 van dung K/tb_lock.v. De kiem tra them top DE2 tren may:
   iverilog -g2012 -s tb_lock_de2 -o de2_sim ../lock_core.v ../debounce.v lock_de2_top.v tb_lock_de2.v
   vvp de2_sim

So do chan: Altera DE2 User Manual v1.6, Tables 4.1-4.5.
https://dcenet.fel.cvut.cz/edu/fpga/de2/DE2_UserManual_1.6.pdf
