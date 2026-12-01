# Ex30 — 1-of-8 Decoder with Unused Codes

Nguyen Trung Anh — ITITDK22137

## Mapping và thao tác

- Đầu vào: SW[2:0] sel, SW[17:16] model
- Đầu ra theo đề: LEDR[7:0] res, LEDG7 agree - For sel = 6, 7 the models may disagree on the board - explain why that is allowed.
- KEY0: nhấn tạo cạnh lên của clk; thả tạo cạnh xuống. Ex19 dịch khi THẢ KEY0.
- LEDG8 hiển thị clk. Nhấn giữ KEY3 để HEX7..HEX0 hiện 00022137, thả để về dữ liệu.
- Sơ đồ kết nối chi tiết: xem các assign và DUT trong de2_top_ex30.v.

## Chuẩn bị và trình tự

Giữ KEY3 thả trong khi test. Thực hiện các hàng theo thứ tự; đặt switch ổn định trước cạnh clock. Các giá trị A..F và chuỗi như A5 là hệ hex; số có ghi decimal là thập phân.
Lặp lại các test cho SW17:16 = 00 (gate), 01 (data-flow), 10 (behavioral). LEDG7 báo agree; với Ex30 mã 6/7 và Ex31 input 0, không yêu cầu agree.

- sel=6,7 là don't-care: không yêu cầu LEDG7 sáng và không khẳng định output cụ thể.

## Board test table

| Test | Input / action | Expected output | Observed output | Result |
|---|---|---|---|---|
| 1 | SW2:0=0 | res=01; agree=1 | | |
| 2 | SW2:0=2 | res=04; agree=1 | | |
| 3 | SW2:0=5 | res=20; agree=1 | | |
| 4 | SW2:0=6, then 7 | Unused codes: any output is permitted; record each model; agree is not required | | |

## Bằng chứng cần lưu

1. Top-level code có tên và ID.
2. Flow Summary sau Full Compilation thành công, kèm tài nguyên và nhận xét warning.
3. RTL Viewer.
4. Ảnh chức năng và bảng test đã điền theo board thật.
5. Ảnh giữ KEY3 hiển thị 00022137.

Các cột Observed output và Result được để trống có chủ ý; điền sau khi đo trên kit.
