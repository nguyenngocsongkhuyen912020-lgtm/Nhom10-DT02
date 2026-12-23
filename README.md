# Nhom10-DT02
# DT02 - Hệ thống Đặt phòng Khách sạn (PostgreSQL 18)

Nhóm 10 (`Nhom10-DT02-main`) - Môn Hệ quản trị cơ sở dữ liệu.

## Cấu trúc thư mục chính
- `DT02/src/01_schema.sql`: Tạo bảng, khóa, chỉ mục và ràng buộc.
- `DT02/src/02_seed_data.sql`: Dữ liệu mẫu (yêu cầu kết nối database `dt02_hotel`).
- `DT02/src/05_functions.sql`: Các hàm tính toán / nghiệp vụ (vd: `fn_liet_ke_phong_trong`, `fn_tinh_tien_phong`, `fn_tinh_tong_tien_phieu_dat`).
- `DT02/src/03_queries_views.sql`: 6 truy vấn nghiệp vụ, `VIEW` (`v_phieu_dat_chi_tiet`) và `MATERIALIZED VIEW` (`mv_doanh_thu_thang`).
- `DT02/src/04_procedures.sql`: Thủ tục lưu trữ (`sp_dat_phong`, `sp_nhan_phong`, `sp_tra_phong`).
- `DT02/src/06_triggers.sql`: Trigger kiểm tra và ghi nhật ký trạng thái.
- `DT02/src/07_tests.sql`: Bộ kiểm thử tích hợp `[1/6]` -> `[6/6]` (chạy trong `BEGIN ... ROLLBACK`).
- `DT02/tests/`: Các file kiểm thử tách lẻ theo từng module (`test_01_*.sql` -> `test_10_*.sql`).

## Thứ tự khởi tạo & chạy kiểm thử (Windows PowerShell)

Dùng `psql.exe` đi kèm pgAdmin 4 (PostgreSQL 18):

```powershell
$psql   = "C:\Program Files\PostgreSQL\18\pgAdmin 4\runtime\psql.exe"
$db     = "dt02_hotel"
$srcDir = "D:\HQTCSDL\Nhom10-DT02-main\DT02\src"

& $psql -U postgres -d postgres -P pager=off -c "DROP DATABASE IF EXISTS $db;" -c "CREATE DATABASE $db;"

foreach ($f in @(
  "01_schema.sql",
  "02_seed_data.sql",
  "05_functions.sql",
  "03_queries_views.sql",
  "04_procedures.sql",
  "06_triggers.sql",
  "07_tests.sql"
)) {
  $path = Join-Path $srcDir$f
  Write-Host "Running $path ..."
  & $psql -U postgres -d $db -P pager=off -v ON_ERROR_STOP=1 -f$path
}
