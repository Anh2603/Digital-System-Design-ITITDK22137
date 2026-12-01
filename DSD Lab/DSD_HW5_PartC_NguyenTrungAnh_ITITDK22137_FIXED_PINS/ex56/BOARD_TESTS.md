# Ex56 — Dual-Port RAM with Enable on Each Port

Nguyen Trung Anh — ITITDK22137

## Mapping và thao tác

- Đầu vào: SW[4:0] addra, SW[9:5] addrb, SW[13:10] dia, SW15 ena, SW16 enb, SW17 wea, KEY0 clk
- Đầu ra theo đề: HEX0 doa, HEX1 dob
- KEY0: nhấn tạo cạnh lên của clk; thả tạo cạnh xuống. Ex19 dịch khi THẢ KEY0.
- LEDG8 hiển thị clk. Nhấn giữ KEY3 để HEX7..HEX0 hiện 00022137, thả để về dữ liệu.
- Sơ đồ kết nối chi tiết: xem các assign và DUT trong de2_top_ex56.v.

## Chuẩn bị và trình tự

Giữ KEY3 thả trong khi test. Thực hiện các hàng theo thứ tự; đặt switch ổn định trước cạnh clock. Các giá trị A..F và chuỗi như A5 là hệ hex; số có ghi decimal là thập phân.
Khởi tạo: ena=1 (SW15), enb=1 (SW16), wea=1 (SW17). Ghi addra=1/dia=A và addra=2/dia=5, nhấn KEY0 mỗi lần. Sau đó wea=0, addra=1, addrb=2, nhấn KEY0.

## Board test table

| Test | Input / action | Expected output | Observed output | Result |
|---|---|---|---|---|
| 1 | ena=1,enb=1,wea=0,addra=1,addrb=2; press KEY0 | doa=A, dob=5 | | |
| 2 | ena=0,enb=1,wea=1,addra=2,addrb=1,dia=F; press KEY0 | doa=A, dob=A; write to address 2 ignored | | |
| 3 | ena=1,enb=0,wea=0,addra=2,addrb=2; press KEY0 | doa=5, dob=A; port B address holds 1 | | |
| 4 | ena=1,enb=1,wea=0,addra=2,addrb=2; press KEY0 | doa=5, dob=5 | | |

## Bằng chứng cần lưu

1. Top-level code có tên và ID.
2. Flow Summary sau Full Compilation thành công, kèm tài nguyên và nhận xét warning.
3. RTL Viewer.
4. Ảnh chức năng và bảng test đã điền theo board thật.
5. Ảnh giữ KEY3 hiển thị 00022137.

Các cột Observed output và Result được để trống có chủ ý; điền sau khi đo trên kit.
