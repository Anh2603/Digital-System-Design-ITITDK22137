# Ex59 — FSM with a Single Process

Nguyen Trung Anh — ITITDK22137

## Mapping và thao tác

- Đầu vào: SW0 x1, KEY0 clk, KEY1 reset
- Đầu ra theo đề: HEX0 state 1-4 (debug port), LEDR[1:0] state, LEDG0 outp - Add a state debug port as in the reference top level.
- KEY0: nhấn tạo cạnh lên của clk; thả tạo cạnh xuống. Ex19 dịch khi THẢ KEY0.
- LEDG8 hiển thị clk. Nhấn giữ KEY3 để HEX7..HEX0 hiện 00022137, thả để về dữ liệu.
- Sơ đồ kết nối chi tiết: xem các assign và DUT trong de2_top_ex59.v.

## Chuẩn bị và trình tự

Giữ KEY3 thả trong khi test. Thực hiện các hàng theo thứ tự; đặt switch ổn định trước cạnh clock. Các giá trị A..F và chuỗi như A5 là hệ hex; số có ghi decimal là thập phân.

- Reset bằng KEY1 trước khi test. Encoding debug: s1=00, s2=01, s3=10, s4=11; HEX0 hiển thị 1..4.

## Board test table

| Test | Input / action | Expected output | Observed output | Result |
|---|---|---|---|---|
| 1 | Press KEY1 without KEY0; release KEY1 | state=s1; LEDR=00; HEX0=1; outp=1 | | |
| 2 | SW0=1; press KEY0 | state=s2; LEDR=01; HEX0=2; outp=1 | | |
| 3 | Press KEY0 again | state=s4; LEDR=11; HEX0=4; outp=0 | | |
| 4 | Press KEY0; then SW0=0; press KEY0 | state=s3; LEDR=10; HEX0=3; outp=1 (registered output) | | |
| 5 | Press KEY1 without clock | state=s1; HEX0=1; outp=1 | | |

## Bằng chứng cần lưu

1. Top-level code có tên và ID.
2. Flow Summary sau Full Compilation thành công, kèm tài nguyên và nhận xét warning.
3. RTL Viewer.
4. Ảnh chức năng và bảng test đã điền theo board thật.
5. Ảnh giữ KEY3 hiển thị 00022137.

Các cột Observed output và Result được để trống có chủ ý; điền sau khi đo trên kit.
