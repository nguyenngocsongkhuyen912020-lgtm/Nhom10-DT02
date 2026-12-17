# KIỂM THỬ ĐẶT PHÒNG ĐỒNG THỜI

## 1. Thông tin chung

- Đề tài: DT02 – Hệ thống đặt phòng khách sạn.
- Môn học: Hệ quản trị cơ sở dữ liệu.
- Người thực hiện: Quách Hoàng Thu An.
- Hệ quản trị: PostgreSQL 18.6.
- Công cụ kiểm thử: pgAdmin 4.
- Schema: v0.2.
- Procedure: sp_dat_phong v0.1.
- Database chính: dt02_hotel.
- Database kiểm thử: dt02_hotel_concurrency_test.

## 2. Mục tiêu kiểm thử

- Kiểm chứng khả năng ngăn chặn đặt phòng trùng lịch khi hai phiên thực hiện đồng thời.
- Kiểm chứng cơ chế khóa dòng bằng SELECT FOR UPDATE.
- Kiểm tra khả năng xử lý sau khi giao dịch giữ khóa thực hiện COMMIT hoặc ROLLBACK.
- Đánh giá khả năng hoạt động của thủ tục khi không có ràng buộc EXCLUDE.
- Bảo toàn dữ liệu mẫu trong database chính.

## 3. Môi trường kiểm thử

| Thành phần | Giá trị |
|---|---|
| Phiên A | PID 10564 |
| Phiên B | PID 1752 |
| Isolation level | READ COMMITTED |
| Mã phòng | 5 |
| Số phòng | 201 |
| Sức chứa | 2 |
| Khách hàng A | 7 |
| Khách hàng B | 8 |

Hai phiên sử dụng hai kết nối độc lập đến cùng database kiểm thử.

Các PID được ghi nhận tại thời điểm thực nghiệm và có thể thay đổi khi kết nối lại.

## 4. Cơ chế xử lý đồng thời

Thủ tục sử dụng SELECT FOR UPDATE để khóa dòng phòng trước khi kiểm tra khoảng ngày đặt phòng.

Khi phiên A đang giữ khóa, phiên B phải chờ giao dịch A kết thúc.

Sau khi khóa được giải phóng, phiên B tiếp tục kiểm tra lịch đặt phòng:

- Nếu phiên A COMMIT và tồn tại lịch giao nhau, phiên B bị từ chối theo quy tắc R5.
- Nếu phiên A ROLLBACK và không còn lịch giao nhau, phiên B được phép đặt phòng.

## 5. Kịch bản CC01 – Kiểm thử có EXCLUDE

### 5.1. Dữ liệu kiểm thử

| Thông tin | Phiên A | Phiên B |
|---|---|---|
| Mã khách hàng | 7 | 8 |
| Mã phòng | 5 | 5 |
| Ngày nhận | 2027-01-10 | 2027-01-12 |
| Ngày trả | 2027-01-15 | 2027-01-17 |
| Số khách | 2 | 1 |

### 5.2. Kết quả

- Phiên A tạo thành công phiếu đặt số 49.
- Phiên B phải chờ khóa.
- Phiên A thực hiện COMMIT.
- Phiên B bị từ chối do vi phạm R5.
- Kết quả cuối cùng chỉ tồn tại phiếu đặt của phiên A.

Đánh giá: PASS.

### 5.3. Minh chứng

- 07_01_CC01_session_A_success.png
- 07_02a_CC01_session_B_waiting.png
- 07_02_CC01_lock_wait.png
- 07_03_CC01_session_B_rejected.png
- 07_04_CC01_final_result.png

## 6. Kịch bản CC02 – Kiểm thử không có EXCLUDE

### 6.1. Dữ liệu kiểm thử

| Thông tin | Phiên A | Phiên B |
|---|---|---|
| Mã khách hàng | 7 | 8 |
| Mã phòng | 5 | 5 |
| Ngày nhận | 2027-02-10 | 2027-02-12 |
| Ngày trả | 2027-02-15 | 2027-02-17 |
| Số khách | 2 | 1 |

### 6.2. Kết quả

- Ràng buộc EXCLUDE được loại bỏ trên database kiểm thử.
- Phiên A tạo thành công phiếu đặt số 50.
- Phiên B phải chờ khóa do phiên A đang giữ.
- Phiên A thực hiện COMMIT.
- Phiên B bị từ chối theo quy tắc R5.
- Kết quả cuối cùng chỉ tồn tại phiếu đặt của phiên A.

Đánh giá: PASS.

Kết quả cho thấy trong điều kiện kiểm thử READ COMMITTED, thủ tục có thể ngăn chặn hai phiên gọi thủ tục đặt phòng trùng lịch mà không cần phụ thuộc vào EXCLUDE.

### 6.3. Minh chứng

- 07_05_CC02_no_exclude.png
- 07_06_CC02_session_A_success.png
- 07_07_CC02_lock_wait.png
- 07_08_CC02_session_B_rejected.png
- 07_09_CC02_final_result.png

## 7. Kịch bản CC03 – Kiểm thử ROLLBACK

### 7.1. Dữ liệu kiểm thử

| Thông tin | Phiên A | Phiên B |
|---|---|---|
| Mã khách hàng | 7 | 8 |
| Mã phòng | 5 | 5 |
| Ngày nhận | 2027-03-10 | 2027-03-12 |
| Ngày trả | 2027-03-15 | 2027-03-17 |
| Số khách | 2 | 1 |

### 7.2. Kết quả

- Phiên A tạo phiếu đặt số 51 trong giao dịch chưa kết thúc.
- Phiên B phải chờ khóa.
- Phiên A thực hiện ROLLBACK.
- Phiếu đặt số 51 không được lưu.
- Phiên B tiếp tục thực thi và đặt phòng thành công.
- Phiên B thực hiện COMMIT.
- Kết quả cuối cùng chỉ tồn tại phiếu đặt của khách hàng B trong khoảng ngày kiểm thử.

Đánh giá: PASS.

### 7.3. Minh chứng

- 07_10_CC03_session_A_success.png
- 07_11_CC03_lock_wait.png
- 07_12_CC03_session_A_rollback.png
- 07_13_CC03_session_B_success.png
- 07_14_CC03_final_result.png

## 8. Bảng tổng hợp kết quả

| Mã | EXCLUDE | Giao dịch A | Mong đợi đối với B | Thực tế | Kết quả |
|---|---|---|---|---|---|
| CC01 | Có | COMMIT | Từ chối R5 | Từ chối R5 | PASS |
| CC02 | Không | COMMIT | Từ chối R5 | Từ chối R5 | PASS |
| CC03 | Không | ROLLBACK | Thành công | Thành công | PASS |

Tổng số kịch bản: 3.

Số kịch bản đạt: 3.

Số kịch bản không đạt: 0.

Tỷ lệ đạt: 100%.

## 9. Kiểm tra database chính

| Bảng | Trước kiểm thử | Sau kiểm thử |
|---|---:|---:|
| khach_hang | 20 | 20 |
| loai_phong | 4 | 4 |
| phong | 20 | 20 |
| dich_vu | 8 | 8 |
| phieu_dat | 30 | 30 |
| su_dung_dich_vu | 25 | 25 |
| thanh_toan | 20 | 20 |
| nhat_ky_trang_thai | 40 | 40 |
| Tổng cộng | 167 | 167 |

Số lượng bản ghi của cả tám bảng không thay đổi.

Ràng buộc EXCLUDE trên database chính vẫn tồn tại.

Minh chứng:

- 07_15_main_database_unchanged.png
- 07_16_main_database_exclude.png

## 10. Giới hạn và lưu ý

- Kiểm thử được thực hiện với hai phiên tại mức cô lập READ COMMITTED.
- Kết quả không đại diện cho tất cả mức cô lập giao dịch hoặc mọi phương thức ghi dữ liệu trực tiếp.
- Khi không có EXCLUDE, các thao tác đặt phòng cần tuân thủ cơ chế khóa và kiểm tra lịch thống nhất.
- Ràng buộc EXCLUDE là lớp bảo vệ bổ sung, không thay thế cơ chế xử lý đồng thời trong thủ tục.
- Việc giữ EXCLUDE trong phiên bản bàn giao cuối cùng cần được giảng viên chấp thuận.
- Thành viên phụ trách kiểm thử độc lập cần thực hiện đối chiếu và xác nhận kết quả.

## 11. Kết luận nghiệm thu

Thủ tục sp_dat_phong v0.1 đạt cả ba kịch bản kiểm thử đặt phòng đồng thời.

Kết quả thực nghiệm xác nhận phiên thứ hai phải chờ khóa và xử lý phù hợp với kết quả COMMIT hoặc ROLLBACK của phiên thứ nhất trong các tình huống đã kiểm thử.

Thủ tục đủ điều kiện nghiệm thu nội bộ để chuyển sang kiểm thử độc lập, tích hợp và hoàn thiện báo cáo.