
-- ============================================================
-- TEST R12: CHAN XOA PHIEU DAT DA NHAN HOAC DA TRA
-- Tac gia: Nguyen Thuy Hang
-- ============================================================

DO $$
DECLARE
    v_ma_phieu public.phieu_dat.ma_phieu%TYPE;
    v_bi_chan BOOLEAN;
BEGIN
    -- TEST 1: Khong cho xoa phieu DA_NHAN
    SELECT ma_phieu INTO v_ma_phieu
    FROM public.phieu_dat
    WHERE trang_thai = 'DA_NHAN'
    LIMIT 1;

    IF v_ma_phieu IS NULL THEN
        RAISE EXCEPTION 'Khong co phieu DA_NHAN de kiem thu';
    END IF;

    v_bi_chan := FALSE;

    BEGIN
        DELETE FROM public.phieu_dat
        WHERE ma_phieu = v_ma_phieu;
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLSTATE = 'P0001' THEN
                v_bi_chan := TRUE;
            ELSE
                RAISE;
            END IF;
    END;

    IF v_bi_chan THEN
        RAISE NOTICE '[PASS] Da chan xoa phieu DA_NHAN';
    ELSE
        RAISE EXCEPTION '[FAIL] Xoa duoc phieu DA_NHAN';
    END IF;

    -- TEST 2: Khong cho xoa phieu DA_TRA
    SELECT ma_phieu INTO v_ma_phieu
    FROM public.phieu_dat
    WHERE trang_thai = 'DA_TRA'
    LIMIT 1;

    IF v_ma_phieu IS NULL THEN
        RAISE EXCEPTION 'Khong co phieu DA_TRA de kiem thu';
    END IF;

    v_bi_chan := FALSE;

    BEGIN
        DELETE FROM public.phieu_dat
        WHERE ma_phieu = v_ma_phieu;
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLSTATE = 'P0001' THEN
                v_bi_chan := TRUE;
            ELSE
                RAISE;
            END IF;
    END;

    IF v_bi_chan THEN
        RAISE NOTICE '[PASS] Da chan xoa phieu DA_TRA';
    ELSE
        RAISE EXCEPTION '[FAIL] Xoa duoc phieu DA_TRA';
    END IF;
END;
$$;
