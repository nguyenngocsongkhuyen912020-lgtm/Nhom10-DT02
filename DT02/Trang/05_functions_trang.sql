-- ============================================================
-- DE TAI DT02: DAT PHONG KHACH SAN
-- File: 05_functions_trang.sql
-- Phu trach: Nguyen Thi Thuy Trang
-- ============================================================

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
