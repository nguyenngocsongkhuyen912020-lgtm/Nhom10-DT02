# BIÊN BẢN BÀN GIAO SẢN PHẨM CÁ NHÂN

## 1. Thông tin chung

- Đề tài: DT02 – Hệ thống đặt phòng khách sạn.
- Môn học: Hệ quản trị cơ sở dữ liệu.
- Nhóm thực hiện: Nhóm 10.
- Người bàn giao: Quách Hoàng Thu An.
- Hệ quản trị: PostgreSQL 18.6.
- Nhiệm vụ: Thiết kế cơ sở dữ liệu và xây dựng thủ tục đặt phòng.

## 2. Danh sách sản phẩm bàn giao

| STT | Sản phẩm | Phiên bản |
|---|---|---|
| 1 | Phân tích nghiệp vụ | Đã hoàn thành |
| 2 | Thiết kế cơ sở dữ liệu và ERD | v0.2 |
| 3 | Mã nguồn tạo schema | v0.2 |
| 4 | Dữ liệu mẫu gồm 167 bản ghi | v0.1 |
| 5 | Thủ tục sp_dat_phong | v0.1 |
| 6 | Bộ kiểm thử thủ tục đặt phòng | v0.2 |
| 7 | Tài liệu kiểm thử đồng thời | Đã hoàn thành |
| 8 | Tài liệu kiểm thử bổ sung | Đã hoàn thành |
| 9 | Hướng dẫn cài đặt và triển khai | Đã hoàn thành |

## 3. Kết quả kiểm thử

| Nội dung | Kết quả |
|---|---|
| Kiểm tra cấu trúc schema | 7/7 |
| Kiểm thử ràng buộc | 10/10 |
| Kiểm tra tính nhất quán dữ liệu mẫu | 20/20 |
| Kiểm tra dữ liệu tài chính | 15/15 |
| Kiểm tra tình huống nghiệp vụ | 12/12 |
| Kiểm thử thủ tục đặt phòng | 24/24 |
| Bao phủ tình huống trùng lịch do nhóm yêu cầu | 11/11 |
| Kiểm thử đồng thời | 3/3 |
| Sao lưu và phục hồi dữ liệu mẫu | Thành công |

Các kết quả trên là kết quả kiểm thử nội bộ của người thực hiện.

## 4. Bàn giao mã nguồn trên GitHub

- Repository: Nhom10-DT02.
- Nhánh thiết kế cơ sở dữ liệu: `feature/schema`.
- Nhánh thủ tục đặt phòng: `feature/booking-procedure`.
- Commit triển khai thủ tục: `ae39f01`.
- Commit bổ sung kiểm thử: `c40aab1`.
- Pull Request thủ tục đặt phòng: #2.

Mã nguồn đã được đẩy lên GitHub và gửi yêu cầu tích hợp.

## 5. Lưu ý khi tích hợp

- Sử dụng schema v0.2 làm nền tảng triển khai.
- Thống nhất tên bảng, tên cột và các giá trị trạng thái.
- Giữ nguyên quy ước khoảng ngày đặt phòng [ngày nhận, ngày trả).
- Không tính phiếu đã hủy khi kiểm tra trùng lịch.
- Thủ tục đặt phòng sử dụng SELECT FOR UPDATE để khóa dòng phòng.
- Ràng buộc EXCLUDE là lớp bảo vệ bổ sung, đang chờ giảng viên chấp thuận.
- File 04_procedures.sql hiện chứa thủ tục đặt phòng của An, chưa tích hợp thủ tục của các thành viên khác.
- Khuyên tiếp tục thực hiện kiểm thử độc lập.
- Không tự ý thay đổi cấu trúc cơ sở dữ liệu khi chưa thống nhất với nhóm.

## 6. Trạng thái bàn giao

Các sản phẩm thuộc phạm vi nhiệm vụ cá nhân đã được triển khai và kiểm thử nội bộ.

Sản phẩm sẵn sàng bàn giao để nhóm kiểm thử độc lập, tích hợp và hoàn thiện hệ thống.

Việc nghiệm thu cấp nhóm và hợp nhất mã nguồn được thực hiện sau khi các thành viên thống nhất.