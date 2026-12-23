
-- ============================================================
-- TEST SP_TRA_PHONG - NGUYEN THUY HANG
-- ============================================================

BEGIN;

DO $$
DECLARE
    v_tong_tien NUMERIC(14,2);
    v_ma_phong INTEGER;
    v_trang_thai VARCHAR(20);
    v_msg TEXT;
BEGIN

    -- TEST 1: Tu choi phieu DA_TRA
    BEGIN
        CALL public.sp_tra_phong(19, v_tong_tien);
        RAISE EXCEPTION 'TEST_FAIL: Phieu DA_TRA khong bi tu choi';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
        IF v_msg LIKE 'TEST_FAIL:%' THEN RAISE; END IF;
        IF v_msg NOT LIKE '%dang o trang thai%' THEN
            RAISE EXCEPTION 'TEST 1 FAIL: %', v_msg;
        END IF;
        RAISE NOTICE 'TEST 1: PASS - Tu choi phieu DA_TRA';
    END;

    -- TEST 2: Tu choi phieu DA_HUY
    BEGIN
        CALL public.sp_tra_phong(44, v_tong_tien);
        RAISE EXCEPTION 'TEST_FAIL: Phieu DA_HUY khong bi tu choi';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
        IF v_msg LIKE 'TEST_FAIL:%' THEN RAISE; END IF;
        IF v_msg NOT LIKE '%dang o trang thai%' THEN
            RAISE EXCEPTION 'TEST 2 FAIL: %', v_msg;
        END IF;
        RAISE NOTICE 'TEST 2: PASS - Tu choi phieu DA_HUY';
    END;

    -- TEST 3: Tu choi phieu DA_DAT
    BEGIN
        CALL public.sp_tra_phong(39, v_tong_tien);
        RAISE EXCEPTION 'TEST_FAIL: Phieu DA_DAT khong bi tu choi';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
        IF v_msg LIKE 'TEST_FAIL:%' THEN RAISE; END IF;
        IF v_msg NOT LIKE '%dang o trang thai%' THEN
            RAISE EXCEPTION 'TEST 3 FAIL: %', v_msg;
        END IF;
        RAISE NOTICE 'TEST 3: PASS - Tu choi phieu DA_DAT';
    END;

    -- TEST 4: Tu choi ma phieu khong ton tai
    BEGIN
        CALL public.sp_tra_phong(999999, v_tong_tien);
        RAISE EXCEPTION 'TEST_FAIL: Ma phieu khong ton tai khong bi tu choi';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
        IF v_msg LIKE 'TEST_FAIL:%' THEN RAISE; END IF;
        IF v_msg NOT LIKE '%Khong tim thay phieu dat%' THEN
            RAISE EXCEPTION 'TEST 4 FAIL: %', v_msg;
        END IF;
        RAISE NOTICE 'TEST 4: PASS - Tu choi ma phieu khong ton tai';
    END;

    -- TEST 5: Tra phong thanh cong voi phieu DA_NHAN
    SELECT ma_phong INTO v_ma_phong
    FROM public.phieu_dat
    WHERE ma_phieu = 34;

    CALL public.sp_tra_phong(34, v_tong_tien);

    SELECT trang_thai INTO v_trang_thai
    FROM public.phieu_dat
    WHERE ma_phieu = 34;

    IF v_trang_thai <> 'DA_TRA' THEN
        RAISE EXCEPTION 'TEST 5 FAIL: Trang thai phieu khong duoc cap nhat';
    END IF;

    SELECT trang_thai INTO v_trang_thai
    FROM public.phong
    WHERE ma_phong = v_ma_phong;

    IF v_trang_thai <> 'TRONG' THEN
        RAISE EXCEPTION 'TEST 5 FAIL: Trang thai phong khong duoc cap nhat';
    END IF;

    IF v_tong_tien IS NULL THEN
        RAISE EXCEPTION 'TEST 5 FAIL: Tong tien NULL';
    END IF;

    RAISE NOTICE 'TEST 5: PASS - Tra phong thanh cong, tong tien = %',
        v_tong_tien;

END;
$$;

-- Hoan tac de giu nguyen du lieu goc
ROLLBACK;

-- ============================================================
-- END TEST SP_TRA_PHONG
-- ============================================================
