# HƯỚNG DẪN CÀI ĐẶT VÀ TRIỂN KHAI

## 1. Thông tin chung

- Đề tài: DT02 – Hệ thống đặt phòng khách sạn.
- Môn học: Hệ quản trị cơ sở dữ liệu.
- Nhóm thực hiện: Nhóm 10.
- Người phụ trách: Quách Hoàng Thu An.
- Hệ quản trị cơ sở dữ liệu: PostgreSQL 18.6.
- Công cụ quản trị: pgAdmin 4.
- Schema: v0.2.
- Dữ liệu mẫu: v0.1.
- Thủ tục đặt phòng: v0.1.
- Bộ kiểm thử thủ tục: v0.2.

## 2. Mục đích tài liệu

Tài liệu hướng dẫn các thành viên trong nhóm triển khai cơ sở dữ liệu, nạp dữ liệu mẫu, cài đặt thủ tục đặt phòng và thực hiện kiểm thử trên môi trường PostgreSQL.

## 3. Yêu cầu môi trường

- PostgreSQL 18.
- pgAdmin 4.
- Visual Studio Code hoặc công cụ soạn thảo SQL tương đương.
- Tài khoản PostgreSQL có quyền tạo cơ sở dữ liệu, bảng, extension và thủ tục.
- Bộ mã nguồn DT02 được cung cấp thông qua GitHub hoặc gói bàn giao.

## 4. Cấu trúc thư mục

| Thư mục | Nội dung |
|---|---|
| src | Mã nguồn SQL |
| tests | Các bộ kiểm thử |
| docs | Tài liệu phân tích, thiết kế và nghiệm thu |
| screenshots | Ảnh minh chứng |
| backup | Bản sao lưu cơ sở dữ liệu |

## 5. Danh sách mã nguồn hiện tại

| File | Chức năng |
|---|---|
| src/01_schema.sql | Khởi tạo cấu trúc cơ sở dữ liệu |
| src/02_seed_data.sql | Khởi tạo dữ liệu mẫu |
| src/04_procedures.sql | Cài đặt thủ tục sp_dat_phong |

Các file trên thuộc phạm vi sản phẩm cá nhân của An, chưa phải toàn bộ mã nguồn tích hợp của nhóm.

## 6. Quy trình triển khai

### 6.1. Tạo cơ sở dữ liệu

Mở pgAdmin 4 và kết nối đến PostgreSQL Server.

Tạo một cơ sở dữ liệu trống có tên dt02_hotel.

Nếu cơ sở dữ liệu này đã tồn tại và chứa dữ liệu cần giữ lại, sử dụng một cơ sở dữ liệu triển khai thử nghiệm khác.

### 6.2. Triển khai schema

Mở Query Tool của cơ sở dữ liệu vừa tạo.

Mở và thực thi file src/01_schema.sql.

Kết quả mong đợi:

- Tạo thành công 8 bảng.
- Thiết lập các khóa chính và khóa ngoại.
- Thiết lập các ràng buộc kiểm tra dữ liệu.
- Tạo các chỉ mục cần thiết.
- Thiết lập ràng buộc EXCLUDE hỗ trợ ngăn chặn đặt phòng trùng lịch.

### 6.3. Khởi tạo dữ liệu mẫu

Sau khi triển khai schema thành công, mở và thực thi file src/02_seed_data.sql.

Kết quả mong đợi:

| Bảng | Số bản ghi |
|---|---:|
| khach_hang | 20 |
| loai_phong | 4 |
| phong | 20 |
| dich_vu | 8 |
| phieu_dat | 30 |
| su_dung_dich_vu | 25 |
| thanh_toan | 20 |
| nhat_ky_trang_thai | 40 |
| **Tổng cộng** | **167** |

### 6.4. Cài đặt thủ tục đặt phòng

Mở và thực thi file src/04_procedures.sql.

Thủ tục được cài đặt là public.sp_dat_phong.

Thủ tục thực hiện kiểm tra thông tin khách hàng, phòng, ngày nhận, ngày trả, sức chứa, trạng thái bảo trì và tình trạng trùng lịch.

Cơ chế SELECT FOR UPDATE được sử dụng để khóa dòng phòng trong quá trình xử lý giao dịch đặt phòng đồng thời.

## 7. Thứ tự thực hiện kiểm thử

| File | Thời điểm thực hiện |
|---|---|
| test_01_schema.sql | Sau khi triển khai schema |
| test_02_constraints.sql | Sau khi triển khai schema, trước khi nạp dữ liệu mẫu |
| test_03_clean_state.sql | Sau kiểm thử ràng buộc, trước khi nạp dữ liệu mẫu |
| test_04_seed_data.sql | Sau khi nạp dữ liệu mẫu |
| test_05_financial_summary.sql | Sau khi nạp dữ liệu mẫu |
| test_06_business_scenarios.sql | Sau khi nạp dữ liệu mẫu |
| test_07_business_details.sql | Sau khi nạp dữ liệu mẫu |
| test_08_booking_procedure.sql | Sau khi cài đặt thủ tục đặt phòng |

Đối với các bộ kiểm thử sử dụng giao dịch BEGIN, cần thực hiện ROLLBACK theo hướng dẫn của từng file sau khi lưu kết quả.

Không thực hiện COMMIT đối với dữ liệu kiểm thử tạm thời.

## 8. Kết quả kiểm thử đã ghi nhận

| Nội dung | Kết quả |
|---|---:|
| Kiểm tra cấu trúc schema | 7/7 PASS |
| Kiểm thử ràng buộc | 10/10 PASS |
| Kiểm tra tính nhất quán dữ liệu mẫu | 20/20 PASS |
| Kiểm tra tổng hợp tài chính | 15/15 PASS |
| Kiểm tra tình huống nghiệp vụ | 12/12 PASS |
| Kiểm thử thủ tục đặt phòng | 24/24 PASS |
| Bao phủ tình huống trùng lịch do nhóm yêu cầu | 11/11 |
| Kiểm thử đồng thời | 3/3 PASS |

Các kết quả trên được ghi nhận trong quá trình kiểm thử sản phẩm cá nhân.

## 9. Kiểm thử đặt phòng đồng thời

Kiểm thử đồng thời được thực hiện trên cơ sở dữ liệu riêng dt02_hotel_concurrency_test.

Các kịch bản:

- CC01: Hai giao dịch đặt phòng trùng lịch khi có ràng buộc EXCLUDE.
- CC02: Hai giao dịch đặt phòng trùng lịch khi không có ràng buộc EXCLUDE.
- CC03: Giao dịch giữ khóa thực hiện ROLLBACK, giao dịch đang chờ tiếp tục đặt phòng thành công.

Mức cô lập được sử dụng: READ COMMITTED.

Chi tiết thực hiện được trình bày trong docs/08_kiem_thu_dong_thoi.md.

Không loại bỏ ràng buộc EXCLUDE trên cơ sở dữ liệu chính để thực hiện kiểm thử.

## 10. Sao lưu và phục hồi

Sử dụng chức năng Backup và Restore của pgAdmin 4.

Bản sao lưu schema v0.2 và dữ liệu mẫu v0.1 đã được kiểm chứng khả năng phục hồi trên cơ sở dữ liệu dt02_hotel_restore_test.

Kết quả phục hồi ghi nhận đầy đủ 8 bảng và 167 bản ghi dữ liệu mẫu.

Đối với bản sao lưu được tạo trước khi cài đặt thủ tục, cần thực thi bổ sung src/04_procedures.sql sau khi phục hồi.

## 11. Lưu ý khi tích hợp sản phẩm nhóm

Thứ tự mã nguồn tích hợp theo phân công của nhóm:

1. 01_schema.sql
2. 02_data.sql
3. 03_queries_views.sql
4. 04_procedures.sql
5. 05_functions.sql
6. 06_triggers.sql
7. 07_tests.sql

File 02_seed_data.sql hiện tại cần được thống nhất tên với file 02_data.sql khi tích hợp.

File 04_procedures.sql hiện tại mới chứa thủ tục đặt phòng của An, chưa tích hợp các thủ tục của Châu và Hằng.

Ràng buộc EXCLUDE hiện được giữ trong schema v0.2, chờ giảng viên chấp thuận.

Việc kiểm thử đồng thời khi không có EXCLUDE đã được thực hiện trên cơ sở dữ liệu kiểm thử riêng.

Các thành viên cần thống nhất cấu trúc và phiên bản mã nguồn trước khi tích hợp.

## 12. Tiêu chí triển khai thành công

- Triển khai schema không phát sinh lỗi.
- Tạo đầy đủ 8 bảng.
- Nạp đầy đủ 167 bản ghi dữ liệu mẫu.
- Cài đặt thành công thủ tục sp_dat_phong.
- Các bộ kiểm thử đạt kết quả mong đợi.
- Không làm thay đổi dữ liệu mẫu sau khi hoàn tất kiểm thử và hoàn tác giao dịch.

## 13. Kết luận

Sản phẩm cá nhân cung cấp cấu trúc cơ sở dữ liệu, dữ liệu mẫu, thủ tục đặt phòng và các bộ kiểm thử phục vụ quá trình tích hợp hệ thống đặt phòng khách sạn của nhóm.

Việc nghiệm thu toàn bộ hệ thống sẽ được thực hiện sau khi tích hợp các chức năng của những thành viên còn lại.