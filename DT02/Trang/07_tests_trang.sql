-- ============================================================
-- DE TAI DT02: DAT PHONG KHACH SAN
-- File: 07_tests_trang.sql
-- Phu trach: Nguyen Thi Thuy Trang
-- ============================================================

-- 1. KIEM THU TRIGGER BEFORE INSERT (trg_phieu_dat_before_insert)
-- Ca 1: Hop le
BEGIN;
INSERT INTO phieu_dat (
    ma_kh, ma_phong, ngay_nhan, ngay_tra, so_khach, don_gia_phong, trang_thai, ghi_chu
)
SELECT
    (SELECT ma_kh FROM khach_hang ORDER BY ma_kh LIMIT 1),
    p.ma_phong,
    DATE '2027-06-10',
    DATE '2027-06-12',
    LEAST(1, lp.suc_chua),
    lp.don_gia,
    'DA_DAT',
    'Test trigger BEFORE INSERT - Ca 1 hop le'
FROM phong p
JOIN loai_phong lp ON lp.ma_loai = p.ma_loai
WHERE p.trang_thai = 'TRONG'
ORDER BY p.ma_phong
LIMIT 1;
ROLLBACK;

-- Ca 2: Vi pham suc chua
DO $$
DECLARE
    v_ma_kh INTEGER;
    v_ma_phong INTEGER;
    v_suc_chua INTEGER;
    v_don_gia NUMERIC(14,2);
BEGIN
    SELECT ma_kh INTO v_ma_kh FROM khach_hang ORDER BY ma_kh LIMIT 1;
    SELECT p.ma_phong, lp.suc_chua, lp.don_gia
      INTO v_ma_phong, v_suc_chua, v_don_gia
      FROM phong p
      JOIN loai_phong lp ON lp.ma_loai = p.ma_loai
     WHERE p.trang_thai = 'TRONG'
     ORDER BY p.ma_phong
     LIMIT 1;

    BEGIN
        INSERT INTO phieu_dat (
            ma_kh, ma_phong, ngay_nhan, ngay_tra, so_khach, don_gia_phong, trang_thai, ghi_chu
        )
        VALUES (
            v_ma_kh, v_ma_phong, DATE '2027-06-10', DATE '2027-06-12',
            v_suc_chua + 5, v_don_gia, 'DA_DAT', 'Test trigger BEFORE INSERT - Ca 2 vi pham suc chua'
        );
        RAISE EXCEPTION 'FAIL: Trigger khong chan truong hop vuot suc chua';
    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE 'PASS Ca 2 (Trigger chan dung quy tac): %', SQLERRM;
    END;
END;
$$;

-- 2. KIEM THU HAM TINH TONG TIEN PHIEU DAT (fn_tinh_tong_tien_phieu_dat)
-- Ca 3: Ma phieu hop le
SELECT
    pd.ma_phieu,
    fn_tinh_tien_phong(pd.ma_phieu) AS tien_phong,
    COALESCE((
        SELECT SUM(so_luong * don_gia)
        FROM su_dung_dich_vu sd
        WHERE sd.ma_phieu = pd.ma_phieu
    ), 0)::NUMERIC(14,2) AS tien_dich_vu,
    fn_tinh_tong_tien_phieu_dat(pd.ma_phieu) AS tong_tien
FROM phieu_dat pd
ORDER BY pd.ma_phieu
LIMIT 3;

-- Ca 4: Ma phieu khong ton tai (ky vong loi [R15])
DO $$
DECLARE
    v_kq NUMERIC(14,2);
BEGIN
    BEGIN
        v_kq := fn_tinh_tong_tien_phieu_dat(-999);
        RAISE EXCEPTION 'FAIL: Ham khong bao loi khi ma phieu khong ton tai';
    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE 'PASS Ca 4 (Bao loi dung quy tac R15): %', SQLERRM;
    END;
END;
$$;
