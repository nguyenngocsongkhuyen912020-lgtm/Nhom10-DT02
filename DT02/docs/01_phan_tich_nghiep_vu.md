# PHÂN TÍCH NGHIỆP VỤ HỆ THỐNG ĐẶT PHÒNG KHÁCH SẠN

## 1. Mô tả bài toán
Hệ thống đặt phòng khách sạn được xây dựng nhằm quản lý tập trung thông tin khách hàng, loại phòng, phòng, phiếu đặt phòng, dịch vụ và thanh toán.

Hệ thống hỗ trợ các nghiệp vụ từ khi khách hàng yêu cầu đặt phòng, kiểm tra khả năng đáp ứng của phòng, nhận phòng, sử dụng dịch vụ đến khi trả phòng và thanh toán.

Một vấn đề quan trọng trong quá trình quản lý khách sạn là đảm bảo một phòng không được đặt cho nhiều khách hàng trong các khoảng thời gian lưu trú giao nhau. Đặc biệt, khi nhiều người dùng thực hiện đặt cùng một phòng đồng thời, hệ thống phải có cơ chế kiểm soát giao dịch để đảm bảo tính nhất quán của dữ liệu.

Đề tài sử dụng hệ quản trị cơ sở dữ liệu PostgreSQL 18, kết hợp SQL và PL/pgSQL để xây dựng các truy vấn, khung nhìn, thủ tục lưu trữ, hàm và bẫy sự kiện nhằm đáp ứng yêu cầu nghiệp vụ.

## 2. Mục tiêu hệ thống

- Quản lý tập trung thông tin khách hàng và phòng khách sạn.
- Kiểm tra tình trạng phòng theo khoảng thời gian lưu trú.
- Thực hiện nghiệp vụ đặt phòng, nhận phòng và trả phòng.
- Ngăn chặn các trường hợp đặt phòng trùng lịch.
- Kiểm soát các giao dịch đặt phòng đồng thời.
- Quản lý dịch vụ và tính chi phí lưu trú.
- Ghi nhận lịch sử thay đổi trạng thái phiếu đặt.
- Đảm bảo tính toàn vẹn và nhất quán của cơ sở dữ liệu.

## 3. Phạm vi hệ thống
Hệ thống tập trung vào các nghiệp vụ quản lý dữ liệu tại tầng cơ sở dữ liệu, bao gồm:

- Quản lý khách hàng.
- Quản lý loại phòng và phòng.
- Quản lý phiếu đặt phòng.
- Quản lý nhận phòng và trả phòng.
- Quản lý dịch vụ và sử dụng dịch vụ.
- Tính chi phí và quản lý thanh toán.
- Ghi nhật ký thay đổi trạng thái.
- Truy vấn, thống kê và kiểm thử nghiệp vụ.

Đề tài không tập trung xây dựng giao diện website, ứng dụng di động hoặc tích hợp cổng thanh toán trực tuyến.

## 4. Các thực thể của hệ thống

| STT | Tên thực thể | Tên bảng | Chức năng |
|---|---|---|---|
| 1 | Khách hàng | khach_hang | Quản lý thông tin khách hàng |
| 2 | Loại phòng | loai_phong | Quản lý loại phòng, sức chứa và đơn giá |
| 3 | Phòng | phong | Quản lý thông tin từng phòng |
| 4 | Phiếu đặt phòng | phieu_dat | Quản lý thông tin đặt phòng và lưu trú |
| 5 | Dịch vụ | dich_vu | Quản lý danh mục dịch vụ |
| 6 | Sử dụng dịch vụ | su_dung_dich_vu | Ghi nhận dịch vụ khách hàng sử dụng |
| 7 | Thanh toán | thanh_toan | Ghi nhận các khoản thanh toán |
| 8 | Nhật ký trạng thái | nhat_ky_trang_thai | Lưu lịch sử thay đổi trạng thái phiếu đặt |

## 5. Luồng nghiệp vụ

1. Khách hàng cung cấp thông tin và yêu cầu đặt phòng.
2. Hệ thống kiểm tra thông tin khách hàng, phòng, sức chứa và khoảng thời gian lưu trú.
3. Hệ thống kiểm tra trùng lịch đặt phòng.
4. Nếu các điều kiện hợp lệ, hệ thống tạo phiếu đặt phòng.
5. Khi khách đến, hệ thống thực hiện thủ tục nhận phòng.
6. Trong thời gian lưu trú, hệ thống ghi nhận các dịch vụ phát sinh.
7. Khi khách trả phòng, hệ thống tính tiền phòng và tiền dịch vụ.
8. Hệ thống ghi nhận thanh toán và cập nhật trạng thái.
9. Các thay đổi trạng thái phiếu đặt được ghi vào nhật ký.

## 6. Quy định trạng thái

### 6.1. Trạng thái phiếu đặt phòng

| Trạng thái | Ý nghĩa |
|---|---|
| DA_DAT | Đã đặt phòng |
| DA_NHAN | Đã nhận phòng |
| DA_TRA | Đã trả phòng |
| DA_HUY | Đã hủy đặt phòng |

Các chuyển đổi trạng thái hợp lệ:

- DA_DAT → DA_NHAN
- DA_NHAN → DA_TRA
- DA_DAT → DA_HUY

### 6.2. Trạng thái phòng

| Trạng thái | Ý nghĩa |
|---|---|
| TRONG | Không có khách đang lưu trú |
| DANG_O | Đang có khách lưu trú |
| BAO_TRI | Đang bảo trì |

Trạng thái TRONG không đồng nghĩa với việc phòng chưa được đặt trước. Khả năng đặt phòng phải được xác định dựa trên khoảng thời gian lưu trú.

## 7. Quy tắc nghiệp vụ

| Mã | Nội dung |
|---|---|
| R1 | Ngày trả phòng phải sau ngày nhận phòng. |
| R2 | Khách hàng và phòng phải tồn tại trước khi đặt phòng. |
| R3 | Không cho phép đặt phòng đang bảo trì. |
| R4 | Số khách phải lớn hơn 0 và không vượt quá sức chứa của phòng. |
| R5 | Không cho phép các phiếu đặt cùng phòng có khoảng lưu trú giao nhau, ngoại trừ phiếu đã hủy. |
| R6 | Cho phép các khoảng lưu trú liền kề. |
| R7 | Phiếu đã hủy không được tính vào kiểm tra trùng lịch. |
| R8 | Chỉ nhận phòng đối với phiếu có trạng thái DA_DAT và phòng có thể tiếp nhận khách. |
| R9 | Không nhận phòng trước ngày nhận dự kiến. |
| R10 | Chỉ trả phòng đối với phiếu có trạng thái DA_NHAN. |
| R11 | Đơn giá và số tiền không được âm; số lượng dịch vụ phải lớn hơn 0. |
| R12 | Không được xóa phiếu đã nhận hoặc đã trả phòng. |
| R13 | Các thay đổi trạng thái phiếu đặt phải được ghi nhật ký. |
| R14 | Các giao dịch đặt cùng một phòng đồng thời phải được kiểm soát để tránh trùng lịch. |
| R15 | Tổng chi phí được tính thống nhất từ tiền phòng và tiền dịch vụ. |

## 8. Quy tắc kiểm tra trùng lịch

Khoảng thời gian lưu trú được biểu diễn theo quy ước [ngày nhận, ngày trả).

Ngày nhận thuộc khoảng lưu trú, ngày trả không thuộc khoảng lưu trú.

Hai khoảng lưu trú giao nhau khi đồng thời thỏa mãn:

- Ngày nhận mới nhỏ hơn ngày trả cũ.
- Ngày trả mới lớn hơn ngày nhận cũ.

Các phiếu đặt có trạng thái DA_HUY không được xét khi kiểm tra trùng lịch.

Khi nhiều giao dịch cùng yêu cầu đặt một phòng, hệ thống sử dụng cơ chế khóa dòng phòng bằng SELECT FOR UPDATE, sau đó kiểm tra lại lịch đặt trước khi tạo phiếu mới. Các thao tác liên quan đến thay đổi lịch đặt phải tuân thủ cùng quy tắc kiểm soát đồng thời.

## 9. Quy ước thiết kế

- Mỗi phiếu đặt phòng tương ứng với một phòng.
- Một khách hàng có thể có nhiều phiếu đặt phòng.
- Một phòng có thể có nhiều phiếu đặt ở các khoảng thời gian không giao nhau.
- Một phiếu đặt có thể phát sinh nhiều lượt sử dụng dịch vụ.
- Một phiếu đặt có thể có nhiều khoản thanh toán.
- Đơn giá phòng được lưu tại thời điểm đặt phòng.
- Đơn giá dịch vụ được lưu tại thời điểm sử dụng.
- Tiền phòng dự kiến được tính bằng số đêm đặt nhân với đơn giá phòng đã lưu.
- Tiền dịch vụ được tính bằng số lượng nhân với đơn giá dịch vụ đã lưu.
- Tên bảng và tên cột sử dụng tiếng Việt không dấu, chữ thường và dấu gạch dưới.
- Các khoản tiền sử dụng đơn vị Việt Nam đồng (VND).

## 10. Định hướng triển khai

Hệ quản trị cơ sở dữ liệu: PostgreSQL 18.

Ngôn ngữ triển khai: SQL và PL/pgSQL.

Các cơ chế chính:

- Khóa chính và khóa ngoại.
- Ràng buộc NOT NULL, UNIQUE và CHECK.
- Chỉ mục INDEX.
- Thủ tục lưu trữ.
- Hàm do người dùng định nghĩa.
- Khung nhìn.
- Bẫy sự kiện.
- Giao dịch và khóa dòng.
- Kiểm thử nghiệp vụ và kiểm thử đồng thời.