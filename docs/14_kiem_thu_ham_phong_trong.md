# KIỂM THỬ HÀM LIỆT KÊ PHÒNG TRỐNG

## 1. Mục đích

Kiểm thử hàm `fn_liet_ke_phong_trong` nhằm xác nhận hàm tìm phòng trống
theo khoảng ngày yêu cầu và xử lý các trường hợp đầu vào không hợp lệ.

## 2. Môi trường kiểm thử

-   Hệ quản trị cơ sở dữ liệu: PostgreSQL 18
-   Cơ sở dữ liệu kiểm thử: `dt02_hotel`
-   Hàm được kiểm thử: `fn_liet_ke_phong_trong`
-   File kiểm thử: `tests/test_10_available_rooms_fn.sql`

## 3. Kết quả kiểm thử

Các kết quả dưới đây được ghi nhận từ bảng kết quả chạy file kiểm thử
trong pgAdmin.

  --------------------------------------------------------------------------
  Mã ca          Tình huống     Kết quả mong   Kết quả thực   Đánh giá
                 kiểm thử       đợi            tế             
  -------------- -------------- -------------- -------------- --------------
  TC01           Khoảng ngày    24 phòng       24 phòng       PASS
                 trống hoàn                                   
                 toàn (loại                                   
                 phòng 505 đang                               
                 `BAO_TRI`)                                   

  TC02           Khoảng ngày có 4 phòng        4 phòng        PASS
                 20 phòng                                     
                 `DA_DAT`, chỉ                                
                 còn 4 phòng                                  
                 phù hợp                                      

  TC03           Khoảng ngày    24 phòng       24 phòng       PASS
                 liền kề theo                                 
                 quy tắc R6,                                  
                 không tính là                                
                 trùng lịch                                   

  TC04           Vi phạm R1:    Báo lỗi \[R1\] Báo lỗi \[R1\] PASS
                 ngày trả bằng                                
                 ngày nhận                                    

  TC05           Vi phạm R4: số Báo lỗi \[R4\] Báo lỗi \[R4\] PASS
                 khách bằng 0                                 
  --------------------------------------------------------------------------

## 4. Nhận xét

-   TC01 cho thấy hàm trả về đúng số phòng trong khoảng ngày không có
    lịch đặt chặn.
-   TC02 cho thấy hàm loại trừ các phòng đã có phiếu đặt trong khoảng
    thời gian kiểm tra.
-   TC03 cho thấy hai khoảng lưu trú liền kề được xử lý theo quy tắc R6,
    không bị xem là trùng lịch.
-   TC04 cho thấy hàm phát hiện trường hợp ngày trả không lớn hơn ngày
    nhận và phát sinh lỗi \[R1\].
-   TC05 cho thấy hàm phát hiện số khách không hợp lệ và phát sinh lỗi
    \[R4\].

## 5. Kết luận

Cả **5/5 ca kiểm thử đều PASS** theo kết quả thực tế ghi nhận trong
pgAdmin. Các ca kiểm thử bao gồm trường hợp tìm phòng, loại trừ phòng đã
đặt, xử lý khoảng ngày liền kề và kiểm tra dữ liệu đầu vào không hợp lệ.

## 6. Minh chứng

![Kết quả kiểm thử hàm fn_liet_ke_phong_trong](../tests/screenshots/test_10_available_rooms_result.png)
