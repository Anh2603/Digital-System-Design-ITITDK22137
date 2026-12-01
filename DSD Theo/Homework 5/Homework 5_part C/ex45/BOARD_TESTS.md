# Ex45 — Resource Sharing

Nguyen Trung Anh — ITITDK22137

## Mapping và thao tác

- Đầu vào: SW[5:0] a, SW[11:6] b, SW[17:12] c (zero-extended), KEY2 oper (pressed = 1)
- Đầu ra theo đề: HEX1-HEX0 res, LEDG7 agree
- KEY0: nhấn tạo cạnh lên của clk; thả tạo cạnh xuống. Ex19 dịch khi THẢ KEY0.
- LEDG8 hiển thị clk. Nhấn giữ KEY3 để HEX7..HEX0 hiện 00022137, thả để về dữ liệu.
- Sơ đồ kết nối chi tiết: xem các assign và DUT trong de2_top_ex45.v.

## Chuẩn bị và trình tự

Giữ KEY3 thả trong khi test. Thực hiện các hàng theo thứ tự; đặt switch ổn định trước cạnh clock. Các giá trị A..F và chuỗi như A5 là hệ hex; số có ghi decimal là thập phân.

## Board test table

| Test | Input / action | Expected output | Observed output | Result |
|---|---|---|---|---|
| 1 | a=10 (SW5:0), b=5 (SW11:6), c=3 (SW17:12); release KEY2 | res=15 | | |
| 2 | Press KEY2 | res=7 | | |
| 3 | a=2, b=5, c=3; keep KEY2 pressed | res=255 (FF hex) | | |
| 4 | a=63, b=63, c=0; release KEY2 | res=126 (7E hex) | | |

## Bằng chứng cần lưu

1. Top-level code có tên và ID.
2. Flow Summary sau Full Compilation thành công, kèm tài nguyên và nhận xét warning.
3. RTL Viewer.
4. Ảnh chức năng và bảng test đã điền theo board thật.
5. Ảnh giữ KEY3 hiển thị 00022137.

Các cột Observed output và Result được để trống có chủ ý; điền sau khi đo trên kit.
