-- =====================================================================
-- DT02 - Phan cua Khuyen trong 05_functions.sql (dan vao file chung)
-- Chay sau 01_schema.sql va 02_data.sql. Ham nay duoc Trang (ham tong tien)
-- va Hang (thu tuc tra phong, gian tiep) dung lai, khong viet lai cong thuc.
-- Quy uoc: tien phong = so dem x don_gia_phong cua phieu_dat (R15),
--          so dem = ngay_tra - ngay_nhan (khoang [ngay_nhan, ngay_tra))
-- =====================================================================

-- ---------------------------------------------------------------------
-- HAM TINH TIEN PHONG
-- ---------------------------------------------------------------------
-- Tac gia: Nguyen Ngoc Song Khuyen
-- STABLE vi ham doc bang phieu_dat, khong ghi du lieu.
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

