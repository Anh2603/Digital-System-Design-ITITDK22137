# Ex06 — 4-bit Latch with Inverted Gate and Asynchronous Preset

Nguyen Trung Anh — ITITDK22137

## Mapping và thao tác

- Đầu vào: SW[3:0] d, SW4 g (active low), SW5 pre
- Đầu ra theo đề: LEDR[3:0] q, HEX0 q - Transparent while SW4 is DOWN.
- KEY0: nhấn tạo cạnh lên của clk; thả tạo cạnh xuống. Ex19 dịch khi THẢ KEY0.
- LEDG8 hiển thị clk. Nhấn giữ KEY3 để HEX7..HEX0 hiện 00022137, thả để về dữ liệu.
- Sơ đồ kết nối chi tiết: xem các assign và DUT trong de2_top_ex06.v.

## Chuẩn bị và trình tự

Giữ KEY3 thả trong khi test. Thực hiện các hàng theo thứ tự; đặt switch ổn định trước cạnh clock. Các giá trị A..F và chuỗi như A5 là hệ hex; số có ghi decimal là thập phân.

## Board test table

| Test | Input / action | Expected output | Observed output | Result |
|---|---|---|---|---|
| 1 | SW5=0, SW4=0, SW3:0=5 | q=5; latch transparent | | |
| 2 | SW4=1; change SW3:0=A | q holds 5 | | |
| 3 | SW5=1 | q=F immediately | | |
| 4 | SW5=0, SW4=0, SW3:0=3 | q=3 | | |

## Bằng chứng cần lưu

1. Top-level code có tên và ID.
2. Flow Summary sau Full Compilation thành công, kèm tài nguyên và nhận xét warning.
3. RTL Viewer.
4. Ảnh chức năng và bảng test đã điền theo board thật.
5. Ảnh giữ KEY3 hiển thị 00022137.

Các cột Observed output và Result được để trống có chủ ý; điền sau khi đo trên kit.
