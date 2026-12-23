# DT02 – Hệ thống quản lý đặt phòng khách sạn

**Nhóm 10 · Học phần Hệ quản trị cơ sở dữ liệu · PostgreSQL 18**

Hệ thống quản lý đặt phòng, nhận phòng, sử dụng dịch vụ, trả phòng và đối chiếu thanh toán. Khi hai lễ tân cùng đặt một phòng cho các đêm trùng nhau, hệ thống chỉ cho phép một giao dịch xác nhận thành công.

## Chạy nhanh bằng pgAdmin 4

1. Kết nối PostgreSQL 18. Nhấp phải **Databases → Create → Database**, tạo cơ sở dữ liệu trống tên `dt02_hotel`. Nếu tên này đã có dữ liệu, chọn tên mới.
2. Nhấp phải cơ sở dữ liệu vừa tạo, chọn **Query Tool**. Dùng tài khoản có quyền tạo bảng và cài extension `btree_gist`.
3. Bật **Auto-commit**. Chọn **Open File**, mở lần lượt từng file trong thư mục [src](src/) ở gốc dự án theo bảng dưới đây. Bỏ chọn mọi đoạn văn bản rồi nhấn **F5** để chạy trọn file. Kiểm tra **Messages** trước khi mở file kế tiếp.
4. Sau file 07, kiểm tra đủ sáu phần từ `[1/6]` đến `[6/6]`. Nếu chỉ muốn kiểm thử lại trên bộ dữ liệu vừa tạo, chạy lại file 07. Chạy lại file 02 trên dữ liệu đã nạp có thể gây lỗi trùng khóa.

| Thứ tự | File | Chức năng |
|---|---|---|
| 01 | [01_schema.sql](src/01_schema.sql) | Tạo 8 bảng, khóa, chỉ mục và ràng buộc chống trùng lịch bằng GiST. |
| 02 | [02_data.sql](src/02_data.sql) | Nạp 1.109 bản ghi mẫu. Các ngày được tính theo ngày chạy script. |
| 03 | [03_queries_views.sql](src/03_queries_views.sql) | Chạy 6 truy vấn và tạo `v_phieu_dat_chi_tiet`, `mv_doanh_thu_thang`. |
| 04 | [04_procedures.sql](src/04_procedures.sql) | Tạo `sp_dat_phong`, `sp_nhan_phong`, `sp_tra_phong`. |
| 05 | [05_functions.sql](src/05_functions.sql) | Tạo `fn_liet_ke_phong_trong`, `fn_tinh_tien_phong`, `fn_tinh_tong_tien_phieu_dat`. |
| 06 | [06_triggers.sql](src/06_triggers.sql) | Kiểm tra phiếu mới, ghi nhật ký thay đổi trạng thái và chặn xóa phiếu đã nhận hoặc đã trả. |
| 07 | [07_tests.sql](src/07_tests.sql) | Kiểm thử tích hợp trong giao dịch `BEGIN … ROLLBACK`. |

### Kiểm tra dữ liệu sau khi nạp

Chạy truy vấn sau trong Query Tool. Kết quả theo thứ tự các cột là **40, 4, 25, 220, 20, 240, 210, 350**.

```sql
SELECT
    (SELECT COUNT(*) FROM public.khach_hang)         AS khach_hang,
    (SELECT COUNT(*) FROM public.loai_phong)         AS loai_phong,
    (SELECT COUNT(*) FROM public.phong)              AS phong,
    (SELECT COUNT(*) FROM public.phieu_dat)          AS phieu_dat,
    (SELECT COUNT(*) FROM public.dich_vu)            AS dich_vu,
    (SELECT COUNT(*) FROM public.su_dung_dich_vu)    AS su_dung_dich_vu,
    (SELECT COUNT(*) FROM public.thanh_toan)         AS thanh_toan,
    (SELECT COUNT(*) FROM public.nhat_ky_trang_thai) AS nhat_ky;
```

Trong 220 phiếu đặt có 160 phiếu đã trả, 10 phiếu đã nhận, 30 phiếu đã đặt và 20 phiếu đã hủy. Có 210 dòng thanh toán vì 110 phiếu thanh toán một lần và 50 phiếu thanh toán hai lần.

## Chạy bằng PowerShell trên Windows

Đây là cách khởi tạo thay thế cho pgAdmin. Mở PowerShell tại thư mục chứa `README.md` và `src`. Kiểm tra đường dẫn tới `psql.exe` và chọn tên cơ sở dữ liệu mới. Đoạn lệnh dừng nếu cơ sở dữ liệu đã tồn tại hoặc một file chạy lỗi.

```powershell
$psql = "C:\Program Files\PostgreSQL\18\bin\psql.exe"
$db = "dt02_hotel"
$srcDir = Join-Path (Get-Location) "src"
$files = @(
    "01_schema.sql",
    "02_data.sql",
    "03_queries_views.sql",
    "04_procedures.sql",
    "05_functions.sql",
    "06_triggers.sql",
    "07_tests.sql"
)

if (!(Test-Path -LiteralPath $psql)) { throw "Kiểm tra đường dẫn psql.exe." }
foreach ($f in $files) {
    $path = Join-Path $srcDir $f
    if (!(Test-Path -LiteralPath $path)) { throw "Thiếu file $path" }
}

& $psql -X -U postgres -d postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE $db;"
if ($LASTEXITCODE -ne 0) { throw "Không tạo được cơ sở dữ liệu mới. Kiểm tra tên và quyền." }

foreach ($f in $files) {
    $path = Join-Path $srcDir $f
    Write-Host "Đang chạy $f"
    & $psql -X -U postgres -d $db -P pager=off -v ON_ERROR_STOP=1 -f $path
    if ($LASTEXITCODE -ne 0) { throw "Dừng tại $f. Xem thông báo lỗi đầu tiên." }
}
```

## Kiểm thử và phân công

Bảng dưới đây ghi kết quả chạy [07_tests.sql](src/07_tests.sql) trên cơ sở dữ liệu mới. Cột cuối là thứ tự trình bày trong bản 14 slide.

| Phần | Thành viên | Kết quả tích hợp | Slide |
|---|---|---|---|
| 1/6 | Quách Hoàng Thu An | Đặt phòng và xử lý lịch trùng đạt 24/24 ca. | 1–4 |
| 2/6 | Nguyễn Hồng Gia Bảo | Truy vấn và hàm tìm phòng trống đạt 11/11 ca. | 5–6 |
| 3/6 | Nguyễn Ngọc Song Khuyên | Tính tiền phòng, xử lý mã sai và truy vấn hai view đều đạt. | 9–10 |
| 4/6 | Lê Thị Mỹ Châu | Từ chối mã không tồn tại, nhận phòng hợp lệ và ghi nhật ký R13. | 7–8 |
| 5/6 | Nguyễn Thuý Hằng | Trả phòng đạt 5/5 ca, gồm 4 trường hợp bị từ chối đúng và 1 trường hợp thành công. | 11–12 |
| 6/6 | Nguyễn Thị Thùy Trang | Kiểm tra thêm phiếu và hàm tổng tiền đạt 4/4 ca. | 13–14 |

Các bộ kiểm thử riêng có phạm vi khác nhau. Không cộng số ca của chúng vào kết quả tích hợp.

- [Đặt phòng](tests/test_08_booking_procedure.sql) đạt 24/24 ca.
- [Nhận phòng và nhật ký](DT02/tests/test_09_checkin_trigger.sql) đạt 6/6 ca.
- [Hàm tìm phòng trống](tests/test_10_available_rooms_fn.sql) đạt 5/5 ca. [Bộ mở rộng](tests/test_11_queries_and_fn_bao.sql) kiểm tra cả truy vấn và hàm.
- [Tài liệu kiểm thử bổ sung](docs/09_kiem_thu_bo_sung.md) và ảnh minh chứng trong [DT02/tests/screenshots](DT02/tests/screenshots/) và [tests/screenshots](tests/screenshots/).

### Đặt phòng đồng thời

Khoảng lưu trú `[ngày nhận, ngày trả)` không tính đêm của ngày trả. Khách ở từ ngày 10 đến 15 thì khách khác có thể nhận từ ngày 15. Phiếu `DA_HUY` không giữ chỗ.

Thủ tục `sp_dat_phong` khóa dòng phòng bằng `SELECT … FOR UPDATE` trước khi kiểm tra lịch. Ràng buộc `EXCLUDE USING gist` bảo vệ cả trường hợp ghi trực tiếp vào bảng.

Dùng hai kết nối pgAdmin độc lập theo [hướng dẫn kiểm thử đồng thời](docs/08_kiem_thu_dong_thoi.md). Chỉ thực hiện các bước thay đổi ràng buộc trên bản sao kiểm thử.

| Ca | Thao tác của phiên A | Kết quả của phiên B |
|---|---|---|
| CC01 | Đặt phòng 201 và thực hiện `COMMIT`. | Chờ khóa, sau đó bị từ chối theo R5 do trùng lịch. |
| CC02 | Thực hiện `COMMIT` trên bản sao đã bỏ EXCLUDE. | Khi cả hai phiên gọi thủ tục ở mức READ COMMITTED, B vẫn phát hiện lịch trùng. |
| CC03 | Hoàn tác bằng `ROLLBACK`. | Sau khi khóa được giải phóng, B đặt được phòng. |

## Phục hồi từ bản sao lưu

Tạo cơ sở dữ liệu trống khác, ví dụ `dt02_restore`. Trong pgAdmin, nhấp phải cơ sở dữ liệu đó, chọn **Restore**, chọn định dạng **Custom or tar** và file [csdl_nhom10.backup](csdl_nhom10.backup), rồi nhấn **Restore**. Kiểm tra nhật ký tiến trình và chạy truy vấn đếm ở trên. Không nạp lại file 01–06 lên bản vừa phục hồi.

Kết quả đối chiếu trong báo cáo cho 160 phiếu đã trả gồm 336.000.000 đồng tiền phòng và 68.390.000 đồng dịch vụ. Tổng phải thu và tổng đã thu đều bằng **404.390.000 đồng**.

**Điểm cần sửa trong dữ liệu mẫu.** Bản sao lưu có phiếu 25 của phòng 101 ghi ngày đặt 31/07/2026 sau ngày nhận 29/07/2026. Khi nạp lại từ mã SQL, ngày cụ thể thay đổi theo `CURRENT_DATE`. Dùng truy vấn sau để kiểm tra trước khi tạo bản sao lưu mới.

```sql
SELECT ma_phieu, ma_phong, ngay_dat, ngay_nhan
FROM public.phieu_dat
WHERE ngay_dat::date > ngay_nhan;
```

## Xử lý lỗi thường gặp

| Thông báo | Cách xử lý |
|---|---|
| `25P02` – giao dịch đã bị hủy | Chạy riêng `ROLLBACK;` trong đúng tab đang lỗi. Xem lỗi đầu tiên trong Messages hoặc Query History và sửa nguyên nhân trước khi chạy lại. |
| `42883` – thiếu hàm tìm phòng trống | Kiểm tra đúng cơ sở dữ liệu, chạy trọn file 05 và xác nhận file 06 đã tạo trigger trước khi chạy lại 07. |
| `ROLLBACK` ở cuối file 07 | Đây là bước hoàn tác dữ liệu thử. Kiểm tra kết quả từng phần và các dòng FAIL, SKIP hoặc ERROR. Mã tự tăng có thể nhảy số sau khi hoàn tác. |
