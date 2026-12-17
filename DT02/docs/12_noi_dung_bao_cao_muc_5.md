# 5. XÂY DỰNG THỦ TỤC ĐẶT PHÒNG VÀ XỬ LÝ TRÙNG LỊCH

## 5.1. Phát biểu bài toán

Trong hệ thống quản lý đặt phòng khách sạn, một phòng có thể được nhiều khách hàng đăng ký sử dụng tại những khoảng thời gian khác nhau. Tuy nhiên, hệ thống không được phép tồn tại hai phiếu đặt phòng còn hiệu lực có khoảng thời gian lưu trú giao nhau trên cùng một phòng.

Nếu không kiểm soát chặt chẽ quá trình đặt phòng, hệ thống có thể phát sinh tình trạng đặt phòng trùng lịch, đặc biệt khi nhiều khách hàng thực hiện đặt phòng đồng thời.

Để giải quyết vấn đề này, nhóm xây dựng thủ tục `sp_dat_phong` bằng ngôn ngữ PL/pgSQL trên hệ quản trị cơ sở dữ liệu PostgreSQL.

Thủ tục có các mục tiêu:

- Kiểm tra tính hợp lệ của thông tin đặt phòng.
- Kiểm tra sự tồn tại của khách hàng và phòng.
- Kiểm tra trạng thái và sức chứa của phòng.
- Phát hiện và từ chối các trường hợp đặt phòng trùng lịch.
- Kiểm soát quá trình đặt phòng đồng thời.
- Trả về mã phiếu đặt khi giao dịch thành công.

## 5.2. Các quy tắc nghiệp vụ

Thủ tục đặt phòng được xây dựng dựa trên bảy quy tắc nghiệp vụ sau:

| Mã | Quy tắc nghiệp vụ |
|---|---|
| R1 | Ngày nhận và ngày trả phải hợp lệ, ngày trả phải lớn hơn ngày nhận. |
| R2 | Khách hàng và phòng phải tồn tại trong cơ sở dữ liệu. |
| R3 | Không được đặt phòng đang trong trạng thái bảo trì. |
| R4 | Số lượng khách phải lớn hơn 0 và không vượt quá sức chứa của phòng. |
| R5 | Không được đặt phòng nếu khoảng thời gian lưu trú giao nhau với phiếu đặt còn hiệu lực trên cùng một phòng. |
| R6 | Cho phép hai khoảng thời gian lưu trú liền kề nhau. |
| R7 | Phiếu đặt đã hủy không được tính khi kiểm tra trùng lịch. |

Các quy tắc R1 đến R4 đảm bảo tính hợp lệ của dữ liệu đầu vào. Các quy tắc R5 đến R7 đảm bảo tính nhất quán về lịch sử dụng phòng.

## 5.3. Thuật toán kiểm tra trùng lịch

### 5.3.1. Biểu diễn khoảng thời gian lưu trú

Hệ thống sử dụng khoảng thời gian nửa mở:

[Ngày nhận, Ngày trả)

Theo quy ước này, ngày nhận được tính vào thời gian lưu trú, trong khi ngày trả không được tính.

Ví dụ, khách hàng nhận phòng ngày 10/12/2026 và trả phòng ngày 15/12/2026 sẽ lưu trú trong 5 đêm.

Khách hàng tiếp theo có thể nhận phòng vào ngày 15/12/2026 mà không xảy ra trùng lịch.

### 5.3.2. Điều kiện giao nhau giữa hai khoảng thời gian

Gọi:

- a: Ngày nhận của phiếu đặt mới.
- b: Ngày trả của phiếu đặt mới.
- c: Ngày nhận của phiếu đặt hiện có.
- d: Ngày trả của phiếu đặt hiện có.

Hai khoảng thời gian giao nhau khi và chỉ khi:

**a < d AND b > c**

Điều kiện này phát hiện các trường hợp lồng nhau, chồm đầu, chồm cuối, trùng khít và bao trùm.

Nếu một khoảng kết thúc đúng thời điểm khoảng còn lại bắt đầu thì hai khoảng không giao nhau.

### 5.3.3. Áp dụng vào cơ sở dữ liệu

Điều kiện kiểm tra trùng lịch được biểu diễn bằng truy vấn SQL minh họa:

```sql
SELECT 1
FROM public.phieu_dat AS pd
WHERE pd.ma_phong = p_ma_phong
  AND pd.trang_thai <> 'DA_HUY'
  AND p_ngay_nhan < pd.ngay_tra
  AND p_ngay_tra > pd.ngay_nhan;
```

Trong đó:

- Điều kiện mã phòng đảm bảo chỉ kiểm tra các phiếu thuộc cùng một phòng.
- Điều kiện trạng thái loại bỏ những phiếu đặt đã hủy.
- Hai điều kiện so sánh ngày xác định sự giao nhau giữa các khoảng lưu trú.

Nếu tồn tại bản ghi thỏa mãn các điều kiện trên, thủ tục phải từ chối yêu cầu đặt phòng theo quy tắc R5.

## 5.4. Xây dựng thủ tục đặt phòng

### 5.4.1. Thông tin thủ tục

- Tên thủ tục: `sp_dat_phong`.
- Phiên bản: v0.1.
- Ngôn ngữ: PL/pgSQL.
- Hệ quản trị cơ sở dữ liệu: PostgreSQL 18.6.
- Tệp mã nguồn: `src/04_procedures.sql`.

### 5.4.2. Tham số của thủ tục

| Tham số | Kiểu dữ liệu | Chế độ | Ý nghĩa |
|---|---|---|---|
| Mã khách hàng | INTEGER | IN | Xác định khách hàng đặt phòng. |
| Mã phòng | INTEGER | IN | Xác định phòng cần đặt. |
| Ngày nhận | DATE | IN | Ngày bắt đầu lưu trú. |
| Ngày trả | DATE | IN | Ngày kết thúc lưu trú. |
| Mã phiếu đặt | INTEGER | OUT | Trả về mã phiếu được tạo. |
| Số khách | INTEGER | IN | Số lượng khách, mặc định là 1. |

### 5.4.3. Quy trình xử lý

Thủ tục thực hiện các nhóm thao tác chính:

1. Tiếp nhận thông tin đặt phòng.
2. Kiểm tra tính hợp lệ của ngày nhận và ngày trả.
3. Kiểm tra sự tồn tại của khách hàng và phòng.
4. Khóa dòng dữ liệu của phòng cần đặt.
5. Kiểm tra trạng thái và sức chứa của phòng.
6. Kiểm tra sự giao nhau với các phiếu đặt hiện có.
7. Xác định đơn giá phòng tại thời điểm đặt.
8. Tạo phiếu đặt với trạng thái `DA_DAT`.
9. Trả về mã phiếu đặt vừa được tạo.

Khi phát hiện vi phạm quy tắc nghiệp vụ, thủ tục sử dụng `RAISE EXCEPTION` để thông báo lỗi và từ chối yêu cầu đặt phòng.

### 5.4.4. Xử lý ngoại lệ

Các thông báo lỗi được phân loại theo mã quy tắc nghiệp vụ, giúp xác định nguyên nhân yêu cầu đặt phòng không thành công.

| Mã lỗi nghiệp vụ | Nguyên nhân |
|---|---|
| R1 | Khoảng thời gian lưu trú không hợp lệ. |
| R2 | Khách hàng hoặc phòng không tồn tại. |
| R3 | Phòng đang bảo trì. |
| R4 | Số lượng khách không hợp lệ. |
| R5 | Khoảng thời gian đặt phòng bị trùng. |

Việc xử lý ngoại lệ giúp ứng dụng gọi thủ tục có thể nhận biết nguyên nhân lỗi và thông báo phù hợp cho người sử dụng.

## 5.5. Xử lý đặt phòng đồng thời

### 5.5.1. Vấn đề tranh chấp dữ liệu

Giả sử hai khách hàng đồng thời yêu cầu đặt cùng một phòng trong hai khoảng thời gian giao nhau.

Nếu cả hai giao dịch cùng kiểm tra lịch đặt phòng trước khi một trong hai giao dịch ghi dữ liệu, cả hai có thể nhận được kết quả phòng chưa được đặt.

Điều này tạo ra nguy cơ vi phạm quy tắc nghiệp vụ R5 nếu không có cơ chế bảo vệ phù hợp.

### 5.5.2. Giải pháp khóa dòng

Thủ tục sử dụng cơ chế khóa dòng của PostgreSQL thông qua câu lệnh `SELECT ... FOR UPDATE`.

Câu lệnh minh họa:

```sql
SELECT ma_phong
FROM public.phong
WHERE ma_phong = p_ma_phong
FOR UPDATE;
```

Khi giao dịch thứ nhất giữ khóa trên dòng dữ liệu của phòng, giao dịch thứ hai muốn lấy khóa xung đột trên cùng dòng phải chờ.

Khóa được giải phóng khi giao dịch giữ khóa kết thúc bằng `COMMIT` hoặc `ROLLBACK`.

Sau khi lấy được khóa, giao dịch thứ hai tiếp tục kiểm tra lịch đặt phòng.

Ở mức cô lập READ COMMITTED, nếu giao dịch thứ nhất đã COMMIT và tạo phiếu đặt giao nhau, truy vấn kiểm tra lịch tiếp theo của giao dịch thứ hai sẽ phát hiện phiếu đặt đó và từ chối yêu cầu.

Nếu giao dịch thứ nhất ROLLBACK, giao dịch thứ hai có thể đặt phòng thành công khi không còn điều kiện nghiệp vụ nào bị vi phạm.

### 5.5.3. Ràng buộc EXCLUDE

Ngoài cơ chế khóa dòng trong thủ tục, schema v0.2 sử dụng ràng buộc EXCLUDE để ngăn chặn các khoảng thời gian đặt phòng giao nhau thuộc phạm vi áp dụng của ràng buộc.

Ràng buộc sử dụng:

- Phép so sánh bằng đối với mã phòng.
- Kiểu khoảng thời gian `daterange`.
- Toán tử kiểm tra giao nhau `&&`.
- Quy ước khoảng nửa mở `[)`.

EXCLUDE đóng vai trò là lớp bảo vệ bổ sung tại cấp cơ sở dữ liệu, kể cả đối với những thao tác ghi dữ liệu không đi qua thủ tục đặt phòng.

Nhóm đã kiểm thử cơ chế khóa dòng trong môi trường có và không có EXCLUDE nhằm đánh giá riêng khả năng xử lý đồng thời của thủ tục.

Việc giữ ràng buộc EXCLUDE trong phiên bản tích hợp cuối cùng đang chờ ý kiến của giảng viên.

## 5.6. Kiểm thử thủ tục đặt phòng

### 5.6.1. Phương pháp kiểm thử

Bộ kiểm thử được xây dựng bằng SQL và PL/pgSQL.

- Tệp kiểm thử: `tests/test_08_booking_procedure.sql`.
- Phiên bản bộ kiểm thử: v0.2.
- Tổng số ca kiểm thử: 24.

Mỗi ca kiểm thử thực hiện gọi thủ tục với một tập tham số xác định, sau đó so sánh kết quả thực tế với kết quả mong đợi.

Đối với ca đặt phòng thành công, bộ kiểm thử xác minh mã phiếu trả về và các thông tin được lưu trong cơ sở dữ liệu.

Đối với ca không hợp lệ, bộ kiểm thử xác minh thông báo lỗi tương ứng với quy tắc nghiệp vụ.

Các thay đổi dữ liệu phục vụ kiểm thử được hoàn tác để bảo toàn dữ liệu mẫu.

Bộ kiểm thử v0.2 được thiết kế tương ứng với dữ liệu mẫu hiện tại, sử dụng mã khách hàng 7, 8 và mã phòng 5 có sức chứa 2 khách.

Khi triển khai trên bộ dữ liệu khác, cần kiểm tra và điều chỉnh các mã dữ liệu đầu vào tương ứng.

Sau khi ghi nhận kết quả, người kiểm thử cần thực hiện lệnh ROLLBACK riêng để hoàn tác giao dịch kiểm thử.
Việc hoàn tác không đảm bảo khôi phục giá trị sequence đã phát sinh trong quá trình tạo mã phiếu.

### 5.6.2. Bảng kiểm thử trùng lịch

| Ca | Tình huống | Mã kiểm thử | Mong đợi | Thực tế | Đánh giá |
|---|---|---|---|---|---|
| 1 | Khoảng mới nằm trong khoảng cũ | TC03 | Từ chối | Từ chối | PASS |
| 2 | Chồm đầu | TC04 | Từ chối | Từ chối | PASS |
| 3 | Chồm cuối | TC05 | Từ chối | Từ chối | PASS |
| 4 | Trùng khít | TC06 | Từ chối | Từ chối | PASS |
| 5 | Bao trùm khoảng cũ | TC07 | Từ chối | Từ chối | PASS |
| 6 | Trùng đúng đêm cuối | TC23 | Từ chối | Từ chối | PASS |
| 7 | Liền kề sau | TC12 | Chấp nhận | Chấp nhận | PASS |
| 8 | Liền kề trước | TC11 | Chấp nhận | Chấp nhận | PASS |
| 9 | Không giao nhau | TC10 | Chấp nhận | Chấp nhận | PASS |
| 10 | Phiếu cũ đã hủy | TC13 | Chấp nhận | Chấp nhận | PASS |
| 11 | Khác phòng, cùng khoảng ngày | TC24 | Chấp nhận | Chấp nhận | PASS |

Bộ kiểm thử bao phủ đầy đủ 11 tình huống trùng lịch do nhóm thống nhất.

Các ca trong bảng được đối chiếu theo loại tình huống nghiệp vụ. Dữ liệu ngày và mã phòng thực tế được thiết lập trong bộ kiểm thử, không nhất thiết trùng với dữ liệu minh họa ban đầu.

### 5.6.3. Tổng hợp kết quả

| Nội dung | Số lượng |
|---|---:|
| Tổng số ca kiểm thử | 24 |
| Số ca đạt | 24 |
| Số ca lỗi | 0 |
| Tỷ lệ đạt | 100% |
| Tình huống trùng lịch được bao phủ | 11/11 |

Kết quả kiểm thử nội bộ cho thấy thủ tục đáp ứng toàn bộ các tình huống đã xây dựng.

## 5.7. Kiểm thử đặt phòng đồng thời

### 5.7.1. Môi trường kiểm thử

- Hệ quản trị: PostgreSQL 18.6.
- Công cụ: pgAdmin 4.
- Database kiểm thử: `dt02_hotel_concurrency_test`.
- Số phiên kết nối: 2.
- Mức cô lập giao dịch: READ COMMITTED.

Hai phiên kết nối độc lập được sử dụng để mô phỏng hai giao dịch đặt cùng một phòng trong các khoảng thời gian giao nhau.

### 5.7.2. Các kịch bản kiểm thử

| Mã | Điều kiện | Phiên A | Kết quả phiên B | Đánh giá |
|---|---|---|---|---|
| CC01 | Có EXCLUDE | COMMIT | Chờ khóa, sau đó bị từ chối theo R5 | PASS |
| CC02 | Không có EXCLUDE | COMMIT | Chờ khóa, sau đó bị từ chối theo R5 | PASS |
| CC03 | Không có EXCLUDE | ROLLBACK | Chờ khóa, sau đó đặt phòng thành công | PASS |

### 5.7.3. Phân tích kết quả

Trong kịch bản CC01, hệ thống ngăn chặn được việc đặt phòng trùng lịch khi có cả cơ chế khóa dòng và ràng buộc EXCLUDE.

Trong kịch bản CC02, mặc dù ràng buộc EXCLUDE đã được loại bỏ trong database kiểm thử, phiên B vẫn phải chờ phiên A giải phóng khóa và bị từ chối khi phát hiện lịch đặt giao nhau.

Kết quả này chứng minh cơ chế khóa dòng trong thủ tục có khả năng ngăn chặn tình trạng đặt phòng trùng lịch giữa hai giao dịch gọi thủ tục trong điều kiện kiểm thử.

Trong kịch bản CC03, khi phiên A hoàn tác giao dịch, phiên B tiếp tục thực hiện và đặt phòng thành công.

Kết quả tổng hợp: 3/3 kịch bản kiểm thử đồng thời đạt yêu cầu.

Việc kiểm thử được thực hiện trên database riêng nhằm không ảnh hưởng đến database chính.

## 5.8. Đánh giá kết quả và hạn chế

### 5.8.1. Kết quả đạt được

- Xây dựng thành công thủ tục đặt phòng bằng PL/pgSQL.
- Áp dụng các quy tắc nghiệp vụ R1 đến R7.
- Phát hiện và từ chối các trường hợp đặt phòng giao nhau đã kiểm thử.
- Cho phép đặt phòng liền kề và đặt lại khoảng thời gian của phiếu đã hủy.
- Sử dụng cơ chế khóa dòng để kiểm soát giao dịch đồng thời.
- Đạt 24/24 ca kiểm thử thủ tục.
- Bao phủ 11/11 tình huống kiểm thử trùng lịch do nhóm yêu cầu.
- Đạt 3/3 kịch bản kiểm thử đồng thời.
- Bảo toàn dữ liệu mẫu sau quá trình kiểm thử.

### 5.8.2. Hạn chế

- Kiểm thử đồng thời hiện được thực hiện với hai phiên kết nối.
- Chưa đánh giá hiệu năng khi số lượng giao dịch đồng thời tăng cao.
- Kết quả kiểm thử đồng thời được xác nhận tại mức cô lập READ COMMITTED.
- Cơ chế khóa dòng trong thủ tục không tự bảo vệ mọi thao tác ghi trực tiếp bỏ qua thủ tục.
- Cần tiếp tục kiểm thử độc lập và kiểm thử tích hợp với các chức năng khác của hệ thống.

### 5.8.3. Kết luận

Thủ tục `sp_dat_phong` đã đáp ứng các yêu cầu nghiệp vụ đặt phòng trong phạm vi kiểm thử nội bộ.

Việc kết hợp kiểm tra khoảng thời gian lưu trú, xử lý ngoại lệ, quản lý giao dịch và khóa dòng giúp nâng cao tính nhất quán của cơ sở dữ liệu.

Kết quả thực nghiệm cho thấy giải pháp có khả năng ngăn chặn tình trạng đặt phòng trùng lịch trong các kịch bản tuần tự và đồng thời đã kiểm thử.

Thủ tục và bộ kiểm thử đủ điều kiện bàn giao để nhóm tiếp tục kiểm thử độc lập và tích hợp hệ thống.

**Trả lời câu hỏi trọng tâm của đề tài**

Để ngăn chặn tình trạng đặt phòng trùng lịch, hệ thống biểu diễn thời gian lưu trú dưới dạng khoảng nửa mở `[ngày nhận, ngày trả)` và kiểm tra sự giao nhau giữa các phiếu đặt chưa bị hủy thuộc cùng một phòng.

Hai khoảng thời gian được xác định là giao nhau khi ngày nhận mới nhỏ hơn ngày trả cũ và ngày trả mới lớn hơn ngày nhận cũ.

Đối với trường hợp đặt phòng đồng thời, thủ tục sử dụng `SELECT ... FOR UPDATE OF p` để khóa dòng phòng trước khi kiểm tra lịch. Tại mức cô lập READ COMMITTED, giao dịch thứ hai phải chờ giao dịch thứ nhất kết thúc, sau đó tiếp tục kiểm tra lịch dựa trên dữ liệu đã được cập nhật.

Kết quả 24/24 ca kiểm thử thủ tục và 3/3 kịch bản kiểm thử đồng thời cho thấy giải pháp đáp ứng yêu cầu chống trùng lịch trong phạm vi thực nghiệm. Ràng buộc EXCLUDE được sử dụng như một lớp bảo vệ bổ sung tại cấp cơ sở dữ liệu.

Trong trường hợp không sử dụng EXCLUDE, các thao tác làm thay đổi lịch đặt phòng cần tuân thủ cùng một cơ chế khóa và kiểm tra lịch để duy trì tính nhất quán.