-- ============================================================
-- DE TAI DT02: DAT PHONG KHACH SAN
-- File: 06_triggers.sql
-- Module: Trigger ghi nhat ky thay doi trang thai phieu dat (R13)
-- Tac gia: Le Thi My Chau
-- PostgreSQL 18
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

-- Tac gia: Le Thi My Chau
DROP TRIGGER IF EXISTS trg_phieu_dat_after_update_log ON public.phieu_dat;

CREATE TRIGGER trg_phieu_dat_after_update_log
AFTER UPDATE OF trang_thai ON public.phieu_dat
FOR EACH ROW
EXECUTE FUNCTION public.fn_log_trang_thai_phieu();

-- ============================================================
-- R12: CHAN XOA PHIEU DAT DA NHAN HOAC DA TRA
-- Tac gia: Nguyen Thuy Hang
-- ============================================================

CREATE OR REPLACE FUNCTION public.fn_chan_xoa_phieu()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.trang_thai IN ('DA_NHAN', 'DA_TRA') THEN
        RAISE EXCEPTION
            'Khong the xoa phieu dat %. Trang thai hien tai: %',
            OLD.ma_phieu,
            OLD.trang_thai;
    END IF;

    RETURN OLD;
END;
$$;

DROP TRIGGER IF EXISTS trg_phieu_dat_before_delete
ON public.phieu_dat;

CREATE TRIGGER trg_phieu_dat_before_delete
BEFORE DELETE ON public.phieu_dat
FOR EACH ROW
EXECUTE FUNCTION public.fn_chan_xoa_phieu();
