-- ============================================================
-- DE TAI DT02: DAT PHONG KHACH SAN
-- File: test_10_available_rooms_fn.sql
-- Tac gia: Gia Bao
-- Schema: v0.2
-- Function: fn_liet_ke_phong_trong
-- PostgreSQL 18
-- Muc dich: Kiem thu 5 tinh huong ham liet ke phong trong
-- ============================================================

BEGIN;

CREATE TEMP TABLE tmp_fn_test_results (
    ma_tc      VARCHAR(10),
    tinh_huong TEXT,
    mong_doi   TEXT,
    thuc_te    TEXT,
    ket_qua    VARCHAR(10)
) ON COMMIT DROP;

DO $$
DECLARE
    v_so_phong INTEGER;
    v_loi      TEXT;
    v_tong     INTEGER;
    v_dat      INTEGER;
BEGIN
    -- ========================================================
    -- TC01: Khoang ngay trong hoan toan (kiem tra R3 - loai phong BAO_TRI)
    -- ========================================================
    SELECT COUNT(*) INTO v_so_phong
    FROM fn_liet_ke_phong_trong(CURRENT_DATE + 40, CURRENT_DATE + 43);

    INSERT INTO tmp_fn_test_results VALUES (
        'TC01',
        'Khoang ngay trong hoan toan (loai phong 505 BAO_TRI)',
        '24 phong',
        v_so_phong || ' phong',
        CASE WHEN v_so_phong = 24 THEN 'PASS' ELSE 'FAIL' END
    );

    -- ========================================================
    -- TC02: Khoang ngay co 20 phong dang DA_DAT (kiem tra R5 & R7)
    -- ========================================================
    SELECT COUNT(*) INTO v_so_phong
    FROM fn_liet_ke_phong_trong(CURRENT_DATE + 20, CURRENT_DATE + 23);

    INSERT INTO tmp_fn_test_results VALUES (
        'TC02',
        'Khoang ngay co 20 phong DA_DAT (chi con 4 phong tang 5)',
        '4 phong',
        v_so_phong || ' phong',
        CASE WHEN v_so_phong = 4 THEN 'PASS' ELSE 'FAIL' END
    );

    -- ========================================================
    -- TC03: Khoang ngay lien ke R6 (nhan dung ngay tra phieu truoc)
    -- ========================================================
    SELECT COUNT(*) INTO v_so_phong
    FROM fn_liet_ke_phong_trong(CURRENT_DATE + 23, CURRENT_DATE + 25);

    INSERT INTO tmp_fn_test_results VALUES (
        'TC03',
        'Khoang ngay lien ke R6 (khong tinh trung lich)',
        '24 phong',
        v_so_phong || ' phong',
        CASE WHEN v_so_phong = 24 THEN 'PASS' ELSE 'FAIL' END
    );

    -- ========================================================
    -- TC04: Vi pham R1 (ngay tra bang ngay nhan)
    -- ========================================================
    BEGIN
        PERFORM * FROM fn_liet_ke_phong_trong(CURRENT_DATE + 10, CURRENT_DATE + 10);
        INSERT INTO tmp_fn_test_results VALUES (
            'TC04', 'Vi pham R1 (ngay tra = ngay nhan)', 'Bao loi [R1]', 'Khong bao loi', 'FAIL'
        );
    EXCEPTION
        WHEN OTHERS THEN
            v_loi := SQLERRM;
            INSERT INTO tmp_fn_test_results VALUES (
                'TC04',
                'Vi pham R1 (ngay tra = ngay nhan)',
                'Bao loi [R1]',
                v_loi,
                CASE WHEN v_loi LIKE '[R1]%' THEN 'PASS' ELSE 'FAIL' END
            );
    END;

    -- ========================================================
    -- TC05: Vi pham R4 (so khach bang 0)
    -- ========================================================
    BEGIN
        PERFORM * FROM fn_liet_ke_phong_trong(CURRENT_DATE + 40, CURRENT_DATE + 43, 0);
        INSERT INTO tmp_fn_test_results VALUES (
            'TC05', 'Vi pham R4 (so khach = 0)', 'Bao loi [R4]', 'Khong bao loi', 'FAIL'
        );
    EXCEPTION
        WHEN OTHERS THEN
            v_loi := SQLERRM;
            INSERT INTO tmp_fn_test_results VALUES (
                'TC05',
                'Vi pham R4 (so khach = 0)',
                'Bao loi [R4]',
                v_loi,
                CASE WHEN v_loi LIKE '[R4]%' THEN 'PASS' ELSE 'FAIL' END
            );
    END;

    -- ========================================================
    -- TONG HOP KET QUA
    -- ========================================================
    SELECT COUNT(*), COUNT(*) FILTER (WHERE ket_qua = 'PASS')
    INTO v_tong, v_dat
    FROM tmp_fn_test_results;

    RAISE NOTICE '====================================';
    RAISE NOTICE 'TONG SO CA KIEM THU: %', v_tong;
    RAISE NOTICE 'PASS: %', v_dat;
    RAISE NOTICE 'FAIL: %', v_tong - v_dat;
    RAISE NOTICE '====================================';
END;
$$;

-- Hien thi bang ket qua kiem thu
SELECT *
FROM tmp_fn_test_results
ORDER BY ma_tc;

-- Sau khi luu minh chung, chay rieng lenh:
-- ROLLBACK;
