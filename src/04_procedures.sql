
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



-- ============================================================
-- MODULE: THU TUC NHAN PHONG (SP_NHAN_PHONG)
-- Tac gia: Le Thi My Chau
-- PostgreSQL 18
-- ============================================================

-- Tac gia: Le Thi My Chau
CREATE OR REPLACE PROCEDURE public.sp_nhan_phong(
    IN p_ma_phieu INTEGER,
    IN p_ghi_chu TEXT DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_ma_phong INTEGER;
    v_ngay_nhan DATE;
    v_trang_thai_phieu VARCHAR(20);
    v_trang_thai_phong VARCHAR(20);
BEGIN
    -- Kiem tra ma phieu dau vao
    IF p_ma_phieu IS NULL THEN
        RAISE EXCEPTION 'R8: Ma phieu dat khong duoc de trong.';
    END IF;

    -- Khoa dong phieu dat de tranh 2 giao dich nhan phong cung luc
    SELECT
        ma_phong,
        ngay_nhan,
        trang_thai
    INTO
        v_ma_phong,
        v_ngay_nhan,
        v_trang_thai_phieu
    FROM public.phieu_dat
    WHERE ma_phieu = p_ma_phieu
    FOR UPDATE;

    -- R8: Phieu dat phai ton tai va dang o trang thai DA_DAT
    IF NOT FOUND THEN
        RAISE EXCEPTION 'R8: Phieu dat % khong ton tai.', p_ma_phieu;
    END IF;

    IF v_trang_thai_phieu = 'DA_NHAN' THEN
        RAISE EXCEPTION 'R8: Phieu dat % da duoc nhan phong truoc do.', p_ma_phieu;
    ELSIF v_trang_thai_phieu = 'DA_TRA' THEN
        RAISE EXCEPTION 'R8: Phieu dat % da hoan tat tra phong, khong the nhan lai.', p_ma_phieu;
    ELSIF v_trang_thai_phieu = 'DA_HUY' THEN
        RAISE EXCEPTION 'R8: Phieu dat % da bi huy, khong the nhan phong.', p_ma_phieu;
    END IF;

    -- R9: Khong nhan phong truoc ngay nhan du kien
    IF CURRENT_DATE < v_ngay_nhan THEN
        RAISE EXCEPTION 'R9: Chua den ngay nhan phong du kien (%). Hom nay la %.',
            v_ngay_nhan, CURRENT_DATE;
    END IF;

    -- Khoa dong phong va kiem tra phong co the tiep nhan khach (R8)
    SELECT trang_thai
    INTO v_trang_thai_phong
    FROM public.phong
    WHERE ma_phong = v_ma_phong
    FOR UPDATE;

    IF v_trang_thai_phong <> 'TRONG' THEN
        RAISE EXCEPTION 'R8: Phong % hien dang o trang thai %, chua san sang de nhan.',
            v_ma_phong, v_trang_thai_phong;
    END IF;

    -- Cap nhat trang thai phieu dat -> DA_NHAN va ghi nhan thoi_gian_nhan
    -- (Trigger trg_phieu_dat_after_update_log se tu dong ghi log vao nhat_ky_trang_thai theo R13)
    UPDATE public.phieu_dat
    SET
        trang_thai = 'DA_NHAN',
        thoi_gian_nhan = NOW(),
        ghi_chu = COALESCE(NULLIF(TRIM(p_ghi_chu), ''), ghi_chu)
    WHERE ma_phieu = p_ma_phieu;

    -- Cap nhat trang thai phong -> DANG_O
    UPDATE public.phong
    SET trang_thai = 'DANG_O'
    WHERE ma_phong = v_ma_phong;

    RAISE NOTICE 'Nhan phong thanh cong cho phieu dat % (Phong %).', p_ma_phieu, v_ma_phong;

EXCEPTION
    WHEN OTHERS THEN
        RAISE;
END;
$$;
-- ============================================================
-- END MODULE: SP_NHAN_PHONG
-- ============================================================



-- ============================================================
-- MODULE: THU TUC TRA PHONG (SP_TRA_PHONG)
-- Tac gia: Nguyen Thuy Hang
-- PostgreSQL 18
-- ============================================================

CREATE OR REPLACE PROCEDURE public.sp_tra_phong(
    IN p_ma_phieu INTEGER,
    OUT p_tong_tien NUMERIC(14,2)
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_ma_phong INTEGER;
    v_trang_thai VARCHAR(20);
BEGIN
    -- Mac dinh tong tien
    p_tong_tien := 0;

    -- Kiem tra ma phieu
    IF p_ma_phieu IS NULL THEN
        RAISE EXCEPTION
            '[R15] Ma phieu khong duoc de trong.';
    END IF;

    -- Lay thong tin phieu dat va khoa dong
    SELECT ma_phong, trang_thai
    INTO v_ma_phong, v_trang_thai
    FROM public.phieu_dat
    WHERE ma_phieu = p_ma_phieu
    FOR UPDATE;

    -- Kiem tra phieu co ton tai
    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Khong tim thay phieu dat co ma %.',
            p_ma_phieu;
    END IF;

    -- Chi cho phep tra phong khi phieu dang DA_NHAN
    IF v_trang_thai IS DISTINCT FROM 'DA_NHAN' THEN
        RAISE EXCEPTION
            'Khong the tra phong. Phieu % dang o trang thai %.',
            p_ma_phieu, v_trang_thai;
    END IF;

    -- Goi ham tinh tong tien cua Trang
    p_tong_tien :=
        public.fn_tinh_tong_tien_phieu_dat(p_ma_phieu);

    -- Cap nhat trang thai phieu dat
    UPDATE public.phieu_dat
    SET trang_thai = 'DA_TRA',
        thoi_gian_tra = CURRENT_TIMESTAMP
    WHERE ma_phieu = p_ma_phieu;

    -- Cap nhat trang thai phong
    UPDATE public.phong
    SET trang_thai = 'TRONG'
    WHERE ma_phong = v_ma_phong;

    RAISE NOTICE
        'Tra phong thanh cong! Ma phieu: %, Tong tien: %',
        p_ma_phieu, p_tong_tien;
END;
$$;

COMMENT ON PROCEDURE public.sp_tra_phong(INTEGER)
IS 'Thu tuc tra phong: kiem tra phieu DA_NHAN, tinh tong tien, cap nhat phieu DA_TRA va phong TRONG.';

-- ============================================================
-- END MODULE: SP_TRA_PHONG
-- ============================================================
