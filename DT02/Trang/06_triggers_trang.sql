-- ============================================================
-- DE TAI DT02: DAT PHONG KHACH SAN
-- File: 06_triggers_trang.sql
-- Phu trach: Nguyen Thi Thuy Trang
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

-- Tac gia: Nguyen Thi Thuy Trang
CREATE TRIGGER trg_phieu_dat_before_insert
BEFORE INSERT ON phieu_dat
FOR EACH ROW
EXECUTE FUNCTION fn_phieu_dat_before_insert();
