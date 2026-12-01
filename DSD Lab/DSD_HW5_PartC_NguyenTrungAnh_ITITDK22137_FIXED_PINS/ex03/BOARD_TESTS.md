# Ex03 — 4-bit Register with Positive-Edge Clock, Asynchronous Set and Clock Enable

Nguyen Trung Anh — ITITDK22137

## Mapping và thao tác

- Đầu vào: SW[3:0] d, SW4 ce, KEY1 pre (pressed = 1), KEY0 clk
- Đầu ra theo đề: LEDR[3:0] q, HEX0 q - Pressing KEY1 shows F immediately, without KEY0.
- KEY0: nhấn tạo cạnh lên của clk; thả tạo cạnh xuống. Ex19 dịch khi THẢ KEY0.
- LEDG8 hiển thị clk. Nhấn giữ KEY3 để HEX7..HEX0 hiện 00022137, thả để về dữ liệu.
- Sơ đồ kết nối chi tiết: xem các assign và DUT trong de2_top_ex03.v.

## Chuẩn bị và trình tự

Giữ KEY3 thả trong khi test. Thực hiện các hàng theo thứ tự; đặt switch ổn định trước cạnh clock. Các giá trị A..F và chuỗi như A5 là hệ hex; số có ghi decimal là thập phân.

## Board test table

| Test | Input / action | Expected output | Observed output | Result |
|---|---|---|---|---|
| 1 | Release KEY1; SW4=1, SW3:0=5; press KEY0 | q=5; HEX0=5 | | |
| 2 | SW4=0, SW3:0=A; press KEY0 twice | q holds 5 | | |
| 3 | Press KEY1 without KEY0 | q=F immediately; preset overrides ce | | |
| 4 | Release KEY1; SW4=1, SW3:0=3; press KEY0 | q=3 | | |

## Bằng chứng cần lưu

1. Top-level code có tên và ID.
2. Flow Summary sau Full Compilation thành công, kèm tài nguyên và nhận xét warning.
3. RTL Viewer.
4. Ảnh chức năng và bảng test đã điền theo board thật.
5. Ảnh giữ KEY3 hiển thị 00022137.

Các cột Observed output và Result được để trống có chủ ý; điền sau khi đo trên kit.
