-- ============================================================
-- DE TAI DT02: DAT PHONG KHACH SAN
-- File: 05_functions.sql
-- Tac gia: Gia Bao
-- PostgreSQL 18
-- ============================================================


-- Tac gia: Gia Bao
CREATE OR REPLACE FUNCTION public.fn_liet_ke_phong_trong(
    p_ngay_nhan DATE,
    p_ngay_tra  DATE,
    p_so_khach  INTEGER DEFAULT 1,
    p_ma_loai   INTEGER DEFAULT NULL
)
RETURNS TABLE (
    ma_phong   INTEGER,
    so_phong   VARCHAR(10),
    ten_loai   VARCHAR(100),
    tang       INTEGER,
    suc_chua   INTEGER,
    don_gia    NUMERIC(14,2),
    trang_thai VARCHAR(20)
)
LANGUAGE plpgsql
STABLE
AS $$
BEGIN
    -- Kiem tra quy tac R1: ngay tra phai sau ngay nhan
    IF p_ngay_nhan IS NULL OR p_ngay_tra IS NULL OR p_ngay_tra <= p_ngay_nhan THEN
        RAISE EXCEPTION '[R1] Ngay tra phai sau ngay nhan va khong duoc de trong.';
    END IF;

    -- Kiem tra quy tac R4: so khach phai lon hon 0
    IF p_so_khach IS NULL OR p_so_khach <= 0 THEN
        RAISE EXCEPTION '[R4] So khach phai lon hon 0.';
    END IF;

    -- Tra ve cac phong khong bao tri, du suc chua va khong trung lich
    RETURN QUERY
    SELECT
        p.ma_phong,
        p.so_phong,
        lp.ten_loai,
        p.tang,
        lp.suc_chua,
        lp.don_gia,
        p.trang_thai
    FROM phong p
    JOIN loai_phong lp ON lp.ma_loai = p.ma_loai
    WHERE p.trang_thai <> 'BAO_TRI'
      AND lp.suc_chua >= p_so_khach
      AND (p_ma_loai IS NULL OR p.ma_loai = p_ma_loai)
      AND NOT EXISTS (
          SELECT 1
          FROM phieu_dat pd
          WHERE pd.ma_phong = p.ma_phong
            AND pd.trang_thai <> 'DA_HUY'
            AND p_ngay_nhan < pd.ngay_tra
            AND p_ngay_tra > pd.ngay_nhan
      )
    ORDER BY p.so_phong;
END;
$$;
