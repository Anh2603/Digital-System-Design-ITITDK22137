# Ex40 — Pipelined 18x18 Multiplier - Multiplication Inside the always Block, Pipeline Stages as Single Registers

Nguyen Trung Anh — ITITDK22137

## Mapping và thao tác

- Đầu vào: KEY0 clk, SW[8:0] a (9 LSBs), SW[17:9] b (9 LSBs)
- Đầu ra theo đề: HEX7-HEX0 mult[31:0], LEDR[3:0] mult[35:32] - Press KEY0 five times before the product appears - document this.; as Example 39 - Compare the Quartus resource usage with Example 39.
- KEY0: nhấn tạo cạnh lên của clk; thả tạo cạnh xuống. Ex19 dịch khi THẢ KEY0.
- LEDG8 hiển thị clk. Nhấn giữ KEY3 để HEX7..HEX0 hiện 00022137, thả để về dữ liệu.
- Sơ đồ kết nối chi tiết: xem các assign và DUT trong de2_top_ex40.v.

## Chuẩn bị và trình tự

Giữ KEY3 thả trong khi test. Thực hiện các hàng theo thứ tự; đặt switch ổn định trước cạnh clock. Các giá trị A..F và chuỗi như A5 là hệ hex; số có ghi decimal là thập phân.

- Giữ input ổn định và nhấn KEY0 đủ 5 lần để kết quả mới xuất hiện. Không có reset; bỏ qua giá trị pipeline ban đầu.

## Board test table

| Test | Input / action | Expected output | Observed output | Result |
|---|---|---|---|---|
| 1 | a=3 (SW8:0), b=5 (SW17:9); press KEY0 five times | mult=15; HEX=0000000F; upper LEDs=0 | | |
| 2 | a=100, b=200; press KEY0 five times | mult=20000; HEX=00004E20 | | |
| 3 | a=511, b=511; press KEY0 five times | mult=261121; HEX=0003FC01 | | |
| 4 | a=0, b=511; press KEY0 five times | mult=0 | | |

## Bằng chứng cần lưu

1. Top-level code có tên và ID.
2. Flow Summary sau Full Compilation thành công, kèm tài nguyên và nhận xét warning.
3. RTL Viewer.
4. Ảnh chức năng và bảng test đã điền theo board thật.
5. Ảnh giữ KEY3 hiển thị 00022137.

Các cột Observed output và Result được để trống có chủ ý; điền sau khi đo trên kit.
