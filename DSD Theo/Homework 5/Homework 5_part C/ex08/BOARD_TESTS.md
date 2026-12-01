# Ex08 — Tri-State Element Using a Concurrent Assignment

Nguyen Trung Anh — ITITDK22137

## Mapping và thao tác

- Đầu vào: SW0 ia, SW1 ta, SW2 ib, SW3 tb
- Đầu ra theo đề: LEDR0 bus pin, LEDG0 A enabled, LEDG1 B enabled, LEDR17 contention warning - Compute contention = ~ta & ~tb & (ia != ib) in the top level; never build real contention on the board.
- KEY0: nhấn tạo cạnh lên của clk; thả tạo cạnh xuống. Ex19 dịch khi THẢ KEY0.
- LEDG8 hiển thị clk. Nhấn giữ KEY3 để HEX7..HEX0 hiện 00022137, thả để về dữ liệu.
- Sơ đồ kết nối chi tiết: xem các assign và DUT trong de2_top_ex08.v.

## Chuẩn bị và trình tự

Giữ KEY3 thả trong khi test. Thực hiện các hàng theo thứ tự; đặt switch ổn định trước cạnh clock. Các giá trị A..F và chuỗi như A5 là hệ hex; số có ghi decimal là thập phân.

- Hai driver được giữ riêng; một mux và một output tri-state duy nhất lái LEDR0. Khi tranh chấp, LEDR17 bật và output bị vô hiệu hóa. Không nối hai driver trái mức lên pin thật.

## Board test table

| Test | Input / action | Expected output | Observed output | Result |
|---|---|---|---|---|
| 1 | SW1=0, SW3=1, SW0=1, SW2=0 | A only; bus=1; contention LEDR17=0 | | |
| 2 | SW1=1, SW3=0, SW0=1, SW2=0 | B only; bus=0; contention=0 | | |
| 3 | SW1=0, SW3=0, SW0=1, SW2=1 | Both request same value; bus=1; contention=0 | | |
| 4 | SW1=0, SW3=0, SW0=1, SW2=0 | Conflict detected; LEDR17=1; physical bus driver disabled | | |
| 5 | SW1=1, SW3=1 | Both disabled; bus high-Z; LEDG0=LEDG1=0 | | |

## Bằng chứng cần lưu

1. Top-level code có tên và ID.
2. Flow Summary sau Full Compilation thành công, kèm tài nguyên và nhận xét warning.
3. RTL Viewer.
4. Ảnh chức năng và bảng test đã điền theo board thật.
5. Ảnh giữ KEY3 hiển thị 00022137.

Các cột Observed output và Result được để trống có chủ ý; điền sau khi đo trên kit.
