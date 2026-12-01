# Ex37 — Unsigned 8-bit Greater-or-Equal Comparator

Nguyen Trung Anh — ITITDK22137

## Mapping và thao tác

- Đầu vào: SW[7:0] a, SW[15:8] b
- Đầu ra theo đề: LEDG0 cmp, HEX7-HEX6 a, HEX5-HEX4 b, LEDG7 agree
- KEY0: nhấn tạo cạnh lên của clk; thả tạo cạnh xuống. Ex19 dịch khi THẢ KEY0.
- LEDG8 hiển thị clk. Nhấn giữ KEY3 để HEX7..HEX0 hiện 00022137, thả để về dữ liệu.
- Sơ đồ kết nối chi tiết: xem các assign và DUT trong de2_top_ex37.v.

## Chuẩn bị và trình tự

Giữ KEY3 thả trong khi test. Thực hiện các hàng theo thứ tự; đặt switch ổn định trước cạnh clock. Các giá trị A..F và chuỗi như A5 là hệ hex; số có ghi decimal là thập phân.

## Board test table

| Test | Input / action | Expected output | Observed output | Result |
|---|---|---|---|---|
| 1 | a=20, b=5 | cmp=1 | | |
| 2 | a=5, b=20 | cmp=0 | | |
| 3 | a=7, b=7 | cmp=1 | | |
| 4 | a=0, b=255 | cmp=0 | | |

## Bằng chứng cần lưu

1. Top-level code có tên và ID.
2. Flow Summary sau Full Compilation thành công, kèm tài nguyên và nhận xét warning.
3. RTL Viewer.
4. Ảnh chức năng và bảng test đã điền theo board thật.
5. Ảnh giữ KEY3 hiển thị 00022137.

Các cột Observed output và Result được để trống có chủ ý; điền sau khi đo trên kit.
