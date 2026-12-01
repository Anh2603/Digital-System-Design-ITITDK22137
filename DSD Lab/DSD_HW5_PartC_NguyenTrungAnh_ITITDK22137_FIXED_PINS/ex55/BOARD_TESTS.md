# Ex55 — Dual-Port RAM with Synchronous Read

Nguyen Trung Anh — ITITDK22137

## Mapping và thao tác

- Đầu vào: SW[4:0] a, SW[9:5] dpra, SW[13:10] di, SW17 we, KEY0 clk
- Đầu ra theo đề: HEX0 spo, HEX1 dpo, HEX7-HEX6 a, HEX5-HEX4 dpra; as Example 53
- KEY0: nhấn tạo cạnh lên của clk; thả tạo cạnh xuống. Ex19 dịch khi THẢ KEY0.
- LEDG8 hiển thị clk. Nhấn giữ KEY3 để HEX7..HEX0 hiện 00022137, thả để về dữ liệu.
- Sơ đồ kết nối chi tiết: xem các assign và DUT trong de2_top_ex55.v.

## Chuẩn bị và trình tự

Giữ KEY3 thả trong khi test. Thực hiện các hàng theo thứ tự; đặt switch ổn định trước cạnh clock. Các giá trị A..F và chuỗi như A5 là hệ hex; số có ghi decimal là thập phân.
Khởi tạo RAM: we=1, ghi a=1/di=A và a=2/di=5, nhấn KEY0 mỗi lần. Sau đó we=0, a=1, dpra=2 và nhấn KEY0. Địa chỉ a dùng SW4:0, dpra dùng SW9:5, di dùng SW13:10.

## Board test table

| Test | Input / action | Expected output | Observed output | Result |
|---|---|---|---|---|
| 1 | we=0, a=1, dpra=2; press KEY0 | spo=A, dpo=5 | | |
| 2 | Swap a=2, dpra=1 without clock | spo=A, dpo=5 until clock | | |
| 3 | Press KEY0 with we=0 | spo=5, dpo=A | | |
| 4 | we=1, a=2, dpra=2, di=C; press KEY0 | spo=C, dpo=C (new data after settling) | | |

## Bằng chứng cần lưu

1. Top-level code có tên và ID.
2. Flow Summary sau Full Compilation thành công, kèm tài nguyên và nhận xét warning.
3. RTL Viewer.
4. Ảnh chức năng và bảng test đã điền theo board thật.
5. Ảnh giữ KEY3 hiển thị 00022137.

Các cột Observed output và Result được để trống có chủ ý; điền sau khi đo trên kit.
