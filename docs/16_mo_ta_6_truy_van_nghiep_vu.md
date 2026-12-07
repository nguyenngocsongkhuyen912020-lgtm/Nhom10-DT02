# 12. Mô tả 6 truy vấn nghiệp vụ

**Đề tài:** Đặt phòng khách sạn  
**Người thực hiện:** Gia Bảo  
**Cơ sở dữ liệu kiểm thử:** `dt02_hotel`  
**Tệp SQL:** `src/03_queries_views.sql`

Tài liệu này mô tả mục đích, kỹ thuật SQL và kết quả thực tế của 6 truy vấn nghiệp vụ do Gia Bảo thực hiện.

---

## Câu 1. Danh sách phiếu đã nhận phòng và đã đặt trước

**Mục đích:** Liệt kê các phiếu đặt có trạng thái `DA_NHAN` hoặc `DA_DAT`, kèm thông tin khách hàng, phòng, loại phòng, ngày nhận, ngày trả, số đêm và tiền phòng dự kiến.

**Kỹ thuật SQL sử dụng:**
- `JOIN` kết nối 4 bảng: `phieu_dat`, `khach_hang`, `phong` và `loai_phong`.
- Phép trừ ngày để tính số đêm lưu trú.
- `ORDER BY` sắp xếp theo ngày nhận và số phòng.

**Kết quả kiểm thử:** Truy vấn chạy thành công và trả về 40 dòng, gồm 10 phiếu `DA_NHAN` và 30 phiếu `DA_DAT`.

**Ý nghĩa:** Giúp nhân viên theo dõi các lượt khách đang lưu trú và các lượt khách đã đặt phòng trước, đồng thời xem nhanh thông tin phòng và tiền phòng dự kiến.

---

## Câu 2. Thống kê doanh thu tiền phòng theo loại phòng

**Mục đích:** Thống kê số lượt đặt, tổng số đêm và doanh thu tiền phòng theo từng loại phòng. Chỉ tính các phiếu có trạng thái `DA_TRA` và chỉ hiển thị loại phòng có doanh thu từ 60.000.000 đồng trở lên.

**Kỹ thuật SQL sử dụng:**
- `JOIN` kết nối bảng loại phòng, phòng và phiếu đặt.
- `GROUP BY` nhóm dữ liệu theo loại phòng.
- `COUNT` đếm số lượt đặt.
- `SUM` tính tổng số đêm và doanh thu.
- `HAVING` lọc nhóm theo điều kiện doanh thu.

**Kết quả kiểm thử:**

| Loại phòng | Số lượt đặt | Tổng số đêm | Doanh thu tiền phòng |
|---|---:|---:|---:|
| Deluxe | 80 | 240 | 204.000.000 đồng |
| Superior | 40 | 120 | 78.000.000 đồng |

Các loại phòng không đạt ngưỡng doanh thu 60.000.000 đồng không xuất hiện trong kết quả.

**Ý nghĩa:** Giúp khách sạn so sánh doanh thu tiền phòng giữa các loại phòng và xác định loại phòng có đóng góp doanh thu cao.

---

## Câu 3. Tìm khách hàng có tổng tiền phòng cao hơn mức trung bình

**Mục đích:** Tìm khách hàng có tổng tiền phòng từ các phiếu `DA_TRA` cao hơn mức chi tiêu tiền phòng trung bình của toàn bộ khách hàng. Khách chưa từng lưu trú được tính tổng tiền bằng 0 khi xác định mức trung bình.

**Kỹ thuật SQL sử dụng:**
- `JOIN` kết nối khách hàng với phiếu đặt.
- `GROUP BY` nhóm theo khách hàng.
- `SUM` tính tổng tiền phòng của từng khách hàng.
- Truy vấn con (`Subquery`) tính mức chi tiêu trung bình.
- `LEFT JOIN` và `COALESCE` đưa khách chưa từng lưu trú vào phép tính trung bình với giá trị 0.
- `HAVING` lọc khách hàng có tổng tiền cao hơn mức trung bình.

**Kết quả kiểm thử:** Truy vấn chạy thành công và trả về 20 khách hàng. Trong kết quả, các khách hàng có tổng tiền phòng cao nhất đạt 10.950.000 đồng; các dòng tiếp theo có mức 10.350.000 đồng và 9.750.000 đồng.

**Ý nghĩa:** Giúp khách sạn xác định nhóm khách hàng có mức chi tiêu tiền phòng cao hơn trung bình để phục vụ hoạt động chăm sóc khách hàng.

---

## Câu 4. Liệt kê phòng không bảo trì và không bị đặt trong khoảng thời gian xét

**Mục đích:** Tìm các phòng không ở trạng thái `BAO_TRI` và không có phiếu đặt hợp lệ trùng với khoảng thời gian từ `CURRENT_DATE + 20` đến `CURRENT_DATE + 23`.

**Kỹ thuật SQL sử dụng:**
- `EXCEPT` lấy danh sách phòng không bảo trì rồi loại đi các phòng có phiếu đặt hợp lệ bị trùng thời gian.
- Điều kiện so sánh ngày để kiểm tra hai khoảng thời gian có giao nhau hay không.
- Các trạng thái được xem là chiếm lịch trong truy vấn: `DA_DAT`, `DA_NHAN`, `DA_TRA`.

**Kết quả kiểm thử:** Truy vấn chạy thành công và trả về 4 phòng: `501`, `502`, `503`, `504`.

**Ý nghĩa:** Giúp xác định các phòng có thể được xem xét để nhận đặt phòng trong khoảng thời gian cần kiểm tra.

---

## Câu 5. Đối chiếu tiền phòng, tiền dịch vụ và thanh toán

**Mục đích:** Đối chiếu tổng hóa đơn (tiền phòng cộng tiền dịch vụ) với tổng số tiền đã thanh toán, từ đó tính số tiền còn thiếu của từng phiếu `DA_TRA`.

**Kỹ thuật SQL sử dụng:**
- Hai CTE (`WITH`): `tien_dich_vu` tổng hợp tiền dịch vụ theo phiếu và `tien_thanh_toan` tổng hợp tiền đã thanh toán theo phiếu.
- `SUM` tính tổng tiền dịch vụ và tổng thanh toán.
- `LEFT JOIN` ghép dữ liệu tổng hợp với phiếu đặt.
- `COALESCE` thay giá trị NULL bằng 0 khi phiếu không có khoản dịch vụ hoặc thanh toán.

**Kết quả kiểm thử:** Truy vấn chạy thành công và trả về 160 phiếu `DA_TRA`. Trong kết quả kiểm thử, cả 160 phiếu đều có `con_thieu = 0`.

**Ý nghĩa:** Giúp đối chiếu doanh thu phải thu với số tiền khách đã thanh toán và nhận biết các phiếu còn công nợ.

---

## Câu 6. Top 5 dịch vụ có doanh thu cao nhất

**Mục đích:** Thống kê và lấy 5 dịch vụ có doanh thu cao nhất dựa trên dữ liệu sử dụng dịch vụ.

**Kỹ thuật SQL sử dụng:**
- CTE (`WITH`) tạo bảng thống kê dịch vụ.
- `JOIN` kết nối `dich_vu` với `su_dung_dich_vu`.
- `GROUP BY` nhóm theo từng dịch vụ.
- `COUNT` đếm lượt sử dụng.
- `SUM` tính tổng số lượng và doanh thu.
- `ORDER BY ... DESC` sắp xếp doanh thu giảm dần.
- `LIMIT 5` lấy 5 dịch vụ đứng đầu.

**Kết quả kiểm thử:**

| Thứ hạng | Dịch vụ | Lượt sử dụng | Tổng số lượng | Doanh thu |
|---:|---|---:|---:|---:|
| 1 | Thuê phòng họp | 13 | 22 | 11.000.000 đồng |
| 2 | Spa | 12 | 21 | 7.350.000 đồng |
| 3 | Trang trí phòng | 11 | 18 | 7.200.000 đồng |
| 4 | Giường phụ | 11 | 20 | 6.000.000 đồng |
| 5 | Đưa đón sân bay | 12 | 21 | 5.250.000 đồng |

**Ý nghĩa:** Giúp khách sạn nhận biết các dịch vụ tạo doanh thu cao để theo dõi và lập kế hoạch kinh doanh.

---

## Tổng kết

Cả 6 truy vấn nghiệp vụ đã được thực thi trên cơ sở dữ liệu `dt02_hotel` và đều trả về kết quả. Các kỹ thuật SQL được sử dụng gồm `JOIN`, truy vấn lồng (`Subquery`), `GROUP BY`, `HAVING`, phép toán tập hợp `EXCEPT` và biểu thức bảng chung `CTE (WITH)`.
