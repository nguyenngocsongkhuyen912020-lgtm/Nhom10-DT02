# BIÊN BẢN NGHIỆM THU CƠ SỞ DỮ LIỆU DT02

## 1. Thông tin chung

- Đề tài: DT02 – Hệ thống đặt phòng khách sạn.
- Môn học: Hệ quản trị cơ sở dữ liệu.
- Người phụ trách: Quách Hoàng Thu An.
- Hệ quản trị: PostgreSQL 18.
- Công cụ quản trị: pgAdmin 4.
- Cơ sở dữ liệu: dt02_hotel.
- Schema: public.
- Phiên bản triển khai: v0.2.

## 2. Kết quả triển khai

| STT | Nội dung | Kết quả |
|---|---|---:|
| 1 | Số bảng | 8 |
| 2 | Tổng số thuộc tính | 55 |
| 3 | Khóa chính | 8 |
| 4 | Khóa ngoại | 7 |
| 5 | Ràng buộc UNIQUE | 4 |
| 6 | Chỉ mục bổ sung | 7 |
| 7 | Ràng buộc EXCLUDE | 1 |
| 8 | Extension hỗ trợ | btree_gist |

## 3. Kết quả kiểm thử cấu trúc

| Mã kiểm thử | Nội dung | Kết quả |
|---|---|---|
| TEST01 | Danh sách các bảng | PASS |
| TEST02 | Số cột của từng bảng | PASS |
| TEST03 | Thống kê ràng buộc | PASS |
| TEST04 | Chi tiết khóa ngoại | PASS |
| TEST05 | Danh sách chỉ mục bổ sung | PASS |
| TEST06 | Ràng buộc chống trùng lịch | PASS |
| TEST07 | Tổng hợp cấu trúc | PASS |

Tổng kết: 7/7 nội dung kiểm tra cấu trúc đạt yêu cầu.

## 4. Kết quả kiểm thử ràng buộc

| Mã kiểm thử | Nội dung | Kết quả |
|---|---|---|
| TC01 | Thêm dữ liệu hợp lệ | PASS |
| TC02 | Trùng CCCD | PASS |
| TC03 | Sức chứa bằng 0 | PASS |
| TC04 | Khoảng ngày không hợp lệ | PASS |
| TC05 | Trạng thái không hợp lệ | PASS |
| TC06 | Đặt phòng trùng lịch | PASS |
| TC07 | Đặt phòng có lịch liền kề | PASS |
| TC08 | Đặt lại lịch đã hủy | PASS |
| TC09 | Bảo vệ khóa ngoại | PASS |
| TC10 | Thanh toán số tiền âm | PASS |

Tổng kết: 10/10 PASS, 0 FAIL.

Các thao tác kiểm thử được thực hiện trong giao dịch và kết thúc bằng ROLLBACK.

## 5. Danh sách minh chứng

| Tên file | Nội dung |
|---|---|
| 03_01_schema_success.png | Triển khai schema |
| 03_02_tables.png | Danh sách bảng |
| 03_03_columns.png | Thống kê thuộc tính |
| 03_03b_constraints.png | Thống kê ràng buộc |
| 03_04_foreign_keys.png | Danh sách khóa ngoại |
| 03_05_indexes.png | Danh sách chỉ mục |
| 03_06_exclusion.png | Ràng buộc chống trùng lịch |
| 03_07_summary.png | Tổng hợp cấu trúc |
| 03_08_constraints_test.png | Kết quả kiểm thử ràng buộc |
| 03_09_erd_physical.png | ERD vật lý |
| 03_10_design_v02.png | Tài liệu thiết kế v0.2 |
| 03_11_clean_state.png | Kiểm tra dữ liệu sau kiểm thử |

## 6. Sản phẩm bàn giao

- src/01_schema.sql
- docs/01_phan_tich_nghiep_vu.md
- docs/02_thiet_ke_csdl.md
- docs/03_erd_physical.pgerd
- docs/03_erd_physical.png
- tests/test_01_schema.sql
- tests/test_02_constraints.sql
- tests/test_03_clean_state.sql
- Thư mục screenshots.

## 7. Phạm vi đã hoàn thành

- Thiết kế và triển khai cấu trúc cơ sở dữ liệu.
- Thiết lập khóa chính, khóa ngoại và các ràng buộc toàn vẹn.
- Thiết lập cơ chế chống đặt phòng trùng lịch bằng EXCLUDE USING gist.
- Tạo các chỉ mục hỗ trợ truy vấn.
- Kiểm thử cấu trúc và các trường hợp vi phạm ràng buộc đã xác định.
- Tạo ERD vật lý và đồng bộ tài liệu thiết kế.

## 8. Phạm vi chưa nghiệm thu

- Dữ liệu mẫu chính thức.
- Truy vấn và khung nhìn.
- Thủ tục lưu trữ và hàm nghiệp vụ.
- Trigger và tự động ghi nhật ký.
- Kiểm tra sức chứa phòng và trạng thái bảo trì.
- Kiểm thử giao dịch đồng thời.
- Kiểm thử tích hợp toàn hệ thống.


## 9. Xác nhận nghiệm thu

- Kiểm thử cấu trúc: Đạt (7/7).
- Kiểm thử ràng buộc: Đạt (10/10 PASS, 0 FAIL).
- ERD vật lý: Đã hoàn thành.
- Tài liệu thiết kế v0.2: Đã đồng bộ.
- Kiểm tra dữ liệu sau kiểm thử: Đạt (8/8 bảng có 0 bản ghi).
- Sao lưu phiên bản v0.2: Đã hoàn thành.
- Kết luận giai đoạn 3: Đạt yêu cầu nghiệm thu.

Schema v0.2 là cơ sở để triển khai các module nghiệp vụ tiếp theo. Mọi thay đổi về cấu trúc bảng, thuộc tính và ràng buộc cần được thống nhất giữa các thành viên và cập nhật lịch sử phiên bản.
