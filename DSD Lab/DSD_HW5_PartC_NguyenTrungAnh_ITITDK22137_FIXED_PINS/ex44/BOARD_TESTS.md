# Ex44 — Multiplier-Adder with Two Register Levels on the Multiplier Inputs

Nguyen Trung Anh — ITITDK22137

## Mapping và thao tác

- Đầu vào: KEY0 clk, SW[7:0] a, SW[15:8] b, SW[17:16] c (zero-extended)
- Đầu ra theo đề: HEX3-HEX0 res - Changing SW[17:16] changes HEX immediately (c is not registered).
- KEY0: nhấn tạo cạnh lên của clk; thả tạo cạnh xuống. Ex19 dịch khi THẢ KEY0.
- LEDG8 hiển thị clk. Nhấn giữ KEY3 để HEX7..HEX0 hiện 00022137, thả để về dữ liệu.
- Sơ đồ kết nối chi tiết: xem các assign và DUT trong de2_top_ex44.v.

## Chuẩn bị và trình tự

Giữ KEY3 thả trong khi test. Thực hiện các hàng theo thứ tự; đặt switch ổn định trước cạnh clock. Các giá trị A..F và chuỗi như A5 là hệ hex; số có ghi decimal là thập phân.

- a,b qua hai tầng register; c không register nên đổi SW17:16 làm result thay đổi ngay sau trễ tổ hợp.

## Board test table

| Test | Input / action | Expected output | Observed output | Result |
|---|---|---|---|---|
| 1 | a=3, b=5, c=0; press KEY0 twice | res=15 (000F hex) | | |
| 2 | Keep a,b; change c=2 without clock | res=17 (0011 hex) immediately | | |
| 3 | a=10, b=20, c=1; press KEY0 twice | res=201 (00C9 hex) | | |
| 4 | Keep a,b; change c=3 without clock | res=203 (00CB hex) immediately | | |

## Bằng chứng cần lưu

1. Top-level code có tên và ID.
2. Flow Summary sau Full Compilation thành công, kèm tài nguyên và nhận xét warning.
3. RTL Viewer.
4. Ảnh chức năng và bảng test đã điền theo board thật.
5. Ảnh giữ KEY3 hiển thị 00022137.

Các cột Observed output và Result được để trống có chủ ý; điền sau khi đo trên kit.
