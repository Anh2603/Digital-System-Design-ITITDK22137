# RISC‑V SoC trên DE2 Cyclone II

Project cho Terasic DE2 dùng FPGA **EP2C35F672C6**, clock **50 MHz**. Các project Quartus và firmware HEX cho board đã được cấu hình sẵn. Sử dụng **Quartus II 13.0 SP1 Web Edition** có gói hỗ trợ **Cyclone II**.

## Nạp kit

1. Giải nén cả thư mục, giữ nguyên thư mục con.
2. Mở file `.qpf` tương ứng trong `fpga/de2/labNN_de2/`. Ví dụ Lab 0 dùng `fpga/de2/lab00_de2/lab00_de2.qpf`.
3. Chọn **Processing → Start Compilation**. Sau khi compile xong, mở **Tools → Programmer**, chọn **USB‑Blaster** và chế độ **JTAG**, rồi thêm `output_files/labNN_de2.sof` trong thư mục project đang mở.
4. Tick **Program/Configure**, bấm **Start**, đợi báo hoàn thành. **KEY0** là reset đối với các bài SoC. Lab 0 và Lab 1 phản hồi trực tiếp theo switch.

Nếu chỉ có kit DE2-70 hoặc DE2-115, hãy dùng pin assignments và device tương ứng với model đó.

| Project | Kiểm tra trên kit | Ô Evidence |
|---|---|---|
| Lab 00 | SW14–SW0 hiện trên LEDR14–LEDR0. LEDR15 nhấp nháy. | L0.E4 |
| Lab 01 | SW3–SW0 là a, SW7–SW4 là b, SW11–SW8 là mã ALU. LEDR7–LEDR0 hiển thị kết quả thấp 8 bit. LEDR15 sáng khi kết quả 32 bit bằng 0. | L1.E4 |
| Lab 07 | Gạt switch trước khi reset. LEDR hiện switch ban đầu, sau đó chạy đuổi. SW3–SW0 chỉnh tốc độ. | L7.E3 |
| Lab 08 | LEDR0 nhấp nháy khoảng 1 Hz. LEDR15–LEDR1 hiển thị switch tương ứng. | L8.E4 |
| Lab 09 | Mở terminal rồi reset để lấy tiêu đề, giá trị switch, bảng bình phương và dòng `done`. | L9.E4 |
| Lab 10, tùy chọn | Terminal in hai tổng popcount, số chu kỳ của từng cách và `mismatches = 0`. | L10.E3 |
| Lab 11 | Chụp báo cáo **Fitter → Resource Section** và **TimeQuest Timing Analyzer**. Mở terminal, reset và chụp dòng `RESULT OK` cùng ảnh kit. | L11.E3–E5 |
| Lab 13, tùy chọn | Terminal in số chu kỳ sao chép 256 word bằng CPU/DMA và `errors = 0`. | L13.E6 |

Lab 1, mã ALU trên SW11–SW8 lần lượt là `0000` ADD, `1000` SUB, `0001` SLL, `0010` SLT, `0011` SLTU, `0100` XOR, `0101` SRL, `1101` SRA, `0110` OR, `0111` AND. Ví dụ SW11–SW0 bằng `0x023` hiển thị `05` trên LEDR7–LEDR0.

### UART trên DE2

Dùng cổng **DB9 RS‑232** trên kit với cổng serial RS‑232 của máy hoặc adapter **USB‑to‑RS‑232**. Mở PuTTY/Tera Term với **115200 baud, 8 data bits, no parity, 1 stop bit, no flow control**. USB‑Blaster dùng cho JTAG. USB‑UART TTL 3,3 V dành cho giao tiếp TTL và không dùng trực tiếp với cổng DB9 RS‑232 của DE2.

## Chạy mô phỏng trong Ubuntu hoặc WSL

Cần Icarus Verilog và GTKWave. Từ thư mục `RISCV_SoC_DE2`:

```bash
bash run_lab.sh all
bash run_lab.sh 9
gtkwave sim/tb_l9.vcd
```

Log xuất vào `logs/`, waveform VCD xuất vào `sim/`. Lab 2–6 và Lab 12 làm bằng mô phỏng. `bash tools/check_de2.sh` chạy các test nhanh của top-level DE2 và dùng đúng các đường dẫn source trong QSF.

## Firmware và mã nguồn

- Bản port được dựng từ các listing trong `DSD_Final_Project_Manual_RISCV_SoC_FPGA.docx`. Các module hoặc dữ liệu minh họa không in đầy đủ trong tài liệu được bổ sung, gồm SoC trung gian Lab 8/9, phần kết nối DMA, vector immediate và chương trình kiểm tra ISA.
- HEX cài sẵn được tạo từ firmware RV32I assembly tham chiếu, có mã trong `sw/reference_asm/`. Bạn có thể chạy ngay với HEX này. Dùng số chu kỳ, CPI và speed-up đo được từ lần chạy của bạn vì chương trình assembly có thể cho số khác bản C trong manual. Lab 6 của bản tham chiếu dùng phép duyệt tìm min/max, còn listing C trong manual có sort.
- Để lấy ELF/disassembly và chạy firmware từ listing C, cài `riscv64-unknown-elf-gcc`, binutils RISC‑V và Python 3, rồi chạy `bash tools/build_c_firmware.sh`. Kết quả `.elf`, `.lst` và các HEX của bộ GCC nằm trong `sw/build/c/`. Script cập nhật cả HEX mô phỏng và HEX board khi build thành công. Chạy lại Quartus sau khi đổi firmware board. `python3 tools/build_reference.py` tái tạo firmware assembly tham chiếu.
- Đã chạy RTL bằng Icarus Verilog trong môi trường kiểm tra. Xem `VERIFICATION.txt` để biết phạm vi xác minh. Tạo `.sof` bằng Quartus trên máy của bạn.

Nguồn đối chiếu cấu hình DE2

- [Terasic DE2 User Manual](https://www-ug.eceg.toronto.edu/msl/manuals/DE2_User_Manual.pdf)
- [Quartus II Web Edition 13.0 SP1 và device support](https://www.altera.com/downloads/fpga-development-tools/quartus-ii-web-edition-design-software-version-13-0sp1-windows)
