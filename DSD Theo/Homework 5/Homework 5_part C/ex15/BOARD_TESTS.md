# Ex15 — 4-bit Signed Up Counter with Asynchronous Reset

Nguyen Trung Anh — ITITDK22137

## Mapping và thao tác

- Đầu vào: KEY0 clk, KEY1 clr
- Đầu ra theo đề: HEX0 magnitude |q|, LEDG0 sign (1 = negative) - Compute sign and magnitude in the top level.
- KEY0: nhấn tạo cạnh lên của clk; thả tạo cạnh xuống. Ex19 dịch khi THẢ KEY0.
- LEDG8 hiển thị clk. Nhấn giữ KEY3 để HEX7..HEX0 hiện 00022137, thả để về dữ liệu.
- Sơ đồ kết nối chi tiết: xem các assign và DUT trong de2_top_ex15.v.

## Chuẩn bị và trình tự

Giữ KEY3 thả trong khi test. Thực hiện các hàng theo thứ tự; đặt switch ổn định trước cạnh clock. Các giá trị A..F và chuỗi như A5 là hệ hex; số có ghi decimal là thập phân.

## Board test table

| Test | Input / action | Expected output | Observed output | Result |
|---|---|---|---|---|
| 1 | Press and release KEY1 | magnitude=0; sign LEDG0=0 | | |
| 2 | Press KEY0 seven times | q=+7; HEX0=7; sign=0 | | |
| 3 | Press KEY0 once | q=-8; HEX0=8; sign=1 | | |
| 4 | Press KEY0 seven times | q=-1; HEX0=1; sign=1 | | |

## Bằng chứng cần lưu

1. Top-level code có tên và ID.
2. Flow Summary sau Full Compilation thành công, kèm tài nguyên và nhận xét warning.
3. RTL Viewer.
4. Ảnh chức năng và bảng test đã điền theo board thật.
5. Ảnh giữ KEY3 hiển thị 00022137.

Các cột Observed output và Result được để trống có chủ ý; điền sau khi đo trên kit.
