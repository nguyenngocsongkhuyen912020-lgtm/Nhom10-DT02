# KIỂM THỬ BỔ SUNG THỦ TỤC ĐẶT PHÒNG

## 1. Thông tin chung

- Đề tài: DT02 – Hệ thống đặt phòng khách sạn.
- Người thực hiện: Quách Hoàng Thu An.
- Hệ quản trị: PostgreSQL 18.6.
- Công cụ kiểm thử: pgAdmin 4.
- Schema: v0.2.
- Procedure: sp_dat_phong v0.1.
- Phiên bản bộ kiểm thử: v0.2.
- File kiểm thử: `tests/test_08_booking_procedure.sql`.

## 2. Mục đích

Bổ sung các tình huống kiểm thử còn thiếu sau khi đối chiếu với danh sách 11 ca kiểm thử trùng lịch do thành viên Khuyên cung cấp.

Đảm bảo thủ tục đặt phòng xử lý đúng các trường hợp giao nhau, liền kề, phiếu đã hủy và đặt cùng khoảng thời gian tại các phòng khác nhau.

## 3. Đối chiếu yêu cầu kiểm thử

| Ca yêu cầu | Tình huống | Mã kiểm thử | Kết quả |
|---|---|---|---|
| 1 | Lồng nhau | TC03 | PASS |
| 2 | Chồm đầu | TC04 | PASS |
| 3 | Chồm cuối | TC05 | PASS |
| 4 | Trùng khít | TC06 | PASS |
| 5 | Bao trùm | TC07 | PASS |
| 6 | Trùng đúng đêm cuối | TC23 | PASS |
| 7 | Liền kề sau | TC12 | PASS |
| 8 | Liền kề trước | TC11 | PASS |
| 9 | Không giao nhau | TC09, TC10 | PASS |
| 10 | Phiếu cũ đã hủy | TC13 | PASS |
| 11 | Khác phòng, cùng ngày | TC24 | PASS |

Các ca kiểm thử sử dụng mã phòng và ngày kiểm thử phù hợp với dữ liệu mẫu hiện tại, tương đương về mặt nghiệp vụ với các tình huống được yêu cầu.

## 4. Nội dung kiểm thử bổ sung

### 4.1. TC23 – Trùng đúng đêm cuối

- Phiếu gốc: từ v_ngay + 10 đến v_ngay + 15.
- Phiếu mới: từ v_ngay + 14 đến v_ngay + 15.
- Hai phiếu thuộc cùng một phòng.
- Mong đợi: từ chối đặt phòng, báo lỗi R5.
- Thực tế: thủ tục báo lỗi R5.
- Kết quả: PASS.

### 4.2. TC24 – Khác phòng, cùng khoảng ngày

- Phiếu gốc: từ v_ngay + 10 đến v_ngay + 15.
- Phiếu mới: từ v_ngay + 10 đến v_ngay + 15.
- Hai phiếu thuộc hai phòng khác nhau.
- Mong đợi: đặt phòng thành công.
- Thực tế: thủ tục trả về mã phiếu đặt mới.
- Kết quả: PASS.

## 5. Tổng hợp kết quả

| Tiêu chí | v0.1 | v0.2 |
|---|---:|---:|
| Tổng số ca kiểm thử | 22 | 24 |
| PASS | 22 | 24 |
| FAIL | 0 | 0 |
| Tỷ lệ thành công | 100% | 100% |
| Bao phủ yêu cầu của Khuyên | 9/11 | 11/11 |

## 6. Bảo toàn dữ liệu

Sau khi hoàn thành kiểm thử, thực hiện ROLLBACK để hoàn tác dữ liệu phát sinh.

| Bảng | Số bản ghi sau ROLLBACK |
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

Số lượng bản ghi của database chính được giữ nguyên sau kiểm thử.

## 7. Minh chứng

| File ảnh | Nội dung |
|---|---|
| 09_01_booking_test_24_cases.png | Kết quả 24 ca kiểm thử |
| 09_02_booking_test_summary.png | Tổng hợp PASS và FAIL |
| 09_03_booking_test_rollback.png | Hoàn tác giao dịch |
| 09_04_data_after_rollback.png | Kiểm tra dữ liệu sau hoàn tác |

Các ảnh được lưu trong thư mục `screenshots`.

## 8. Kiểm soát phiên bản

- Giữ nguyên Schema v0.2.
- Giữ nguyên Procedure sp_dat_phong v0.1.
- Nâng phiên bản bộ kiểm thử từ v0.1 lên v0.2.
- Lưu bản sao bộ kiểm thử v0.1 trước khi chỉnh sửa.
- Không thay đổi cấu trúc cơ sở dữ liệu và dữ liệu mẫu.

## 9. Kết luận

Bộ kiểm thử thủ tục đặt phòng đạt 24/24 ca, bao phủ đầy đủ 11/11 tình huống kiểm thử trùng lịch do nhóm yêu cầu.

Hai ca kiểm thử bổ sung đều đạt kết quả mong đợi. Không cần thay đổi mã nguồn thủ tục đặt phòng.

Bộ kiểm thử v0.2 đủ điều kiện bàn giao để nhóm tiếp tục tích hợp hệ thống.
