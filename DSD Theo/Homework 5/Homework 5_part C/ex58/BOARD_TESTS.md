# Ex58 — ROM with Registered Address

Nguyen Trung Anh — ITITDK22137

## Mapping và thao tác

- Đầu vào: SW[4:0] addr, SW16 en, KEY0 clk
- Đầu ra theo đề: HEX0 data, LEDR[3:0] data; as Example 57
- KEY0: nhấn tạo cạnh lên của clk; thả tạo cạnh xuống. Ex19 dịch khi THẢ KEY0.
- LEDG8 hiển thị clk. Nhấn giữ KEY3 để HEX7..HEX0 hiện 00022137, thả để về dữ liệu.
- Sơ đồ kết nối chi tiết: xem các assign và DUT trong de2_top_ex58.v.

## Chuẩn bị và trình tự

Giữ KEY3 thả trong khi test. Thực hiện các hàng theo thứ tự; đặt switch ổn định trước cạnh clock. Các giá trị A..F và chuỗi như A5 là hệ hex; số có ghi decimal là thập phân.

- ROM chỉ định nghĩa địa chỉ 0..15. Địa chỉ 16..31 là don't-care; không dùng làm test output xác định.
- Giữ source gốc: always @(raddr) có if(en). Quan sát cảnh báo synthesis/latch; không thay bằng experiment clean version của Part D.

## Board test table

| Test | Input / action | Expected output | Observed output | Result |
|---|---|---|---|---|
| 1 | SW16=1, addr=0; press KEY0 | data=2 | | |
| 2 | addr=2; press KEY0 | data=E | | |
| 3 | SW16=0, addr=4; press KEY0 | registered address holds 2; data=E | | |
| 4 | SW16=1; press KEY0 | registered address=4; data=4 | | |

## Bằng chứng cần lưu

1. Top-level code có tên và ID.
2. Flow Summary sau Full Compilation thành công, kèm tài nguyên và nhận xét warning.
3. RTL Viewer.
4. Ảnh chức năng và bảng test đã điền theo board thật.
5. Ảnh giữ KEY3 hiển thị 00022137.

Các cột Observed output và Result được để trống có chủ ý; điền sau khi đo trên kit.
