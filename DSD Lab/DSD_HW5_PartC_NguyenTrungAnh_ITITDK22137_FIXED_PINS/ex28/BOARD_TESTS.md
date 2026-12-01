# Ex28 — 3-to-1 1-bit Multiplexer with a 1-bit Latch

Nguyen Trung Anh — ITITDK22137

## Mapping và thao tác

- Đầu vào: SW[3:0] a..d, SW[5:4] s, SW[17:16] model
- Đầu ra theo đề: LEDR0, LEDG0-2, LEDG7 agree - Read the Quartus warning 'inferred latch' and include it in the report.
- KEY0: nhấn tạo cạnh lên của clk; thả tạo cạnh xuống. Ex19 dịch khi THẢ KEY0.
- LEDG8 hiển thị clk. Nhấn giữ KEY3 để HEX7..HEX0 hiện 00022137, thả để về dữ liệu.
- Sơ đồ kết nối chi tiết: xem các assign và DUT trong de2_top_ex28.v.

## Chuẩn bị và trình tự

Giữ KEY3 thả trong khi test. Thực hiện các hàng theo thứ tự; đặt switch ổn định trước cạnh clock. Các giá trị A..F và chuỗi như A5 là hệ hex; số có ghi decimal là thập phân.
Lặp lại các test cho SW17:16 = 00 (gate), 01 (data-flow), 10 (behavioral). LEDG7 báo agree; với Ex30 mã 6/7 và Ex31 input 0, không yêu cầu agree.

- Ngoại lệ theo bảng 5.3: Ex28 chạy cả ba model và có inferred latch. Ghi lại cảnh báo latch/feedback; không sửa thành mux có default vì sẽ đổi chức năng giữ.

## Board test table

| Test | Input / action | Expected output | Observed output | Result |
|---|---|---|---|---|
| 1 | SW3:0=2; SW5:4=00 | output=0; initializes latch | | |
| 2 | SW5:4=01 | output=1 from b | | |
| 3 | SW5:4=10 | output=0 from c | | |
| 4 | SW5:4=11, then change SW3:0=F | output holds 0; latch closed | | |

## Bằng chứng cần lưu

1. Top-level code có tên và ID.
2. Flow Summary sau Full Compilation thành công, kèm tài nguyên và nhận xét warning.
3. RTL Viewer.
4. Ảnh chức năng và bảng test đã điền theo board thật.
5. Ảnh giữ KEY3 hiển thị 00022137.

Các cột Observed output và Result được để trống có chủ ý; điền sau khi đo trên kit.
