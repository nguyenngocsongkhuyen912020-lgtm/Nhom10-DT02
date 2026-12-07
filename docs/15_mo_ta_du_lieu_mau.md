# MÔ TẢ DỮ LIỆU MẪU -- ĐỀ TÀI ĐẶT PHÒNG KHÁCH SẠN

## 1. Mục đích

File `02_data.sql` tạo dữ liệu mẫu cho hệ thống đặt phòng khách sạn. Dữ
liệu được dùng để kiểm thử các chức năng, hàm và truy vấn nghiệp vụ của
đề tài.

File sử dụng giao dịch `BEGIN` và `COMMIT`, đồng thời tạo dữ liệu cho 8
bảng.

## 2. Mô tả số lượng dữ liệu

  --------------------------------------------------------------------------------
                   STT Bảng                        Số dòng dự kiến Nội dung
  -------------------- ---------------------- -------------------- ---------------
                     1 `khach_hang`                             40 Thông tin khách
                                                                   hàng mẫu

                     2 `loai_phong`                              4 Bốn loại phòng:
                                                                   Standard,
                                                                   Superior,
                                                                   Deluxe, Suite

                     3 `phong`                                  25 Phòng từ 101
                                                                   đến 505

                     4 `dich_vu`                                20 Các dịch vụ
                                                                   khách sạn

                     5 `phieu_dat`                             220 Phiếu đặt ở bốn
                                                                   trạng thái

                     6 `su_dung_dich_vu`                       240 Các lượt sử
                                                                   dụng dịch vụ
                                                                   gắn với phiếu
                                                                   đặt

                     7 `thanh_toan`                            210 Các khoản thanh
                                                                   toán cho phiếu
                                                                   đã trả

                     8 `nhat_ky_trang_thai`                    350 Lịch sử thay
                                                                   đổi trạng thái
                                                                   phiếu
  --------------------------------------------------------------------------------

*Số lượng trên được tính từ các câu lệnh INSERT trong file SQL; cần đối
chiếu với kết quả truy vấn COUNT(*) trên database sau khi nạp dữ liệu.\*

## 3. Mô tả dữ liệu từng bảng

### 3.1. Khách hàng -- `khach_hang`

-   Tạo 40 khách hàng bằng `generate_series(1, 40)`.
-   Tên khách hàng được tạo theo thứ tự `Khach hang 01` đến
    `Khach hang 40`.
-   CCCD, số điện thoại và email được tạo theo mã thứ tự để có giá trị
    riêng cho từng khách hàng.
-   Địa chỉ được luân phiên giữa Đà Nẵng, Hà Nội, TP. Hồ Chí Minh, Huế
    và Quảng Nam.
-   Ngày tạo được đặt lùi 180 ngày so với ngày chạy script.

### 3.2. Loại phòng -- `loai_phong`

Tạo 4 loại phòng với sức chứa và đơn giá khác nhau:

  Loại phòng     Sức chứa   Đơn giá/đêm
  ------------ ---------- -------------
  Standard              2       450.000
  Superior              2       650.000
  Deluxe                3       850.000
  Suite                 4     1.500.000

### 3.3. Phòng -- `phong`

-   Tạo 25 phòng, từ phòng 101 đến phòng 505.
-   Phòng 101--105 thuộc Standard.
-   Phòng 201--205 thuộc Superior.
-   Phòng 301--405 thuộc Deluxe.
-   Phòng 501--505 thuộc Suite.
-   Phòng 505 được đặt trạng thái `BAO_TRI`; các phòng còn lại ban đầu
    là `TRONG`.
-   Sau khi tạo phiếu đang nhận phòng, 10 phòng tương ứng được cập nhật
    thành `DANG_O`.

### 3.4. Dịch vụ -- `dich_vu`

Tạo 20 dịch vụ, gồm ăn uống, giặt là, đưa đón, thuê phương tiện, spa,
minibar, phòng họp, hồ bơi, gym và các dịch vụ hỗ trợ khác. Mỗi dịch vụ
có đơn vị tính, đơn giá và mô tả.

### 3.5. Phiếu đặt -- `phieu_dat`

Tạo tổng cộng 220 phiếu, chia thành 4 nhóm:

  ------------------------------------------------------------------------
  Trạng thái                                Số phiếu Mô tả
  --------------------- ---------------------------- ---------------------
  `DA_TRA`                                       160 20 phòng đầu, mỗi
                                                     phòng có 8 đợt lưu
                                                     trú

  `DA_NHAN`                                       10 10 phòng đầu đang có
                                                     khách

  `DA_DAT`                                        30 10 phiếu nhận sau 5
                                                     ngày và 20 phiếu nhận
                                                     sau 20 ngày

  `DA_HUY`                                        20 Phiếu hủy có khoảng
                                                     ngày trùng với nhóm
                                                     đặt trước 20 ngày để
                                                     kiểm thử quy tắc bỏ
                                                     qua phiếu hủy
  ------------------------------------------------------------------------

Các phiếu `DA_TRA` được sinh bằng cách kết hợp danh sách phòng với
`generate_series(1, 8)`. Mỗi đợt lưu trú kéo dài 3 đêm. Dữ liệu có một
trường hợp lưu trú liền kề ở phòng 101 để kiểm thử quy tắc khoảng ngày
R6.

Mã khách hàng của 160 phiếu `DA_TRA` được phân bổ bằng công thức:

``` sql
((p.ma_phong * 8 + k) % 35) + 1
```

Công thức này phân bổ các phiếu `DA_TRA` cho 35 khách hàng.

### 3.6. Sử dụng dịch vụ -- `su_dung_dich_vu`

Tạo 240 lượt sử dụng dịch vụ:

-   170 lượt đầu: mỗi phiếu `DA_TRA` hoặc `DA_NHAN` có một lượt sử dụng
    dịch vụ.
-   70 lượt bổ sung: 70 phiếu đầu tiên có thêm một lượt sử dụng dịch vụ.
-   Dịch vụ được chọn theo mã phiếu bằng phép chia lấy dư để phân bổ qua
    danh mục dịch vụ.

### 3.7. Thanh toán -- `thanh_toan`

Tạo 210 dòng thanh toán cho các phiếu `DA_TRA`:

-   110 phiếu có một lần thanh toán toàn bộ.
-   50 phiếu đầu tiên thanh toán đặt cọc 30%.
-   50 phiếu đầu tiên thanh toán phần còn lại khi trả phòng.

Số tiền thanh toán được tính từ tiền phòng và tổng tiền dịch vụ của
phiếu. Phương thức thanh toán gồm tiền mặt, chuyển khoản và thẻ.

### 3.8. Nhật ký trạng thái -- `nhat_ky_trang_thai`

Tạo 350 dòng nhật ký:

  Chuyển trạng thái        Số dòng
  ---------------------- ---------
  `DA_DAT` → `DA_NHAN`         170
  `DA_NHAN` → `DA_TRA`         160
  `DA_DAT` → `DA_HUY`           20
  **Tổng**                 **350**

Nhật ký lưu mã phiếu, trạng thái cũ, trạng thái mới, thời gian thay đổi,
người thực hiện và ghi chú.

## 4. Cách tạo dữ liệu và liên kết giữa các bảng

-   `generate_series` được dùng để sinh nhanh 40 khách hàng và 8 đợt
    phiếu đặt cho mỗi phòng trong nhóm phòng lịch sử.
-   Các bảng giao dịch tham chiếu đến mã khách hàng, mã phòng, mã dịch
    vụ hoặc mã phiếu đặt tương ứng.
-   Đơn giá phòng được lấy từ bảng `loai_phong`; đơn giá dịch vụ được
    lấy từ bảng `dich_vu`.
-   Dữ liệu sử dụng dịch vụ, thanh toán và nhật ký được tạo dựa trên các
    phiếu đặt đã sinh.

Các câu lệnh INSERT sử dụng mã được tạo theo thứ tự dữ liệu mẫu. Vì vậy,
cần chạy `01_schema.sql` trước và chạy `02_data.sql` trên schema sạch,
đúng thứ tự, để các mã khóa ngoại khớp với dữ liệu được tạo.

## 5. Kiểm soát lịch đặt phòng

Dữ liệu được thiết kế để các phiếu đặt hợp lệ của cùng một phòng không
chồng lấn thời gian:

-   Các đợt `DA_TRA` kéo dài 3 đêm và được sắp xếp cách nhau; riêng
    phòng 101 có hai đợt liền kề để kiểm thử quy tắc R6.
-   Các phiếu `DA_NHAN` sử dụng phòng 1--10 trong khoảng từ hôm qua đến
    2 ngày sau hiện tại.
-   Các phiếu `DA_DAT` nhận sau 5 ngày sử dụng phòng 11--20; nhóm nhận
    sau 20 ngày sử dụng phòng 1--20.
-   Các phiếu `DA_HUY` có cùng khoảng ngày với nhóm đặt trước 20 ngày
    nhằm kiểm thử rằng phiếu đã hủy không được tính là lịch đặt chiếm
    phòng.

## 6. Lưu ý đối chiếu yêu cầu số lượng tối thiểu

Theo phân công, yêu cầu nêu bảng danh mục từ 20 dòng và bảng giao dịch
từ 200 dòng. Trong file hiện tại:

-   `phong` có 25 dòng và `dich_vu` có 20 dòng.
-   `khach_hang` có 40 dòng.
-   `loai_phong` chỉ có 4 dòng.

Nếu nhóm hiểu yêu cầu "bảng danh mục ≥ 20 dòng" là áp dụng cho **mọi**
bảng danh mục, thì `loai_phong` hiện chưa đạt mức 20 dòng. Không tự ý
tăng số loại phòng khi chưa thống nhất với nhóm vì việc đó có thể làm
thay đổi ý nghĩa thiết kế dữ liệu.

## 7. Kết luận

File `02_data.sql` tạo dữ liệu mẫu cho 8 bảng, gồm 40 khách hàng, 25
phòng, 20 dịch vụ và 220 phiếu đặt cùng các dữ liệu sử dụng dịch vụ,
thanh toán và nhật ký. Dữ liệu được thiết kế để phục vụ kiểm thử nhiều
trạng thái đặt phòng, tình huống liền kề và tình huống phiếu hủy trùng
khoảng ngày.

Trước khi bàn giao, cần chạy các câu truy vấn đếm dòng trên database để
xác nhận số lượng thực tế và kiểm tra các ràng buộc khóa ngoại, lịch đặt
phòng.
