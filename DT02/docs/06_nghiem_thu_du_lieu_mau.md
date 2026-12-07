
# BIÊN BẢN NGHIỆM THU GIAI ĐOẠN 4
## XÂY DỰNG VÀ KIỂM THỬ DỮ LIỆU MẪU
### ĐỀ TÀI DT02 – HỆ THỐNG ĐẶT PHÒNG KHÁCH SẠN

---

## 1. Thông tin chung

| Thuộc tính | Nội dung |
|---|---|
| Đề tài | DT02 – Hệ thống đặt phòng khách sạn |
| Môn học | Hệ quản trị cơ sở dữ liệu |
| Người phụ trách | Quách Hoàng Thu An |
| Hệ quản trị CSDL | PostgreSQL 18 |
| Công cụ quản trị | pgAdmin 4 |
| Database | dt02_hotel |
| Schema | public |
| Phiên bản schema | v0.2 |
| Phiên bản dữ liệu mẫu | v0.1 |

## 2. Mục tiêu nghiệm thu

- Xác nhận dữ liệu mẫu tương thích với schema v0.2.
- Kiểm tra số lượng và tính toàn vẹn dữ liệu.
- Kiểm tra tính nhất quán nghiệp vụ.
- Xác nhận độ bao phủ các tình huống nghiệp vụ.
- Hoàn thiện tài liệu hướng dẫn triển khai.
- Sao lưu cơ sở dữ liệu và mã nguồn.
- Chuẩn bị sản phẩm bàn giao cho nhóm.


## 3. Danh sách sản phẩm

| STT | Sản phẩm | Trạng thái |
|---:|---|---|
| 1 | src/01_schema.sql | Đã nghiệm thu |
| 2 | src/02_seed_data.sql | Đã hoàn thành |
| 3 | tests/test_01_schema.sql | Đã hoàn thành |
| 4 | tests/test_02_constraints.sql | Đã hoàn thành |
| 5 | tests/test_03_clean_state.sql | Đã hoàn thành |
| 6 | tests/test_04_seed_data.sql | Đã hoàn thành |
| 7 | tests/test_05_financial_summary.sql | Đã hoàn thành |
| 8 | tests/test_06_business_scenarios.sql | Đã hoàn thành |
| 9 | tests/test_07_business_details.sql | Đã hoàn thành |
| 10 | docs/05_du_lieu_mau.md | Đã hoàn thành |
| 11 | docs/06_nghiem_thu_du_lieu_mau.md | Đã hoàn thiện |
| 12 | Minh chứng triển khai và kiểm thử | Đã hoàn thành |
| 13 | Bản sao lưu PostgreSQL | Đã kiểm chứng phục hồi |
| 14 | Bản đóng gói dự án | Chờ kiểm tra ZIP |


## 4. Thống kê dữ liệu mẫu

| STT | Tên bảng | Số bản ghi |
|---:|---|---:|
| 1 | khach_hang | 20 |
| 2 | loai_phong | 4 |
| 3 | phong | 20 |
| 4 | dich_vu | 8 |
| 5 | phieu_dat | 30 |
| 6 | su_dung_dich_vu | 25 |
| 7 | thanh_toan | 20 |
| 8 | nhat_ky_trang_thai | 40 |
| | Tổng cộng | 167 |

## 5. Kết quả kiểm thử

### 5.1. Kiểm thử cấu trúc và ràng buộc

| Nội dung | Kết quả |
|---|---|
| Kiểm thử cấu trúc | 7/7 đạt |
| Kiểm thử ràng buộc | 10/10 PASS |

Các kết quả trên được kế thừa từ
nghiệm thu schema v0.2 ở giai đoạn 3.

### 5.2. Kiểm thử tính nhất quán

| Nhóm | Kết quả |
|---|---|
| A - Toàn vẹn dữ liệu | 3/3 PASS |
| B - Phòng và sức chứa | 4/4 PASS |
| C - Lịch đặt và lưu trú | 4/4 PASS |
| D - Sử dụng dịch vụ | 3/3 PASS |
| E - Chi phí và thanh toán | 3/3 PASS |
| F - Nhật ký trạng thái | 3/3 PASS |
| Tổng cộng | 20/20 PASS |

### 5.3. Kiểm thử thanh toán

- Số phiếu đã trả phòng: 15.
- Số phiếu thanh toán đầy đủ: 15.
- Số phiếu còn nợ: 0.
- Kết quả: 15/15 PASS.

### 5.4. Kiểm thử độ bao phủ nghiệp vụ

| Mã | Tình huống | Kết quả |
|---|---|---|
| NV01 | Đặt phòng thành công | PASS |
| NV02 | Khách đã nhận phòng | PASS |
| NV03 | Khách đã trả phòng | PASS |
| NV04 | Khách hủy đặt phòng | PASS |
| NV05 | Hai lịch đặt liền kề | PASS |
| NV06 | Đặt lại phòng sau khi hủy | PASS |
| NV07 | Sử dụng nhiều dịch vụ | PASS |
| NV08 | Đang ở, chưa sử dụng dịch vụ | PASS |
| NV09 | Thanh toán nhiều lần | PASS |
| NV10 | Đã đặt, chưa thanh toán | PASS |
| NV11 | Phòng đang bảo trì | PASS |
| NV12 | Có nhật ký trạng thái | PASS |

Tổng cộng: 12/12 PASS, 0 FAIL.

## 6. Tổng hợp kết quả nghiệm thu

| Nhóm kiểm tra | Đạt | Tổng số |
|---|---:|---:|
| Cấu trúc | 7 | 7 |
| Ràng buộc | 10 | 10 |
| Tính nhất quán | 20 | 20 |
| Đối chiếu thanh toán | 15 | 15 |
| Độ bao phủ nghiệp vụ | 12 | 12 |
| Tổng lượt kiểm tra | 64 | 64 |

Lưu ý: 64 là tổng lượt kiểm tra thuộc
các nhóm khác nhau, không phải 64 ca
kiểm thử phần mềm độc lập.

## 7. Minh chứng nghiệm thu

### 7.1. Triển khai dữ liệu mẫu

![Seed success](../screenshots/04_01_seed_success.png)

### 7.2. Kiểm thử tính nhất quán

![Consistency](../screenshots/04_03_consistency_test.png)

### 7.3. Kiểm thử thanh toán

![Financial](../screenshots/04_04_financial_summary.png)

### 7.4. Kiểm thử nghiệp vụ

![Business](../screenshots/04_05_business_scenarios.png)

### 7.5. Trạng thái dữ liệu cuối cùng

![Final state](../screenshots/04_13_final_data_state.png)

Các minh chứng chi tiết khác được lưu
trong thư mục screenshots.


## 8. Sao lưu và phục hồi

### 8.1. Bản sao lưu PostgreSQL

- Tên file: dt02_hotel_schema_v0.2_seed_v0.1.backup.
- Định dạng: Custom.
- Database nguồn: dt02_hotel.
- Nội dung: cấu trúc, ràng buộc và dữ liệu.
- Vị trí lưu trữ: thư mục backup.
- Trạng thái: Đã sao lưu thành công.

![Database Backup](../screenshots/04_14_database_backup.png)

### 8.2. Kiểm thử phục hồi

Bản sao lưu được phục hồi trên một cơ sở dữ liệu
độc lập nhằm bảo vệ cơ sở dữ liệu gốc.

- Database kiểm thử: dt02_hotel_restore_test.
- Hệ quản trị: PostgreSQL 18.
- Số bảng phục hồi: 8/8.
- Tổng số bản ghi: 167/167.
- Kiểm thử cấu trúc: 7/7 đạt.
- Kiểm thử tính nhất quán: 20/20 PASS.
- Kiểm thử thanh toán: 15/15 PASS.
- Kiểm thử nghiệp vụ: 12/12 PASS.
- Tiêu chí kiểm chứng phục hồi: 8/8 đạt.

Kết luận: Bản sao lưu có khả năng phục hồi
thành công trong môi trường kiểm thử hiện tại.

![Database Restore](../screenshots/04_15_database_restore.png)

![Restore Data Summary](../screenshots/04_16a_restore_data_summary.png)

![Restore Verification](../screenshots/04_16_restore_verification.png)

### 8.3. Bản đóng gói dự án

- Tên file: DT02_schema_v0.2_seed_v0.1.zip.
- Nội dung: docs, src, tests, screenshots, backup.
- Phiên bản schema: v0.2.
- Phiên bản dữ liệu mẫu: v0.1.
- Bản sao lưu giai đoạn 3 được giữ nguyên.
- Trạng thái: Chờ kiểm tra ZIP.


## 9. Phạm vi bàn giao

Sản phẩm bàn giao bao gồm:

- Cấu trúc cơ sở dữ liệu v0.2.
- Bộ dữ liệu mẫu v0.1.
- Bộ mã nguồn kiểm thử.
- Tài liệu thiết kế cơ sở dữ liệu.
- Tài liệu hướng dẫn sử dụng dữ liệu mẫu.
- Minh chứng triển khai và kiểm thử.
- Bản sao lưu cơ sở dữ liệu.
- Biên bản nghiệm thu.

Các thành viên sử dụng schema v0.2
làm cơ sở triển khai module tiếp theo.

Không tự ý thay đổi cấu trúc hoặc dữ liệu
mẫu chuẩn khi chưa thống nhất trong nhóm.

## 10. Giới hạn nghiệm thu

Giai đoạn 4 xác nhận chất lượng dữ liệu
mẫu trong phạm vi kiểm thử đã xây dựng.

Chưa nghiệm thu toàn bộ:

- Function và procedure nghiệp vụ.
- Trigger tự động xử lý nghiệp vụ.
- Phân quyền và bảo mật.
- Giao dịch đồng thời.
- Hiệu năng trên dữ liệu quy mô lớn.
- Tích hợp ứng dụng hoàn chỉnh.

Các nội dung trên thuộc phạm vi triển khai
và kiểm thử ở những giai đoạn tiếp theo.


## 11. Xác nhận nghiệm thu

| Nội dung nghiệm thu | Kết quả |
|---|---|
| Schema v0.2 | Đạt |
| Dữ liệu mẫu v0.1 | Đạt |
| Số lượng bảng | 8/8 |
| Số lượng bản ghi | 167/167 |
| Kiểm thử cấu trúc | 7/7 đạt |
| Kiểm thử ràng buộc | 10/10 PASS |
| Kiểm thử tính nhất quán | 20/20 PASS |
| Kiểm tra thanh toán | 15/15 PASS |
| Kiểm thử độ bao phủ nghiệp vụ | 12/12 PASS |
| Tài liệu hướng dẫn | Đã hoàn thành |
| Minh chứng kiểm thử | Đã hoàn thành |
| Sao lưu PostgreSQL | Thành công |
| Kiểm chứng phục hồi | 8/8 đạt |
| Đóng gói dự án | Chờ kiểm tra ZIP |

### Kết luận

Bộ dữ liệu mẫu v0.1 tương thích với schema v0.2,
gồm 167 bản ghi thuộc 8 bảng.

Các kiểm thử cấu trúc, ràng buộc, tính nhất quán,
thanh toán và độ bao phủ nghiệp vụ đều đạt
kết quả mong đợi.

Bản sao lưu PostgreSQL đã được kiểm chứng khả năng
phục hồi trên cơ sở dữ liệu độc lập.

Sản phẩm đáp ứng mục tiêu hỗ trợ triển khai
và kiểm thử các module nghiệp vụ tiếp theo.

Schema v0.2 và dữ liệu mẫu v0.1 được sử dụng
làm phiên bản cơ sở để bàn giao cho nhóm.

Mọi thay đổi tiếp theo cần được thống nhất,
kiểm thử và cập nhật lịch sử phiên bản.

Kết luận giai đoạn 4: Đạt yêu cầu kỹ thuật,
chờ xác nhận đóng gói sản phẩm.

Giai đoạn 4 đã hoàn thành.

Sản phẩm được đóng gói đầy đủ, bản sao lưu
đã được kiểm chứng khả năng phục hồi và
sẵn sàng bàn giao cho các thành viên trong nhóm.
---

**KẾT THÚC BIÊN BẢN**

