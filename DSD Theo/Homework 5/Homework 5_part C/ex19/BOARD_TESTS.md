# Ex19 — 8-bit Shift-Left Register, Negative-Edge Clock, Clock Enable, Serial In and Serial Out

Nguyen Trung Anh — ITITDK22137

## Mapping và thao tác

- Đầu vào: KEY0 clk, SW0 si, SW1 ce
- Đầu ra theo đề: LEDG0 so, LEDR[7:0] tmp (debug port) - Observe that the shift happens when you RELEASE KEY0.
- KEY0: nhấn tạo cạnh lên của clk; thả tạo cạnh xuống. Ex19 dịch khi THẢ KEY0.
- LEDG8 hiển thị clk. Nhấn giữ KEY3 để HEX7..HEX0 hiện 00022137, thả để về dữ liệu.
- Sơ đồ kết nối chi tiết: xem các assign và DUT trong de2_top_ex19.v.

## Chuẩn bị và trình tự

Giữ KEY3 thả trong khi test. Thực hiện các hàng theo thứ tự; đặt switch ổn định trước cạnh clock. Các giá trị A..F và chuỗi như A5 là hệ hex; số có ghi decimal là thập phân.

## Board test table

| Test | Input / action | Expected output | Observed output | Result |
|---|---|---|---|---|
| 1 | SW1=1, SW0=0; perform eight complete KEY0 press-release cycles | tmp=00 after eight releases | | |
| 2 | SW0=1; press and hold KEY0 | tmp remains 00 before release | | |
| 3 | Release KEY0 | tmp=01; negative-edge capture | | |
| 4 | SW1=0, SW0=0; perform two KEY0 press-release cycles | tmp holds 01 | | |

## Bằng chứng cần lưu

1. Top-level code có tên và ID.
2. Flow Summary sau Full Compilation thành công, kèm tài nguyên và nhận xét warning.
3. RTL Viewer.
4. Ảnh chức năng và bảng test đã điền theo board thật.
5. Ảnh giữ KEY3 hiển thị 00022137.

Các cột Observed output và Result được để trống có chủ ý; điền sau khi đo trên kit.
