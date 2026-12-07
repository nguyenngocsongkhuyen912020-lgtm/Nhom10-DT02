
# HƯỚNG DẪN SỬ DỤNG DỮ LIỆU MẪU
## ĐỀ TÀI DT02 – HỆ THỐNG ĐẶT PHÒNG KHÁCH SẠN

---

## 1. Thông tin chung

| Thuộc tính | Nội dung |
|---|---|
| Đề tài | DT02 – Hệ thống đặt phòng khách sạn |
| Môn học | Hệ quản trị cơ sở dữ liệu |
| Người phụ trách | Quách Hoàng Thu An |
| Hệ quản trị CSDL | PostgreSQL 18 |
| Công cụ quản trị | pgAdmin 4 |
| Tên cơ sở dữ liệu | dt02_hotel |
| Schema | public |
| Phiên bản cấu trúc | v0.2 |
| Phiên bản dữ liệu mẫu | v0.1 |
| Tổng số bảng | 8 |
| Tổng số bản ghi mẫu | 167 |

## 2. Mục đích xây dựng dữ liệu mẫu

Bộ dữ liệu mẫu được xây dựng nhằm:

- Mô phỏng các hoạt động nghiệp vụ của khách sạn.
- Kiểm tra tính nhất quán và toàn vẹn dữ liệu.
- Hỗ trợ triển khai các truy vấn nghiệp vụ.
- Hỗ trợ xây dựng function, procedure và trigger.
- Hỗ trợ kiểm thử chức năng của các thành viên.
- Cung cấp dữ liệu cho thống kê và báo cáo.
- Tạo môi trường kiểm thử thống nhất trong nhóm.

Dữ liệu được sử dụng cho mục đích học tập,
phát triển và kiểm thử hệ thống.

## 3. Yêu cầu môi trường

### 3.1. Phần mềm

- PostgreSQL 18.
- pgAdmin 4.
- Visual Studio Code hoặc trình soạn thảo SQL.
- Extension btree_gist trong PostgreSQL.

### 3.2. Cơ sở dữ liệu

- Tên cơ sở dữ liệu: dt02_hotel.
- Schema sử dụng: public.
- Múi giờ sử dụng: Asia/Ho_Chi_Minh.
- Người thực thi có đủ quyền tạo đối tượng
  và thao tác trên cơ sở dữ liệu.

### 3.3. Điều kiện triển khai

- Schema phải tương thích với phiên bản v0.2.
- Đầy đủ 8 bảng và các ràng buộc.
- Không có dữ liệu trước khi chạy seed data.
- Không tự ý thay đổi cấu trúc bảng.

## 4. Danh sách file triển khai và kiểm thử

| File | Chức năng |
|---|---|
| src/01_schema.sql | Khởi tạo cấu trúc CSDL |
| src/02_seed_data.sql | Khởi tạo dữ liệu mẫu |
| tests/test_01_schema.sql | Kiểm thử cấu trúc |
| tests/test_02_constraints.sql | Kiểm thử ràng buộc |
| tests/test_03_clean_state.sql | Kiểm tra CSDL trống |
| tests/test_04_seed_data.sql | Kiểm tra tính nhất quán |
| tests/test_05_financial_summary.sql | Kiểm tra chi phí và thanh toán |
| tests/test_06_business_scenarios.sql | Kiểm tra độ bao phủ nghiệp vụ |
| tests/test_07_business_details.sql | Minh chứng chi tiết nghiệp vụ |

Các file kiểm thử từ test_04 đến test_07
chỉ đọc dữ liệu, không thay đổi bản ghi.

## 5. Quy trình triển khai

### 5.1. Tạo cơ sở dữ liệu

Mở pgAdmin 4 và kết nối PostgreSQL.

Tạo cơ sở dữ liệu dt02_hotel nếu chưa tồn tại.

Có thể thực hiện bằng câu lệnh sau từ một
cơ sở dữ liệu quản trị như postgres:

```sql
CREATE DATABASE dt02_hotel;
```

Không thực hiện lại nếu cơ sở dữ liệu đã tồn tại.

### 5.2. Khởi tạo cấu trúc

Mở Query Tool của dt02_hotel.

Mở và thực thi file:

src/01_schema.sql

Kiểm tra giao dịch kết thúc thành công.

Sau đó thực thi:

tests/test_01_schema.sql

Kết quả mong đợi: 7/7 kiểm tra đạt.

### 5.3. Kiểm thử ràng buộc

Thực thi file:

tests/test_02_constraints.sql

Kết quả mong đợi:

- PASS: 10/10.
- FAIL: 0.

Bộ kiểm thử được thực hiện trên môi trường
kiểm thử và hoàn tác dữ liệu phát sinh.

### 5.4. Kiểm tra trạng thái ban đầu

Thực thi file:

tests/test_03_clean_state.sql

Kết quả mong đợi:

- Đầy đủ 8 bảng.
- Mỗi bảng có 0 bản ghi.

Nếu đã tồn tại dữ liệu, dừng triển khai
và kiểm tra nguyên nhân.

### 5.5. Khởi tạo dữ liệu mẫu

Mở file:

src/02_seed_data.sql

Thực thi toàn bộ mã nguồn trên dt02_hotel.

Kết quả mong đợi:

- SEED DATA V0.1: SUCCESS.
- COMMIT.
- Tổng số bản ghi: 167.

Không chạy lại file seed khi dữ liệu mẫu
đã tồn tại trong cơ sở dữ liệu.

### 5.6. Kiểm tra sau triển khai

Thực thi lần lượt:

1. tests/test_04_seed_data.sql
2. tests/test_05_financial_summary.sql
3. tests/test_06_business_scenarios.sql
4. tests/test_07_business_details.sql

Đối với test_07, thực thi riêng từng
truy vấn Q01 đến Q05 để xem kết quả.

Nếu schema và dữ liệu mẫu đã được triển khai
thành công trước đó, chỉ cần thực hiện các
truy vấn kiểm tra sau triển khai.

## 6. Thống kê dữ liệu mẫu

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
| | **Tổng cộng** | **167** |

## 7. Phân bố dữ liệu nghiệp vụ

### 7.1. Trạng thái phòng

| Trạng thái | Ý nghĩa | Số lượng |
|---|---|---:|
| TRONG | Phòng trống | 14 |
| DANG_O | Phòng đang có khách | 5 |
| BAO_TRI | Phòng đang bảo trì | 1 |
| | Tổng cộng | 20 |

### 7.2. Trạng thái phiếu đặt

| Trạng thái | Ý nghĩa | Số lượng |
|---|---|---:|
| DA_DAT | Đã đặt, chưa nhận phòng | 5 |
| DA_NHAN | Đã nhận phòng | 5 |
| DA_TRA | Đã trả phòng | 15 |
| DA_HUY | Đã hủy đặt phòng | 5 |
| | Tổng cộng | 30 |

### 7.3. Dịch vụ

- Tổng số loại dịch vụ: 8.
- Tổng số lượt sử dụng dịch vụ: 25.
- Có 10 phiếu sử dụng nhiều loại dịch vụ.
- Có 5 phiếu đang lưu trú chưa sử dụng dịch vụ.

### 7.4. Thanh toán

- Tổng số bản ghi thanh toán: 20.
- Có 15 phiếu đã trả phòng.
- Có 5 phiếu thanh toán nhiều lần.
- Có 10 phiếu đã trả thanh toán một lần.
- Có 5 phiếu đã đặt nhưng chưa thanh toán.
- Các phiếu đã trả đều thanh toán đầy đủ.

### 7.5. Nhật ký trạng thái

- Tổng số bản ghi nhật ký: 40.
- Có 25 phiếu có lịch sử chuyển trạng thái.

Các luồng trạng thái được mô phỏng:

- DA_DAT -> DA_NHAN -> DA_TRA.
- DA_DAT -> DA_HUY.

## 8. Danh sách tình huống nghiệp vụ

| Mã | Tình huống | Số lượng |
|---|---|---:|
| NV01 | Đặt phòng thành công | 5 phiếu |
| NV02 | Khách đã nhận phòng | 5 phiếu |
| NV03 | Khách đã trả phòng | 15 phiếu |
| NV04 | Khách hủy đặt phòng | 5 phiếu |
| NV05 | Hai lịch đặt liền kề | 1 cặp |
| NV06 | Đặt lại phòng sau khi hủy | 5 cặp |
| NV07 | Sử dụng nhiều dịch vụ | 10 phiếu |
| NV08 | Đang ở, chưa sử dụng dịch vụ | 5 phiếu |
| NV09 | Thanh toán nhiều lần | 5 phiếu |
| NV10 | Đã đặt, chưa thanh toán | 5 phiếu |
| NV11 | Phòng đang bảo trì | 1 phòng |
| NV12 | Có nhật ký trạng thái | 25 phiếu |

Các tình huống trên đã được kiểm tra bằng
test_06_business_scenarios.sql.

Kết quả: 12/12 PASS, 0 FAIL.

## 9. Hướng dẫn khai thác dữ liệu mẫu

### 9.1. Tra cứu danh sách khách hàng

```sql
SELECT *
FROM public.khach_hang
ORDER BY ma_kh;
```

### 9.2. Tra cứu thông tin phòng

```sql
SELECT
    p.so_phong,
    lp.ten_loai,
    lp.suc_chua,
    lp.don_gia,
    p.trang_thai
FROM public.phong p
JOIN public.loai_phong lp
    ON p.ma_loai = lp.ma_loai
ORDER BY p.so_phong;
```

### 9.3. Tra cứu phiếu đặt theo trạng thái

```sql
SELECT
    ma_phieu,
    ghi_chu,
    ngay_nhan,
    ngay_tra,
    trang_thai
FROM public.phieu_dat
WHERE trang_thai = 'DA_DAT'
ORDER BY ngay_nhan;
```

Có thể thay DA_DAT bằng DA_NHAN,
DA_TRA hoặc DA_HUY để kiểm tra
các tình huống tương ứng.

### 9.4. Tra cứu phòng có thể đặt theo khoảng ngày

```sql
SELECT
    p.ma_phong,
    p.so_phong,
    lp.ten_loai,
    lp.suc_chua,
    lp.don_gia
FROM public.phong p
JOIN public.loai_phong lp
    ON p.ma_loai = lp.ma_loai
WHERE p.trang_thai <> 'BAO_TRI'
  AND NOT EXISTS (
      SELECT 1
      FROM public.phieu_dat pd
      WHERE pd.ma_phong = p.ma_phong
        AND pd.trang_thai <> 'DA_HUY'
        AND pd.ngay_nhan < CURRENT_DATE + 8
        AND pd.ngay_tra > CURRENT_DATE + 5
  )
ORDER BY p.so_phong;
```

Ví dụ trên tra cứu phòng theo khoảng thời gian
từ ngày hiện tại cộng 5 ngày đến cộng 8 ngày.

Kết quả phụ thuộc vào ngày thực thi và
lịch đặt thực tế trong cơ sở dữ liệu.

Đây là truy vấn minh họa, chưa thay thế
cho chức năng đặt phòng hoàn chỉnh.

### 9.5. Tra cứu dịch vụ theo phiếu đặt

```sql
SELECT
    pd.ghi_chu AS ma_du_lieu_mau,
    dv.ten_dv,
    sd.so_luong,
    sd.don_gia,
    sd.so_luong * sd.don_gia AS thanh_tien
FROM public.su_dung_dich_vu sd
JOIN public.phieu_dat pd
    ON sd.ma_phieu = pd.ma_phieu
JOIN public.dich_vu dv
    ON sd.ma_dv = dv.ma_dv
WHERE pd.ghi_chu = 'SEED-PD-01';
```

### 9.6. Tra cứu thanh toán theo phiếu

```sql
SELECT
    pd.ghi_chu AS ma_du_lieu_mau,
    tt.so_tien,
    tt.phuong_thuc,
    tt.thoi_gian_tt
FROM public.thanh_toan tt
JOIN public.phieu_dat pd
    ON tt.ma_phieu = pd.ma_phieu
WHERE pd.ghi_chu = 'SEED-PD-01'
ORDER BY tt.thoi_gian_tt;
```

### 9.7. Tra cứu lịch sử trạng thái

```sql
SELECT
    pd.ghi_chu AS ma_du_lieu_mau,
    nk.trang_thai_cu,
    nk.trang_thai_moi,
    nk.thoi_gian,
    nk.nguoi_thay_doi
FROM public.nhat_ky_trang_thai nk
JOIN public.phieu_dat pd
    ON nk.ma_phieu = pd.ma_phieu
WHERE pd.ghi_chu = 'SEED-PD-01'
ORDER BY nk.thoi_gian, nk.ma_nk;
```

### 9.8. Tổng hợp chi phí và công nợ

Sử dụng file:

tests/test_05_financial_summary.sql

File thực hiện tổng hợp:

- Số đêm lưu trú.
- Tiền phòng.
- Tiền dịch vụ.
- Tổng chi phí.
- Tổng số tiền đã thanh toán.
- Số tiền còn nợ.

Công thức đối với bộ dữ liệu mẫu:

Tiền phòng = Số đêm x Đơn giá phòng.

Tiền dịch vụ = Tổng (Số lượng x Đơn giá).

Tổng chi phí = Tiền phòng + Tiền dịch vụ.

Còn nợ = Tổng chi phí - Đã thanh toán.

## 10. Hướng dẫn sử dụng cho các module

| Module | Dữ liệu cần sử dụng | Tình huống |
|---|---|---|
| Quản lý khách hàng | khach_hang | NV01 |
| Quản lý phòng | phong, loai_phong | NV02, NV11 |
| Đặt phòng | phieu_dat, phong, khach_hang | NV01, NV05, NV06 |
| Nhận phòng | phieu_dat, phong | NV02 |
| Trả phòng | phieu_dat, phong, thanh_toan | NV03 |
| Hủy phòng | phieu_dat, nhat_ky_trang_thai | NV04 |
| Quản lý dịch vụ | dich_vu, su_dung_dich_vu | NV07, NV08 |
| Thanh toán | thanh_toan, phieu_dat | NV09, NV10 |
| Nhật ký trạng thái | nhat_ky_trang_thai | NV12 |
| Thống kê | phieu_dat, su_dung_dich_vu, thanh_toan | NV03, NV07, NV09 |

Các thành viên lựa chọn dữ liệu theo module
được phân công.

Không giả định khóa chính bắt đầu từ 1
hoặc liên tục giữa các bản ghi.

Nên tra cứu khóa chính thông qua số phòng,
CCCD hoặc mã nhận diện dữ liệu mẫu.

Các mã SEED-PD-xx nằm trong thuộc tính ghi_chu
và chỉ dùng để nhận diện dữ liệu kiểm thử,
không phải khóa chính của bảng phieu_dat.

## 11. Kết quả kiểm thử và nghiệm thu

### 11.1. Kiểm thử cấu trúc và ràng buộc

| Nội dung | Kết quả |
|---|---|
| Kiểm thử cấu trúc | 7/7 đạt |
| Kiểm thử ràng buộc | 10/10 PASS |

### 11.2. Kiểm thử dữ liệu mẫu

| Nhóm | Kết quả |
|---|---|
| A - Toàn vẹn dữ liệu | 3/3 PASS |
| B - Phòng và sức chứa | 4/4 PASS |
| C - Lịch đặt và lưu trú | 4/4 PASS |
| D - Sử dụng dịch vụ | 3/3 PASS |
| E - Chi phí và thanh toán | 3/3 PASS |
| F - Nhật ký trạng thái | 3/3 PASS |
| Tổng cộng | 20/20 PASS |

### 11.3. Kiểm thử thanh toán

- Số phiếu đã trả phòng: 15.
- Số phiếu thanh toán đầy đủ: 15.
- Số phiếu còn nợ: 0.
- Kết quả: 15/15 PASS.

### 11.4. Kiểm thử nghiệp vụ

- Tổng số tình huống: 12.
- PASS: 12.
- FAIL: 0.

### 11.5. Kiểm tra chi tiết

| Truy vấn | Kết quả |
|---|---|
| Q01 - Lịch đặt liền kề | 1 cặp |
| Q02 - Đặt lại sau khi hủy | 5 cặp |
| Q03 - Sử dụng nhiều dịch vụ | 10 phiếu |
| Q04 - Thanh toán nhiều lần | 5 phiếu |
| Q05 - Nhật ký SEED-PD-01 | 2 bản ghi |

### 11.6. Minh chứng kiểm thử

Các ảnh minh chứng được lưu trong
thư mục screenshots.

**Kết quả triển khai dữ liệu mẫu:**

![Seed data](../screenshots/04_01_seed_success.png)

**Thống kê số lượng bản ghi:**

![Seed summary](../screenshots/04_02_seed_summary.png)

**Kiểm thử tính nhất quán:**

![Consistency test](../screenshots/04_03_consistency_test.png)

**Kiểm thử thanh toán:**

![Financial summary](../screenshots/04_04_financial_summary.png)

**Kiểm thử tình huống nghiệp vụ:**

![Business scenarios](../screenshots/04_05_business_scenarios.png)

Các minh chứng chi tiết bổ sung:

- 04_06_adjacent_booking.png
- 04_07_rebooking.png
- 04_08_multiple_services.png
- 04_09_multiple_payments.png
- 04_10_status_history.png

## 12. Xử lý lỗi thường gặp

| Hiện tượng | Hướng xử lý |
|---|---|
| Database không tồn tại | Kiểm tra kết nối và tạo database |
| Relation does not exist | Kiểm tra schema và file khởi tạo |
| Duplicate key | Kiểm tra dữ liệu đã tồn tại |
| Foreign key violation | Kiểm tra dữ liệu được tham chiếu |
| Check constraint violation | Kiểm tra giá trị thuộc tính |
| Exclusion constraint violation | Kiểm tra lịch đặt chồng chéo |
| Transaction is aborted | Thực hiện ROLLBACK và kiểm tra lỗi gốc |
| Số lượng bản ghi không đúng | Kiểm tra trạng thái triển khai |
| Kiểm thử trả về FAIL | Xác định bản ghi vi phạm và nguyên nhân |

Không vô hiệu hóa ràng buộc hoặc thay đổi
kết quả mong đợi để ép kiểm thử thành PASS.

Không tự ý xóa dữ liệu để xử lý lỗi.

## 13. Quy định sử dụng và bảo trì

### 13.1. Bảo vệ cấu trúc

- Sử dụng schema v0.2 làm phiên bản cơ sở.
- Không tự ý đổi tên bảng hoặc thuộc tính.
- Không tự ý xóa khóa chính, khóa ngoại,
  chỉ mục hoặc ràng buộc.
- Mọi thay đổi phải được thống nhất trong nhóm.

### 13.2. Bảo vệ dữ liệu mẫu

- Giữ bộ dữ liệu mẫu v0.1 làm mốc đối chiếu.
- Không chạy lại seed trên CSDL đã có dữ liệu.
- Không tự ý DELETE hoặc TRUNCATE toàn bộ bảng.
- Không sử dụng dữ liệu khách hàng thật.
- Ưu tiên sử dụng CSDL kiểm thử riêng.

### 13.3. Kiểm thử chức năng

Đối với các thao tác thử nghiệm có thay đổi
dữ liệu và hỗ trợ giao dịch, có thể sử dụng:

```sql
BEGIN;

-- Thuc hien cac thao tac kiem thu.

ROLLBACK;
```

Cần kiểm tra lại trạng thái dữ liệu sau thử nghiệm.

ROLLBACK không hoàn tác giá trị đã cấp
từ sequence hoặc identity.

Các thử nghiệm có COMMIT nội bộ hoặc tác động
ngoài giao dịch cần được thực hiện trên
môi trường kiểm thử riêng.

### 13.4. Phạm vi đã kiểm chứng

Bộ dữ liệu mẫu đã đạt các kiểm thử về:

- Cấu trúc và ràng buộc cơ sở dữ liệu.
- Số lượng và tính nhất quán dữ liệu.
- Chi phí và thanh toán.
- Độ bao phủ tình huống nghiệp vụ.

Chưa kết luận về:

- Tính đúng đắn của toàn bộ function và procedure.
- Cơ chế tự động xử lý nghiệp vụ bằng trigger.
- Phân quyền và bảo mật toàn hệ thống.
- Hiệu năng trên dữ liệu quy mô lớn.
- Xử lý giao dịch đồng thời.
- Tích hợp với ứng dụng hoàn chỉnh.

Các nội dung này cần được kiểm thử
ở những giai đoạn triển khai tiếp theo.

## 14. Kết luận và lịch sử phiên bản

Bộ dữ liệu mẫu v0.1 tương thích với schema v0.2,
gồm 167 bản ghi thuộc 8 bảng.

Dữ liệu đã đạt 20/20 kiểm thử tính nhất quán,
12/12 kiểm thử độ bao phủ nghiệp vụ và
15/15 kiểm tra thanh toán của phiếu đã trả phòng.

Bộ dữ liệu đáp ứng mục tiêu hỗ trợ triển khai
và kiểm thử các module nghiệp vụ của đề tài DT02.

| Phiên bản | Nội dung | Trạng thái |
|---|---|---|
| Schema v0.2 | Cấu trúc CSDL và ràng buộc | Đã nghiệm thu |
| Seed data v0.1 | 167 bản ghi dữ liệu mẫu | Đã kiểm thử |
| Tài liệu v0.1 | Hướng dẫn triển khai và sử dụng | Chờ nghiệm thu giai đoạn 4 |

Việc nghiệm thu và đóng gói sản phẩm bàn giao
được thực hiện ở bước 4.8.

---

**KẾT THÚC TÀI LIỆU**
