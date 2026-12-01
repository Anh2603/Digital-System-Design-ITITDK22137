# Ex51 — Single-Port RAM with Synchronous Read

Nguyen Trung Anh — ITITDK22137

## Mapping và thao tác

- Đầu vào: SW[4:0] a, SW[11:8] di, SW17 we, KEY0 clk
- Đầu ra theo đề: HEX0 dout, HEX7-HEX6 a - dout changes as soon as you move SW[4:0].; as Example 49
- KEY0: nhấn tạo cạnh lên của clk; thả tạo cạnh xuống. Ex19 dịch khi THẢ KEY0.
- LEDG8 hiển thị clk. Nhấn giữ KEY3 để HEX7..HEX0 hiện 00022137, thả để về dữ liệu.
- Sơ đồ kết nối chi tiết: xem các assign và DUT trong de2_top_ex51.v.

## Chuẩn bị và trình tự

Giữ KEY3 thả trong khi test. Thực hiện các hàng theo thứ tự; đặt switch ổn định trước cạnh clock. Các giá trị A..F và chuỗi như A5 là hệ hex; số có ghi decimal là thập phân.
Khởi tạo địa chỉ 1=A và 2=5: đặt we=1, lần lượt chọn a=1/di=A và a=2/di=5, nhấn KEY0 mỗi lần. Với Ex52 đặt en=1. Sau đó we=0, a=1, nhấn KEY0 để dout=A.

## Board test table

| Test | Input / action | Expected output | Observed output | Result |
|---|---|---|---|---|
| 1 | we=0, a=1; press KEY0 | dout=A | | |
| 2 | Change a=2 without KEY0 | dout holds A until KEY0 | | |
| 3 | we=0, a=2; press KEY0 | dout=5 | | |
| 4 | we=1, a=2, di=C; press KEY0 | dout=C (new data after settling) | | |

## Bằng chứng cần lưu

1. Top-level code có tên và ID.
2. Flow Summary sau Full Compilation thành công, kèm tài nguyên và nhận xét warning.
3. RTL Viewer.
4. Ảnh chức năng và bảng test đã điền theo board thật.
5. Ảnh giữ KEY3 hiển thị 00022137.

Các cột Observed output và Result được để trống có chủ ý; điền sau khi đo trên kit.
