# Ex47 — Single-Port RAM in Write-First Mode

Nguyen Trung Anh — ITITDK22137

## Mapping và thao tác

- Đầu vào: SW[4:0] addr, SW[11:8] di, SW16 en, SW17 we, KEY0 clk
- Đầu ra theo đề: HEX0 dout, HEX7-HEX6 addr, HEX4 di - Reference top level given in Section 5.4.; as Example 46
- KEY0: nhấn tạo cạnh lên của clk; thả tạo cạnh xuống. Ex19 dịch khi THẢ KEY0.
- LEDG8 hiển thị clk. Nhấn giữ KEY3 để HEX7..HEX0 hiện 00022137, thả để về dữ liệu.
- Sơ đồ kết nối chi tiết: xem các assign và DUT trong de2_top_ex47.v.

## Chuẩn bị và trình tự

Giữ KEY3 thả trong khi test. Thực hiện các hàng theo thứ tự; đặt switch ổn định trước cạnh clock. Các giá trị A..F và chuỗi như A5 là hệ hex; số có ghi decimal là thập phân.
Khởi tạo: en=1, we=1, addr=1, di=A; nhấn KEY0, sau đó we=0 và nhấn KEY0 để dout=A. Giữ en=1 trừ hàng chỉ định. Không đọc dữ liệu chưa ghi.

## Board test table

| Test | Input / action | Expected output | Observed output | Result |
|---|---|---|---|---|
| 1 | we=0, addr=1; press KEY0 | dout=A | | |
| 2 | we=1, addr=1, di=5; press KEY0 | dout=5 (new data; write-first) | | |
| 3 | we=0; press KEY0 | dout=5 | | |
| 4 | en=0, we=1, addr=1, di=F; press KEY0; then en=1, we=0; press KEY0 | dout=5; disabled write ignored | | |

## Bằng chứng cần lưu

1. Top-level code có tên và ID.
2. Flow Summary sau Full Compilation thành công, kèm tài nguyên và nhận xét warning.
3. RTL Viewer.
4. Ảnh chức năng và bảng test đã điền theo board thật.
5. Ảnh giữ KEY3 hiển thị 00022137.

Các cột Observed output và Result được để trống có chủ ý; điền sau khi đo trên kit.
