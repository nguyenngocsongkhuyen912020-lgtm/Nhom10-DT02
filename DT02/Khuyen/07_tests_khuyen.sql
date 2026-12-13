-- =====================================================================
-- DT02 - TEST phan cua Khuyen (dan vao 07_tests.sql). Chay SAU 05_functions.sql va 03_queries_views.sql
-- Chay TUNG DOAN (boi den roi F5). pgAdmin chi hien bang ket qua cua
-- cau lenh CUOI trong doan boi den, nen chia nho nhu duoi day.
-- =====================================================================

-- ---------------------------------------------------------------------
-- DOAN 1: dung du lieu thu trong giao dich (se ROLLBACK o DOAN 4)
-- Boi den tu BEGIN toi het cau SELECT Ca 1 roi F5.
-- ---------------------------------------------------------------------
BEGIN;

INSERT INTO khach_hang (ho_ten, cccd, so_dien_thoai)
VALUES ('Test Khuyen', '999999999999', '0900000000');

INSERT INTO loai_phong (ten_loai, suc_chua, don_gia)
VALUES ('TEST_LOAI', 2, 500000);

INSERT INTO phong (so_phong, ma_loai, tang)
VALUES ('T999', (SELECT ma_loai FROM loai_phong WHERE ten_loai = 'TEST_LOAI'), 9);

-- 3 dem (10/01/2027 -> 13/01/2027) x 500000
INSERT INTO phieu_dat (ma_kh, ma_phong, ngay_nhan, ngay_tra, don_gia_phong)
VALUES (
    (SELECT ma_kh    FROM khach_hang WHERE cccd = '999999999999'),
    (SELECT ma_phong FROM phong      WHERE so_phong = 'T999'),
    DATE '2027-01-10', DATE '2027-01-13', 500000);

-- Ca 1 (hop le): mong doi tinh_tay = ket_qua_ham = 1500000.00
SELECT pd.ma_phieu,
       (pd.ngay_tra - pd.ngay_nhan) * pd.don_gia_phong AS tinh_tay,
       fn_tinh_tien_phong(pd.ma_phieu)                 AS ket_qua_ham
  FROM phieu_dat pd
 WHERE pd.ma_phong = (SELECT ma_phong FROM phong WHERE so_phong = 'T999');

-- ---------------------------------------------------------------------
-- DOAN 2: Ca 2 (vi pham) - ma phieu khong ton tai
-- Boi den khoi DO roi F5, xem tab Messages. Mong doi: DUNG ... [R15]
-- ---------------------------------------------------------------------
DO $$
BEGIN
    PERFORM fn_tinh_tien_phong(-1);
    RAISE NOTICE 'SAI: khong co loi';
EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE '[R15]%' THEN
        RAISE NOTICE 'DUNG: bi tu choi voi thong bao: %', SQLERRM;
    ELSE
        RAISE NOTICE 'SAI: loi khac du kien: %', SQLERRM;
    END IF;
END $$;

-- ---------------------------------------------------------------------
-- DOAN 3: ham khop voi cach tinh tay tren toan bo du lieu mau
-- Mong doi: so_phieu_lech = 0
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS so_phieu_lech
  FROM phieu_dat
 WHERE fn_tinh_tien_phong(ma_phieu) <> (ngay_tra - ngay_nhan) * don_gia_phong;

-- ---------------------------------------------------------------------
-- DOAN 4: don dep. BAT BUOC chay, ke ca khi o tren co loi.
-- ---------------------------------------------------------------------
ROLLBACK;

-- ---------------------------------------------------------------------
-- DOAN 5: xem view (du lieu mau cua An: 30 phieu)
-- ---------------------------------------------------------------------
SELECT * FROM v_phieu_dat_chi_tiet ORDER BY ma_phieu LIMIT 10;
SELECT * FROM mv_doanh_thu_thang  ORDER BY thang, ma_loai;

-- Lam moi materialized view
REFRESH MATERIALIZED VIEW CONCURRENTLY mv_doanh_thu_thang;
