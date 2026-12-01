# Ex07 — Tri-State Element Using a Combinational Process

Nguyen Trung Anh — ITITDK22137

## Mapping và thao tác

- Đầu vào: SW0 i, SW1 t
- Đầu ra theo đề: LEDR0 o (tri-state pin), LEDG0 driver enabled (~t) - With SW1 up the LEDR0 pin is high-Z: the LED is off.
- KEY0: nhấn tạo cạnh lên của clk; thả tạo cạnh xuống. Ex19 dịch khi THẢ KEY0.
- LEDG8 hiển thị clk. Nhấn giữ KEY3 để HEX7..HEX0 hiện 00022137, thả để về dữ liệu.
- Sơ đồ kết nối chi tiết: xem các assign và DUT trong de2_top_ex07.v.

## Chuẩn bị và trình tự

Giữ KEY3 thả trong khi test. Thực hiện các hàng theo thứ tự; đặt switch ổn định trước cạnh clock. Các giá trị A..F và chuỗi như A5 là hệ hex; số có ghi decimal là thập phân.

- LEDR0 ở high-Z khi t=1. LED tắt không phân biệt được high-Z với mức 0; cần dựa vào enable và logic thiết kế.

## Board test table

| Test | Input / action | Expected output | Observed output | Result |
|---|---|---|---|---|
| 1 | SW1=0, SW0=0 | Enabled; LEDR0=0; LEDG0=1 | | |
| 2 | SW1=0, SW0=1 | Enabled; LEDR0=1 | | |
| 3 | SW1=1, SW0=1 | Output pin high-Z; LEDG0=0 | | |
| 4 | SW1=1, SW0=0 | Output remains high-Z; no driver enabled | | |

## Bằng chứng cần lưu

1. Top-level code có tên và ID.
2. Flow Summary sau Full Compilation thành công, kèm tài nguyên và nhận xét warning.
3. RTL Viewer.
4. Ảnh chức năng và bảng test đã điền theo board thật.
5. Ảnh giữ KEY3 hiển thị 00022137.

Các cột Observed output và Result được để trống có chủ ý; điền sau khi đo trên kit.
