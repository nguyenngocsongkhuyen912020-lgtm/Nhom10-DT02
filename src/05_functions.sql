-- ============================================================
-- DE TAI DT02: DAT PHONG KHACH SAN
-- File: 05_functions.sql
-- PostgreSQL 18
-- Chay sau 01_schema.sql va 02_data.sql.
-- Tac gia tung ham ghi ngay tren lenh CREATE tuong ung.
-- Thu tu: fn_tinh_tien_phong dat truoc fn_tinh_tong_tien_phieu_dat
-- vi ham tong tien goi lai ham tinh tien phong.
-- ============================================================

-- ------------------------------------------------------------
-- 1. Liet ke phong trong theo khoang ngay
-- ------------------------------------------------------------
-- Tac gia: Nguyen Hong Gia Bao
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

-- ------------------------------------------------------------
-- 2. Tinh tien phong cua mot phieu dat
-- ------------------------------------------------------------
-- STABLE vi ham doc bang phieu_dat, khong ghi du lieu.
-- Tac gia: Nguyen Ngoc Song Khuyen
CREATE OR REPLACE FUNCTION public.fn_tinh_tien_phong(p_ma_phieu INTEGER)
RETURNS NUMERIC(14,2)
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_so_dem  INTEGER;
    v_don_gia NUMERIC(14,2);
BEGIN
    IF p_ma_phieu IS NULL THEN
        RAISE EXCEPTION '[R15] Ma phieu khong duoc de trong.';
    END IF;

    SELECT pd.ngay_tra - pd.ngay_nhan, pd.don_gia_phong
      INTO v_so_dem, v_don_gia
      FROM public.phieu_dat AS pd
     WHERE pd.ma_phieu = p_ma_phieu;

    IF NOT FOUND THEN
        RAISE EXCEPTION '[R15] Phieu dat % khong ton tai.', p_ma_phieu;
    END IF;

    RETURN v_so_dem * v_don_gia;
END;
$$;

COMMENT ON FUNCTION public.fn_tinh_tien_phong(INTEGER) IS
    'Tien phong cua mot phieu dat = (ngay_tra - ngay_nhan) * don_gia_phong';

-- ------------------------------------------------------------
-- 3. Tinh tong tien cua mot phieu dat (tien phong + dich vu)
-- ------------------------------------------------------------
-- Tac gia: Nguyen Thi Thuy Trang
CREATE OR REPLACE FUNCTION fn_tinh_tong_tien_phieu_dat(p_ma_phieu INTEGER)
RETURNS NUMERIC(14,2)
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_tien_phong NUMERIC(14,2);
    v_tien_dich_vu NUMERIC(14,2);
BEGIN
    -- Kiem tra ma phieu hop le
    IF p_ma_phieu IS NULL OR NOT EXISTS (
        SELECT 1 FROM phieu_dat WHERE ma_phieu = p_ma_phieu
    ) THEN
        RAISE EXCEPTION '[R15] Ma phieu dat % khong ton tai.', p_ma_phieu;
    END IF;

    -- Goi ham tinh tien phong cua Khuyen (khong viet lai cong thuc)
    v_tien_phong := fn_tinh_tien_phong(p_ma_phieu);

    -- Tinh tong tien dich vu phat sinh theo ma_phieu (neu chua co thi bang 0)
    SELECT COALESCE(SUM(so_luong * don_gia), 0)::NUMERIC(14,2)
      INTO v_tien_dich_vu
      FROM su_dung_dich_vu
     WHERE ma_phieu = p_ma_phieu;

    RETURN (v_tien_phong + v_tien_dich_vu)::NUMERIC(14,2);
END;
$$;
