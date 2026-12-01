# Huong dan nhanh Part B: E01, E01b, E02

**Khong can kit DE2-Cyclone II.** Chay tren WSL Ubuntu (Windows 11).

1. Mo thu muc `10A_sv_oop` trong Ubuntu terminal. Chay `chmod +x scripts/*.sh */run.sh run_all.sh` neu moi giai nen tu Windows.
2. E01 - Data types:
   ```bash
   cd 01_data_types
   ./run.sh
   ```
   Chup terminal -> **Figure E01.1**. Sau do `./run.sh swap` -> **Figure E01.2**. Ket qua packed struct du kien chuyen `a3c` thanh `3ca`.
3. E01b - Four-state values:
   ```bash
   cd ../01b_four_state_x
   ./run.sh
   ```
   Chup Icarus -> **Figure E01b.1**. Chay `./run.sh verilator` -> **Figure E01b.2**, so sanh X/Z.
4. E02 - Arrays and queues:
   ```bash
   cd ../02_arrays_queues
   ./run.sh
   ```
   Chup -> **Figure E02.1**. Chay `./run.sh experiment` -> **Figure E02.2**.
5. Moi screenshot can hien thi command, username/date va day du output. Khong thay ket qua chay thuc te bang ket qua du doan.

## Cai dat phan mem tren WSL Ubuntu

```bash
sudo apt update
sudo apt install -y verilator iverilog z3 make g++
```

Neu `verilator` da cai nhung qua cu, can nang cap len 5.x moi hon de ho tro cac Example randomization va coverage. File goc (tu giang vien) khong nam trong ZIP nay; bo source nay duoc viet moi dua theo Homework 6.
