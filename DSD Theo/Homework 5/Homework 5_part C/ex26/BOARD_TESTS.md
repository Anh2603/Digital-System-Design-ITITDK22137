# Ex26 — 4-to-1 1-bit Multiplexer Using an if Statement

Nguyen Trung Anh — ITITDK22137

## Mapping và thao tác

- Đầu vào: SW[3:0] a..d, SW[5:4] s, SW[17:16] model select
- Đầu ra theo đề: LEDR0 selected o, LEDG0-2 three models, LEDG7 agree - Reference top level given in Section 5.4.
- KEY0: nhấn tạo cạnh lên của clk; thả tạo cạnh xuống. Ex19 dịch khi THẢ KEY0.
- LEDG8 hiển thị clk. Nhấn giữ KEY3 để HEX7..HEX0 hiện 00022137, thả để về dữ liệu.
- Sơ đồ kết nối chi tiết: xem các assign và DUT trong de2_top_ex26.v.

## Chuẩn bị và trình tự

Giữ KEY3 thả trong khi test. Thực hiện các hàng theo thứ tự; đặt switch ổn định trước cạnh clock. Các giá trị A..F và chuỗi như A5 là hệ hex; số có ghi decimal là thập phân.
Lặp lại các test cho SW17:16 = 00 (gate), 01 (data-flow), 10 (behavioral). LEDG7 báo agree; với Ex30 mã 6/7 và Ex31 input 0, không yêu cầu agree.

## Board test table

| Test | Input / action | Expected output | Observed output | Result |
|---|---|---|---|---|
| 1 | SW3:0=A; SW5:4=00 | selected output=0 | | |
| 2 | Keep data A; SW5:4=01 | selected output=1 | | |
| 3 | Keep data A; SW5:4=10 | selected output=0 | | |
| 4 | Keep data A; SW5:4=11 | selected output=1 | | |

## Bằng chứng cần lưu

1. Top-level code có tên và ID.
2. Flow Summary sau Full Compilation thành công, kèm tài nguyên và nhận xét warning.
3. RTL Viewer.
4. Ảnh chức năng và bảng test đã điền theo board thật.
5. Ảnh giữ KEY3 hiển thị 00022137.

Các cột Observed output và Result được để trống có chủ ý; điền sau khi đo trên kit.
