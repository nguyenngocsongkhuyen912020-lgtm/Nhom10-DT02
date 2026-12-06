
-- ============================================================
-- DE TAI DT02: DAT PHONG KHACH SAN
-- File: 04_procedures.sql
-- Module: Thu tuc dat phong
-- Tac gia: Quach Hoang Thu An
-- Phien ban: v0.1
-- PostgreSQL 18
-- ============================================================

CREATE OR REPLACE PROCEDURE public.sp_dat_phong(
    IN p_ma_kh INTEGER,
    IN p_ma_phong INTEGER,
    IN p_ngay_nhan DATE,
    IN p_ngay_tra DATE,
    OUT p_ma_phieu INTEGER,
    IN p_so_khach INTEGER DEFAULT 1
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_trang_thai VARCHAR(20);
    v_suc_chua INTEGER;
    v_don_gia NUMERIC(14,2);
    v_ma_phieu_trung INTEGER;

BEGIN
    p_ma_phieu := NULL;

    -- R1: Kiem tra khoang ngay
    IF p_ngay_nhan IS NULL
       OR p_ngay_tra IS NULL
       OR NOT isfinite(p_ngay_nhan)
       OR NOT isfinite(p_ngay_tra)
       OR p_ngay_tra <= p_ngay_nhan THEN

        RAISE EXCEPTION
            'R1: Ngay tra phai sau ngay nhan va ngay phai hop le.';
    END IF;

    -- R4: Kiem tra so khach
    IF p_so_khach IS NULL OR p_so_khach <= 0 THEN
        RAISE EXCEPTION
            'R4: So khach phai lon hon 0.';
    END IF;

    -- R2: Kiem tra khach hang
    IF NOT EXISTS (
        SELECT 1
        FROM public.khach_hang
        WHERE ma_kh = p_ma_kh
    ) THEN
        RAISE EXCEPTION
            'R2: Khach hang % khong ton tai.',
            p_ma_kh;
    END IF;

    -- R14: Khoa dong phong truoc khi kiem tra lich
    SELECT
        p.trang_thai,
        lp.suc_chua,
        lp.don_gia
    INTO
        v_trang_thai,
        v_suc_chua,
        v_don_gia
    FROM public.phong AS p
    JOIN public.loai_phong AS lp
        ON lp.ma_loai = p.ma_loai
    WHERE p.ma_phong = p_ma_phong
    FOR UPDATE OF p;

    -- R2: Kiem tra phong ton tai
    IF NOT FOUND THEN
        RAISE EXCEPTION
            'R2: Phong % khong ton tai.',
            p_ma_phong;
    END IF;

    -- R3: Khong dat phong dang bao tri
    IF v_trang_thai = 'BAO_TRI' THEN
        RAISE EXCEPTION
            'R3: Phong % dang bao tri.',
            p_ma_phong;
    END IF;

    -- R4: Kiem tra suc chua
    IF p_so_khach > v_suc_chua THEN
        RAISE EXCEPTION
            'R4: So khach (%) vuot suc chua phong (%).',
            p_so_khach,
            v_suc_chua;
    END IF;

    -- R5, R6, R7: Kiem tra trung lich
    -- Khoang luu tru: [ngay_nhan, ngay_tra)
    SELECT pd.ma_phieu
    INTO v_ma_phieu_trung
    FROM public.phieu_dat AS pd
    WHERE pd.ma_phong = p_ma_phong
      AND pd.trang_thai <> 'DA_HUY'
      AND p_ngay_nhan < pd.ngay_tra
      AND p_ngay_tra > pd.ngay_nhan
    ORDER BY pd.ma_phieu
    LIMIT 1;

    IF FOUND THEN
        RAISE EXCEPTION
            'R5: Phong % bi trung lich voi phieu dat %.',
            p_ma_phong,
            v_ma_phieu_trung;
    END IF;

    -- Tao phieu dat va luu don gia tai thoi diem dat
    INSERT INTO public.phieu_dat (
        ma_kh,
        ma_phong,
        ngay_nhan,
        ngay_tra,
        so_khach,
        don_gia_phong,
        trang_thai
    )
    VALUES (
        p_ma_kh,
        p_ma_phong,
        p_ngay_nhan,
        p_ngay_tra,
        p_so_khach,
        v_don_gia,
        'DA_DAT'
    )
    RETURNING ma_phieu INTO p_ma_phieu;

    RAISE NOTICE
        'Dat phong thanh cong. Ma phieu: %.',
        p_ma_phieu;

EXCEPTION
    WHEN exclusion_violation THEN
        RAISE EXCEPTION
            'R5: Phong % bi trung lich (rang buoc EXCLUDE).',
            p_ma_phong
            USING ERRCODE = '23P01';

    WHEN foreign_key_violation THEN
        RAISE EXCEPTION
            'R2: Du lieu tham chieu khong ton tai.'
            USING ERRCODE = '23503';

    WHEN OTHERS THEN
        RAISE;
END;
$$;

-- ============================================================
-- END MODULE: SP_DAT_PHONG
-- ============================================================
