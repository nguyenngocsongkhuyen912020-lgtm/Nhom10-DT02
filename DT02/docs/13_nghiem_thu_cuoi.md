# BIÊN BẢN NGHIỆM THU SẢN PHẨM CÁ NHÂN

## 1. Thông tin chung

- Đề tài: DT02 – Hệ thống đặt phòng khách sạn.
- Môn học: Hệ quản trị cơ sở dữ liệu.
- Nhóm thực hiện: Nhóm 10.
- Người thực hiện: Quách Hoàng Thu An.
- Hệ quản trị cơ sở dữ liệu: PostgreSQL 18.6.
- Ngày nghiệm thu nội bộ: 07/12/2026.

## 2. Phiên bản sản phẩm

| Thành phần | Phiên bản |
|---|---|
| Schema | v0.2 |
| Dữ liệu mẫu | v0.1 |
| Thủ tục sp_dat_phong | v0.1 |
| Bộ kiểm thử thủ tục | v0.2 |

## 3. Nội dung công việc đã thực hiện

- Phân tích nghiệp vụ đặt phòng khách sạn.
- Thiết kế cơ sở dữ liệu và sơ đồ ERD.
- Xây dựng cấu trúc 8 bảng dữ liệu.
- Thiết lập khóa chính, khóa ngoại, ràng buộc và chỉ mục.
- Xây dựng dữ liệu mẫu gồm 167 bản ghi.
- Xây dựng thủ tục đặt phòng bằng PL/pgSQL.
- Kiểm tra và ngăn chặn đặt phòng trùng lịch.
- Xử lý giao dịch đồng thời bằng cơ chế khóa dòng.
- Xây dựng bộ kiểm thử thủ tục.
- Kiểm thử sao lưu và phục hồi cơ sở dữ liệu.
- Soạn tài liệu triển khai và bàn giao cá nhân.
- Hoàn thiện nội dung mục 5 báo cáo nhóm.

## 4. Tổng hợp kết quả kiểm thử

| Nội dung | Kết quả |
|---|---|
| Kiểm tra cấu trúc schema | 7/7 PASS |
| Kiểm thử ràng buộc | 10/10 PASS |
| Kiểm tra tính nhất quán dữ liệu | 20/20 PASS |
| Kiểm tra dữ liệu tài chính | 15/15 PASS |
| Kiểm tra tình huống nghiệp vụ | 12/12 PASS |
| Kiểm thử thủ tục đặt phòng | 24/24 PASS |
| Bao phủ tình huống trùng lịch nhóm yêu cầu | 11/11 |
| Kiểm thử đồng thời | 3/3 PASS |
| Kiểm thử thủ tục sau phục hồi | 24/24 PASS |
| Kiểm tra số lượng dữ liệu sau ROLLBACK | 8/8 bảng, 167 bản ghi |

## 5. Sao lưu và phục hồi

File sao lưu cuối:

`backup/dt02_hotel_booking_v0.1_final.backup`

Cơ sở dữ liệu kiểm chứng:

`dt02_hotel_final_restore_test`

Kết quả:

- Phục hồi cơ sở dữ liệu thành công.
- Thủ tục đặt phòng hoạt động sau phục hồi.
- Bộ kiểm thử thủ tục đạt 24/24 ca.
- Thực hiện ROLLBACK thành công.
- Số lượng dữ liệu sau kiểm thử đúng với 167 bản ghi ban đầu.

## 6. Quản lý mã nguồn

- Repository: Nhom10-DT02.
- Nhánh thiết kế cơ sở dữ liệu: feature/schema.
- Nhánh thủ tục đặt phòng: feature/booking-procedure.
- Pull Request bàn giao thủ tục: #2.
- Commit bổ sung bộ kiểm thử: c40aab1.

Mã nguồn thủ tục và bộ kiểm thử bổ sung đã được đưa lên GitHub. Việc review, hợp nhất và tích hợp tiếp tục được thực hiện theo quy trình của nhóm.

## 7. Hạn chế và lưu ý khi tích hợp

- Kiểm thử đồng thời được thực hiện với hai phiên kết nối tại mức cô lập READ COMMITTED.
- Chưa đánh giá hiệu năng khi số lượng giao dịch đồng thời tăng cao.
- Ràng buộc EXCLUDE được giữ trong schema, chờ ý kiến giảng viên.
- Các thao tác thay đổi lịch đặt phòng cần tuân thủ cơ chế khóa và kiểm tra lịch thống nhất.
- Cần tiếp tục kiểm thử độc lập và kiểm thử tích hợp với các chức năng của thành viên khác.

## 8. Kết luận nghiệm thu

Sản phẩm cá nhân đã đáp ứng các yêu cầu trong phạm vi kiểm thử nội bộ.

Cấu trúc cơ sở dữ liệu, dữ liệu mẫu, thủ tục đặt phòng, bộ kiểm thử và tài liệu kỹ thuật đủ điều kiện bàn giao cho nhóm tiếp tục tích hợp.

Trạng thái nghiệm thu kỹ thuật: ĐẠT.

Trạng thái đóng gói: ĐẠT.

Gói bàn giao: DT02_ThuAn_Final_v1.0.zip.

Bản ZIP trước khi chốt biên bản đã được giải nén
và kiểm chứng SHA256, đạt 106/106 file, không có
file thiếu hoặc sai khác nội dung.

Trạng thái nghiệm thu cấp nhóm: Chờ kiểm thử độc lập và tích hợp.

**Người thực hiện: Quách Hoàng Thu An.**