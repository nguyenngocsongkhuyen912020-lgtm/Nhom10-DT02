-- ============================================================
-- DE TAI DT02: DAT PHONG KHACH SAN
-- File: 06_triggers.sql
-- Tong hop: Le Thi My Chau (Trang, Chau, Hang)
-- PostgreSQL 18
-- ============================================================

-- ============================================================
-- 1. TRIGGER BEFORE INSERT: KIEM TRA DU LIEU PHIEU DAT
-- ============================================================

-- Tac gia: Nguyen Thi Thuy Trang
CREATE OR REPLACE FUNCTION fn_phieu_dat_before_insert()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_trang_thai_phong VARCHAR(20);
    v_suc_chua INTEGER;
BEGIN
    -- Kiem tra ngay tra phai sau ngay nhan
    IF NEW.ngay_tra <= NEW.ngay_nhan THEN
        RAISE EXCEPTION '[R1] Ngay tra (%) phai lon hon ngay nhan (%).', NEW.ngay_tra, NEW.ngay_nhan;
    END IF;

    -- Kiem tra so khach phai lon hon 0
    IF NEW.so_khach IS NULL OR NEW.so_khach <= 0 THEN
        RAISE EXCEPTION '[R4] So khach (%) phai lon hon 0.', NEW.so_khach;
    END IF;

    -- Lay trang thai phong va suc chua loai phong
    SELECT p.trang_thai, lp.suc_chua
      INTO v_trang_thai_phong, v_suc_chua
      FROM phong p
      JOIN loai_phong lp
        ON lp.ma_loai = p.ma_loai
     WHERE p.ma_phong = NEW.ma_phong;

    IF NOT FOUND THEN
        RAISE EXCEPTION '[R_PHONG] Khong tim thay phong co ma %.', NEW.ma_phong;
    END IF;

    -- Khong cho dat neu phong dang bao tri
    IF v_trang_thai_phong = 'BAO_TRI' THEN
        RAISE EXCEPTION '[R_BAO_TRI] Phong ma % dang bao tri, khong the dat.', NEW.ma_phong;
    END IF;

    -- Khong cho dat neu so khach vuot qua suc chua loai phong
    IF NEW.so_khach > v_suc_chua THEN
        RAISE EXCEPTION '[R_SUC_CHUA] So khach (%) vuot qua suc chua (%).', NEW.so_khach, v_suc_chua;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_phieu_dat_before_insert ON public.phieu_dat;

-- Tac gia: Nguyen Thi Thuy Trang
CREATE TRIGGER trg_phieu_dat_before_insert
BEFORE INSERT ON public.phieu_dat
FOR EACH ROW
EXECUTE FUNCTION fn_phieu_dat_before_insert();


-- ============================================================
-- 2. TRIGGER AFTER UPDATE (R13): GHI NHAT KY THAY DOI TRANG THAI
-- ============================================================

-- Tac gia: Le Thi My Chau
CREATE OR REPLACE FUNCTION public.fn_log_trang_thai_phieu()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    -- R13: Chi ghi nhat ky khi trang thai phieu dat thuc su thay doi
    IF OLD.trang_thai IS DISTINCT FROM NEW.trang_thai THEN
        INSERT INTO public.nhat_ky_trang_thai (
            ma_phieu,
            trang_thai_cu,
            trang_thai_moi,
            thoi_gian,
            nguoi_thay_doi,
            ghi_chu
        )
        VALUES (
            NEW.ma_phieu,
            OLD.trang_thai,
            NEW.trang_thai,
            NOW(),
            CURRENT_USER,
            COALESCE(
                NEW.ghi_chu,
                'Chuyen trang thai tu ' || OLD.trang_thai || ' sang ' || NEW.trang_thai
            )
        );
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_phieu_dat_after_update_log ON public.phieu_dat;

-- Tac gia: Le Thi My Chau
CREATE TRIGGER trg_phieu_dat_after_update_log
AFTER UPDATE OF trang_thai ON public.phieu_dat
FOR EACH ROW
EXECUTE FUNCTION public.fn_log_trang_thai_phieu();


-- ============================================================
-- 3. TRIGGER BEFORE DELETE (R12): CHAN XOA PHIEU DA NHAN / DA TRA
-- ============================================================

-- Tac gia: Nguyen Thuy Hang
CREATE OR REPLACE FUNCTION public.fn_chan_xoa_phieu()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.trang_thai IN ('DA_NHAN', 'DA_TRA') THEN
        RAISE EXCEPTION
            '[R12] Khong the xoa phieu dat %. Trang thai hien tai: %',
            OLD.ma_phieu,
            OLD.trang_thai;
    END IF;

    RETURN OLD;
END;
$$;

DROP TRIGGER IF EXISTS trg_phieu_dat_before_delete ON public.phieu_dat;

-- Tac gia: Nguyen Thuy Hang
CREATE TRIGGER trg_phieu_dat_before_delete
BEFORE DELETE ON public.phieu_dat
FOR EACH ROW
EXECUTE FUNCTION public.fn_chan_xoa_phieu();