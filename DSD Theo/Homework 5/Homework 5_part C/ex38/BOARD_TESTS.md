# Ex38 — Unsigned 8x4-bit Multiplier

Nguyen Trung Anh — ITITDK22137

## Mapping và thao tác

- Đầu vào: SW[7:0] a, SW[11:8] b
- Đầu ra theo đề: HEX2-HEX0 res, HEX7-HEX6 a, HEX4 b, LEDG7 agree
- KEY0: nhấn tạo cạnh lên của clk; thả tạo cạnh xuống. Ex19 dịch khi THẢ KEY0.
- LEDG8 hiển thị clk. Nhấn giữ KEY3 để HEX7..HEX0 hiện 00022137, thả để về dữ liệu.
- Sơ đồ kết nối chi tiết: xem các assign và DUT trong de2_top_ex38.v.

## Chuẩn bị và trình tự

Giữ KEY3 thả trong khi test. Thực hiện các hàng theo thứ tự; đặt switch ổn định trước cạnh clock. Các giá trị A..F và chuỗi như A5 là hệ hex; số có ghi decimal là thập phân.

## Board test table

| Test | Input / action | Expected output | Observed output | Result |
|---|---|---|---|---|
| 1 | a=3 (SW7:0), b=5 (SW11:8) | res=15 (00F hex) | | |
| 2 | a=255, b=15 | res=3825 (EF1 hex) | | |
| 3 | a=0, b=15 | res=0 | | |
| 4 | a=128, b=2 | res=256 (100 hex) | | |

## Bằng chứng cần lưu

1. Top-level code có tên và ID.
2. Flow Summary sau Full Compilation thành công, kèm tài nguyên và nhận xét warning.
3. RTL Viewer.
4. Ảnh chức năng và bảng test đã điền theo board thật.
5. Ảnh giữ KEY3 hiển thị 00022137.

Các cột Observed output và Result được để trống có chủ ý; điền sau khi đo trên kit.
