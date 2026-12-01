# Bản sửa pin assignments cho toàn bộ 59 project

## Lỗi được sửa

Bộ ZIP trước dùng target dạng `-to {SW[0]}`. Trong Quartus II 9.0, dấu ngoặc nhọn bị giữ trong tên node, khiến assignments không khớp port thật. Fitter bỏ qua pin locations và tự đặt chân. Compile Successful của bản cũ không chứng minh mapping board đúng.

Bản này dùng target có dấu ngoặc kép, ví dụ `-to "SW[0]"`. Cả location assignments và I/O-standard assignments đã được sửa trong 59 project.

## Kết quả kiểm tra thực tế

- Full Compilation bằng Quartus II 9.0 Build 132: Ex01–Ex12 thành công. Ex13–Ex40 và Ex43–Ex61 bị chặn bởi lỗi "License file is not specified"; không coi là compile thành công.
- Đọc file `.pin` do Fitter tạo cho Ex01–Ex12: mỗi project khớp đủ 106/106 chân với QSF và CSV nguồn.
- Ex01–Ex12 không còn warning No exact pin location hoặc Ignored I/O standard assignment.
- Đối với cả 59 QSF: kiểm tra tĩnh đủ 106 chân duy nhất khớp CSV nguồn và 106 I/O-standard assignments; 47 project chưa có xác nhận fitted pins sau bản sửa vì license.
- Không dùng lại log/Flow Summary/SOF của bản cũ. Báo cáo mới nằm trong VALIDATION/Quartus9_FIXED_PINS.
- Quartus II 13.0 SP1: Not compiled in Quartus 13.0 SP1.
- Chưa đo trên board DE2; không có kết quả hardware PASS được tạo sẵn.

## Cách chuyển sang bản sửa

1. Đóng project cũ trong Quartus, giữ lại ảnh/report cũ ở nơi riêng để đối chiếu.
2. Giải nén ZIP này vào một thư mục mới, đường dẫn ngắn không dấu, ví dụ D:/DSD_PartC_FIXED.
3. Mở ex02/hw5_ex02.qpf (hoặc example cần làm) từ thư mục mới.
4. Chạy Processing > Start Compilation. Không dùng lại SOF cũ.
5. Kiểm tra Assignments > Pin Planner hoặc file output_files/hw5_ex02.pin: SW0=N25, SW1=N26, KEY0=G26, KEY3=W26, LEDR0=AE23, LEDR1=AF23, LEDR4=AD22, LEDR7=AC21.
6. Nạp SOF vừa compile trong thư mục mới. Giữ KEY3 để kiểm tra HEX7..HEX0 hiện 00022137 rồi mới chạy board tests.

Các file design.sv, de2_lib.v, de2_top_exNN.v và BOARD_TESTS.md giữ nguyên so với bộ source trước. Chỉ phần target trong QSF được sửa.

---

# DSD Homework 5 Part C — Hướng dẫn sử dụng

Sinh viên: Nguyen Trung Anh — ITITDK22137. ID hiển thị: **00022137**.

## Bộ file có gì

59 project độc lập: **Ex01–Ex40 và Ex43–Ex61**. Ex41 và Ex42 lặp lại Ex39/Ex40 nên không có project riêng.
Mỗi folder chứa design.sv gốc từ ZIP EDA Playground (kèm toàn bộ cell library), de2_lib.v, top-level riêng, .qpf, .qsf, CSV pin, BOARD_TESTS.md và SOURCE_CHECK.txt.
Các module debug của shift register/FSM nằm cùng file top-level, có output port rõ ràng. Không dùng hierarchical reference để synthesis.

## Trạng thái kiểm tra

Xem kết quả cập nhật và giới hạn compile trong phần đầu file này và CHECKLIST.csv. Các kết quả compile của ZIP cũ không xác nhận pin assignments.

## 1. Giải nén và mở project

Giải nén toàn bộ ZIP vào đường dẫn ngắn chỉ có ký tự ASCII, ví dụ `D:\DSD_PartC`. Tránh thư mục có dấu tiếng Việt hoặc OneDrive khi dùng Quartus cũ.
Mở Quartus II **13.0 SP1 Web Edition**, chọn File > Open Project và mở `ex01/hw5_ex01.qpf` để bắt đầu.
Mỗi project đã trỏ tới đúng top-level de2_top_exNN và chip EP2C35F672C6. Nếu không thấy Cyclone II, cài device support phù hợp.
Không thêm testbench.sv vào source synthesis. Các folder độc lập; không thêm design.sv từ nhiều example vào cùng một project vì module thư viện sẽ trùng.

## 2. Pin và compile

Các chân đã tích hợp trực tiếp trong .qsf; **không cần import CSV lần nữa**. CSV được chép kèm để đối chiếu.
Trong Assignments > Pin Planner kiểm tra CLOCK_50=PIN_N2, KEY0=PIN_G26, SW0=PIN_N25, LEDR0=PIN_AE23.
Chọn Processing > Start Compilation. Chờ Full Compilation thành công rồi xem Compilation Report > Flow Summary.
Ghi total logic elements, registers, pins và các warning quan trọng. Không dùng số liệu tài nguyên của example khác.

## 3. RTL Viewer

Sau Analysis & Synthesis, mở Tools > Netlist Viewers > RTL Viewer. Mở hierarchy DUT để quan sát mạch chính; chụp rõ tên project và sơ đồ.
Thư viện hiển thị HEX cũng xuất hiện trong RTL, vì vậy cần phân biệt DUT với logic hỗ trợ board.

## 4. Nạp kit DE2

Kết nối nguồn và cáp USB vào cổng USB-Blaster của board, bật nguồn, đặt RUN/PROG ở RUN. Cài driver USB-Blaster nếu cần.
Mở Tools > Programmer > Hardware Setup, chọn USB-Blaster; Mode=JTAG. Add File: `output_files/hw5_exNN.sof` do lần compile vừa thực hiện tạo ra.
Tick Program/Configure rồi Start. Chỉ kiểm tra board sau khi Programmer báo thành công. Nếu chain có nhiều device, dùng Auto Detect và gán SOF đúng FPGA EP2C35.
Gói này không phân phối SOF từ bản Quartus 9 để tránh nạp nhầm revision/bản cũ; hãy compile và nạp SOF của project bạn đang dùng.

## 5. Thao tác chung

- Đặt switch ổn định trước khi nhấn KEY0. Nhấn KEY0 tạo cạnh lên; thả KEY0 tạo cạnh xuống. **Ex19 dịch khi thả KEY0**.
- KEY1 thường là clear/reset/load active-high sau phép đảo trong top-level; xem BOARD_TESTS của từng bài.
- LEDG8 hiển thị clock. Giữ KEY3 để tám HEX hiển thị **00022137**, thả để trở lại dữ liệu.
- Giá trị HEX là hệ 16; một chữ số F là decimal 15. Bảng test dùng số decimal khi ghi rõ và dùng hex cho mẫu bus/HEX.
- RAM không có reset: ghi dữ liệu thử trước khi đọc, theo trình tự BOARD_TESTS. Không kết luận output chưa khởi tạo là lỗi.
- Mạch không có reset: thiết lập trạng thái bằng thao tác load/set hoặc dịch đủ số bit trước khi kiểm tra.
- Để đủ hai bằng chứng: chụp một ảnh chức năng có switch/LED rõ ràng và một ảnh giữ KEY3 hiện ID. Không thay ảnh thật bằng simulation.

## 6. Điểm đặc biệt và warning

- **Ex07**: high-Z là trạng thái output pin, không thể phân biệt chắc chắn high-Z với 0 chỉ bằng LED tắt. LEDG0 cho biết driver enable.
- **Ex08**: không nối hai output trái mức. Top-level dùng ba cặp model riêng, chọn dữ liệu qua mux và chỉ một driver lái LEDR0. Khi hai enable cùng bật và dữ liệu khác nhau, LEDR17 cảnh báo và output bị đưa về high-Z. LEDG0/1 thể hiện yêu cầu enable A/B.
- **Ex28**: theo ngoại lệ trong bảng mapping, triển khai ba model có latch; cần ghi lại inferred latch/feedback warnings. Không tự thêm default làm mất chức năng giữ.
- **Ex30**: sel=6/7 là don't-care; LEDG7 có thể không sáng. **Ex31**: input=0 thì valid=0, code không có ý nghĩa.
- **Ex11/23**: asynchronous load lấy dữ liệu tại sự kiện load/clock như behavioral source; đặt data trước khi nhấn KEY1. Nếu đổi data trong khi đang giữ load, phải nhả/nhấn lại để tạo sự kiện mới. Ghi lại cảnh báo async-control nếu Quartus đưa ra.
- **Ex15**: HEX0 hiển thị magnitude; LEDG0 là sign, nên -8 được hiển thị magnitude 8 và sign=1.
- **Ex16**: top-level override MAX_SQRT=4, MAX=10; đếm 0..9.
- **Ex18/19/20/21/23/24**: copy behavioral với output tmp_dbg. **Ex59/60/61**: copy với output state_dbg; giữ user encoding 00/01/10/11 để HEX và LED giải mã đúng.
- **Ex39/40/43**: giữ operand và nhấn 5 lần để sản phẩm mới đi qua pipeline. Operand trên board chỉ dùng 9 LSB của mỗi số 18-bit. **Ex44**: a,b qua hai tầng; c không register.
- **Ex46** read-first, **Ex47** write-first, **Ex48** no-change: làm đúng trình tự để phân biệt output trong chu kỳ write.
- **Ex49/53** read bất đồng bộ; **Ex50/54** output register đọc dữ liệu cũ; **Ex51/52/55/56** register địa chỉ đọc. Với dual-port, tránh kết luận trước khi khởi tạo cả địa chỉ cần đọc.
- **Ex56** enb chặn cập nhật địa chỉ port B; nếu nội dung ô đang được B trỏ tới bị A ghi lại, dob có thể đổi dù enb=0. Enable không khóa nội dung RAM.
- **Ex57/58** chỉ định nghĩa ROM 0..15; 16..31 là don't-care. Ex58 giữ source gốc với if(en) trong logic decode; quan sát warning latch/sensitivity, không dùng clean version của Part D.
- Warning cell delays/unused modules: source giữ gate/data-flow để đối chiếu, nhưng sequential top chỉ gọi behavioral. Delay #1 không đại diện timing thật của FPGA.
- Warning sign/width/case-default trong source gốc được lưu lại. Riêng Ex40 có width warning ở data-flow không được top-level gọi; board dùng behavioral. Nếu thay sang model khác, phải đánh giá lại.
- Có thể có unused pins, constant outputs và clock KEY0 không được timing constraint. Manual clock không có tần số đảm bảo; Timing Analyzer báo unconstrained path thì chưa thể tuyên bố timing closure. Đề này kiểm tra thao tác manual; nếu chuyển AUTO=1 cần thêm clock constraints phù hợp và chạy timing lại.

## 7. Nộp report

Mỗi example: N.3 DE2 gồm top-level code, Flow Summary (kèm resource/warning), RTL view, ảnh chức năng, ảnh ID, bảng tối thiểu 4 test có Expected và Observed thật.
Observed output và Result trong BOARD_TESTS.md hiện để trống; chỉ điền sau khi chạy board. Part C chưa hoàn tất chỉ nhờ có source hoặc compile thành công.
Ex40 cần so sánh tài nguyên với Ex39 theo đề. Dùng project/compile log đúng từng bài.

## Nguồn và tính toàn vẹn

Mapping lấy từ bảng 5.3 của DSD_Homework5.docx; source từ ZIP EDA Playground; helper và pattern từ starter ZIP; pin lấy từ CSV do sinh viên cung cấp.
SOURCE_PROVENANCE.json lưu hash của bốn file đầu vào và từng design nguồn; PROJECT_MANIFEST.json lưu danh sách project.
Các file nguồn đầu vào không được chỉnh sửa. Mọi sửa đổi cho board nằm trong các folder output (top-level và debug copy).
