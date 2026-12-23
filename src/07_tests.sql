-- ============================================================
-- DE TAI DT02: DAT PHONG KHACH SAN (PostgreSQL 18)
-- File: 07_tests.sql (Ban tich hop kiem thu tong hop)
-- Tich hop: Nguyen Thi Thuy Trang
-- Thu tu chay: 01 -> 02 -> 03 -> 04 -> 05 -> 06 -> 07
-- ============================================================

BEGIN;

-- ============================================================
-- [1/6] AN - KIEM THU 24 CA DAT PHONG (sp_dat_phong)
-- ============================================================

CREATE TEMP TABLE tmp_booking_test_results (
    ma_tc VARCHAR(10),
    tinh_huong TEXT,
    mong_doi TEXT,
    thuc_te TEXT,
    ket_qua VARCHAR(10)
) ON COMMIT DROP;

DO $$
DECLARE
    v_kh INTEGER := 7;
    v_kh2 INTEGER := 8;
    v_phong INTEGER := 5;
    v_phong_khac INTEGER;
    v_phong_bao_tri INTEGER;
    v_kh_khong_ton_tai INTEGER;
    v_phong_khong_ton_tai INTEGER;

    v_ngay DATE;
    v_phieu_goc INTEGER;
    v_phieu_huy INTEGER;
    v_ma_phieu INTEGER;

    v_thuc_te TEXT;
    v_pass BOOLEAN;
    v_tong INTEGER;
    v_dat INTEGER;

    tc RECORD;
BEGIN
    SELECT GREATEST(CURRENT_DATE, COALESCE(MAX(ngay_tra), CURRENT_DATE)) + 30
    INTO v_ngay FROM public.phieu_dat;

    SELECT ma_phong INTO v_phong_bao_tri
    FROM public.phong WHERE trang_thai = 'BAO_TRI' ORDER BY ma_phong LIMIT 1;

    SELECT COALESCE(MAX(ma_kh), 0) + 1000 INTO v_kh_khong_ton_tai FROM public.khach_hang;
    SELECT COALESCE(MAX(ma_phong), 0) + 1000 INTO v_phong_khong_ton_tai FROM public.phong;

    IF v_phong_bao_tri IS NULL THEN
        RAISE EXCEPTION 'Khong tim thay phong bao tri.';
    END IF;

    SELECT p.ma_phong INTO v_phong_khac
    FROM public.phong AS p
    JOIN public.loai_phong AS lp ON lp.ma_loai = p.ma_loai
    WHERE p.ma_phong <> v_phong AND p.trang_thai = 'TRONG' AND lp.suc_chua >= 1
    ORDER BY p.ma_phong LIMIT 1;

    IF v_phong_khac IS NULL THEN
        RAISE EXCEPTION 'Khong tim thay phong khac de kiem thu TC24.';
    END IF;

    CALL public.sp_dat_phong(v_kh, v_phong, v_ngay + 10, v_ngay + 15, v_phieu_goc, 2);
    CALL public.sp_dat_phong(v_kh, v_phong, v_ngay + 40, v_ngay + 45, v_phieu_huy, 1);
    UPDATE public.phieu_dat SET trang_thai = 'DA_HUY' WHERE ma_phieu = v_phieu_huy;

    RAISE NOTICE '[1/6 AN] Phieu goc: %, tu % den %', v_phieu_goc, v_ngay + 10, v_ngay + 15;

    FOR tc IN
        SELECT * FROM (VALUES
            ('TC01', 'Dat phong hop le', v_kh2, v_phong, v_ngay + 20, v_ngay + 23, 2, FALSE, 'SUCCESS'),
            ('TC02', 'So khach mac dinh', v_kh2, v_phong, v_ngay + 25, v_ngay + 28, 1, TRUE, 'SUCCESS'),
            ('TC03', 'Khoang moi nam trong khoang cu', v_kh2, v_phong, v_ngay + 11, v_ngay + 14, 1, FALSE, 'R5'),
            ('TC04', 'Chom dau', v_kh2, v_phong, v_ngay + 8, v_ngay + 12, 1, FALSE, 'R5'),
            ('TC05', 'Chom cuoi', v_kh2, v_phong, v_ngay + 13, v_ngay + 17, 1, FALSE, 'R5'),
            ('TC06', 'Trung khit', v_kh2, v_phong, v_ngay + 10, v_ngay + 15, 1, FALSE, 'R5'),
            ('TC07', 'Bao trum khoang cu', v_kh2, v_phong, v_ngay + 8, v_ngay + 17, 1, FALSE, 'R5'),
            ('TC08', 'Trung ngay nhan', v_kh2, v_phong, v_ngay + 10, v_ngay + 13, 1, FALSE, 'R5'),
            ('TC09', 'Khong giao nhau truoc', v_kh2, v_phong, v_ngay + 1, v_ngay + 5, 1, FALSE, 'SUCCESS'),
            ('TC10', 'Khong giao nhau sau', v_kh2, v_phong, v_ngay + 30, v_ngay + 35, 1, FALSE, 'SUCCESS'),
            ('TC11', 'Lien ke truoc', v_kh2, v_phong, v_ngay + 7, v_ngay + 10, 1, FALSE, 'SUCCESS'),
            ('TC12', 'Lien ke sau', v_kh2, v_phong, v_ngay + 15, v_ngay + 18, 1, FALSE, 'SUCCESS'),
            ('TC13', 'Dat lai phieu da huy', v_kh2, v_phong, v_ngay + 40, v_ngay + 45, 1, FALSE, 'SUCCESS'),
            ('TC14', 'Ngay tra truoc ngay nhan', v_kh2, v_phong, v_ngay + 50, v_ngay + 48, 1, FALSE, 'R1'),
            ('TC15', 'Ngay tra bang ngay nhan', v_kh2, v_phong, v_ngay + 50, v_ngay + 50, 1, FALSE, 'R1'),
            ('TC16', 'Ngay nhan NULL', v_kh2, v_phong, NULL::DATE, v_ngay + 55, 1, FALSE, 'R1'),
            ('TC17', 'Khach hang khong ton tai', v_kh_khong_ton_tai, v_phong, v_ngay + 50, v_ngay + 55, 1, FALSE, 'R2'),
            ('TC18', 'Phong khong ton tai', v_kh2, v_phong_khong_ton_tai, v_ngay + 50, v_ngay + 55, 1, FALSE, 'R2'),
            ('TC19', 'So khach bang 0', v_kh2, v_phong, v_ngay + 50, v_ngay + 55, 0, FALSE, 'R4'),
            ('TC20', 'So khach am', v_kh2, v_phong, v_ngay + 50, v_ngay + 55, -1, FALSE, 'R4'),
            ('TC21', 'Vuot suc chua phong', v_kh2, v_phong, v_ngay + 50, v_ngay + 55, 3, FALSE, 'R4'),
            ('TC22', 'Phong dang bao tri', v_kh2, v_phong_bao_tri, v_ngay + 50, v_ngay + 55, 1, FALSE, 'R3'),
            ('TC23', 'Trung dung dem cuoi', v_kh2, v_phong, v_ngay + 14, v_ngay + 15, 1, FALSE, 'R5'),
            ('TC24', 'Khac phong cung khoang ngay', v_kh2, v_phong_khac, v_ngay + 10, v_ngay + 15, 1, FALSE, 'SUCCESS')
        ) AS t(ma_tc, tinh_huong, ma_kh, ma_phong, ngay_nhan, ngay_tra, so_khach, dung_mac_dinh, mong_doi)
    LOOP
        v_ma_phieu := NULL; v_pass := FALSE; v_thuc_te := NULL;
        BEGIN
            IF tc.dung_mac_dinh THEN
                CALL public.sp_dat_phong(tc.ma_kh, tc.ma_phong, tc.ngay_nhan, tc.ngay_tra, v_ma_phieu);
            ELSE
                CALL public.sp_dat_phong(tc.ma_kh, tc.ma_phong, tc.ngay_nhan, tc.ngay_tra, v_ma_phieu, tc.so_khach);
            END IF;

            IF EXISTS (
                SELECT 1 FROM public.phieu_dat AS pd
                JOIN public.phong AS p ON p.ma_phong = pd.ma_phong
                JOIN public.loai_phong AS lp ON lp.ma_loai = p.ma_loai
                WHERE pd.ma_phieu = v_ma_phieu
                  AND pd.ma_kh = tc.ma_kh
                  AND pd.ma_phong = tc.ma_phong
                  AND pd.ngay_nhan = tc.ngay_nhan
                  AND pd.ngay_tra = tc.ngay_tra
                  AND pd.so_khach = tc.so_khach
                  AND pd.trang_thai = 'DA_DAT'
                  AND pd.don_gia_phong = lp.don_gia
            ) THEN
                v_thuc_te := 'SUCCESS - Ma phieu: ' || v_ma_phieu;
                v_pass := tc.mong_doi = 'SUCCESS';
            ELSE
                v_thuc_te := 'Phieu tao ra khong dung du lieu';
                v_pass := FALSE;
            END IF;

            RAISE SQLSTATE 'ZX001' USING MESSAGE = 'Rollback test case';
        EXCEPTION
            WHEN SQLSTATE 'ZX001' THEN NULL;
            WHEN OTHERS THEN
                v_thuc_te := SQLERRM;
                v_pass := tc.mong_doi <> 'SUCCESS'
                          AND SQLSTATE = 'P0001'
                          AND SQLERRM LIKE (tc.mong_doi || ':%');
        END;

        INSERT INTO tmp_booking_test_results
        VALUES (tc.ma_tc, tc.tinh_huong, tc.mong_doi, v_thuc_te, CASE WHEN v_pass THEN 'PASS' ELSE 'FAIL' END);
    END LOOP;

    SELECT COUNT(*), COUNT(*) FILTER (WHERE ket_qua = 'PASS')
    INTO v_tong, v_dat FROM tmp_booking_test_results;

    RAISE NOTICE '====================================';
    RAISE NOTICE '[1/6 AN] TONG SO CA: % | PASS: % | FAIL: %', v_tong, v_dat, v_tong - v_dat;
    RAISE NOTICE '====================================';
END;
$$;

SELECT * FROM tmp_booking_test_results ORDER BY ma_tc;


-- ============================================================
-- [2/6] BAO - KIEM THU 6 TRUY VAN & HAM fn_liet_ke_phong_trong
-- ============================================================

CREATE TEMP TABLE tmp_bao_test_results (
    ma_tc      VARCHAR(15),
    tinh_huong TEXT,
    mong_doi   TEXT,
    thuc_te    TEXT,
    ket_qua    VARCHAR(10)
) ON COMMIT DROP;

DO $$
DECLARE
    v_cnt          INTEGER;
    v_cnt_fn       INTEGER;
    v_phong_hd     INTEGER;
    v_loi          TEXT;
    v_tong         INTEGER;
    v_dat          INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_phong_hd
    FROM public.phong
    WHERE trang_thai <> 'BAO_TRI';

    SELECT COUNT(*) INTO v_cnt
    FROM public.phieu_dat pd
    JOIN public.khach_hang kh ON kh.ma_kh = pd.ma_kh
    JOIN public.phong p       ON p.ma_phong = pd.ma_phong
    JOIN public.loai_phong lp ON lp.ma_loai = p.ma_loai
    WHERE pd.trang_thai IN ('DA_NHAN', 'DA_DAT');

    INSERT INTO tmp_bao_test_results VALUES (
        'TC-BAO-Q1', 'Cau 1 [JOIN 4 bang]: phieu DA_NHAN/DA_DAT',
        '> 0 dong', v_cnt || ' dong',
        CASE WHEN v_cnt > 0 THEN 'PASS' ELSE 'FAIL' END
    );

    SELECT COUNT(*) INTO v_cnt
    FROM (
        SELECT lp.ma_loai
        FROM public.loai_phong lp
        JOIN public.phong p       ON p.ma_loai = lp.ma_loai
        JOIN public.phieu_dat pd  ON pd.ma_phong = p.ma_phong
        WHERE pd.trang_thai = 'DA_TRA'
        GROUP BY lp.ma_loai, lp.ten_loai
        HAVING SUM((pd.ngay_tra - pd.ngay_nhan) * pd.don_gia_phong) >= 60000000
    ) q2;

    INSERT INTO tmp_bao_test_results VALUES (
        'TC-BAO-Q2', 'Cau 2 [GROUP BY/HAVING]: loai phong doanh thu >= 60tr',
        '> 0 loai phong', v_cnt || ' loai phong',
        CASE WHEN v_cnt > 0 THEN 'PASS' ELSE 'FAIL' END
    );

    SELECT COUNT(*) INTO v_cnt
    FROM (
        SELECT kh.ma_kh
        FROM public.khach_hang kh
        JOIN public.phieu_dat pd ON pd.ma_kh = kh.ma_kh
        WHERE pd.trang_thai = 'DA_TRA'
        GROUP BY kh.ma_kh, kh.ho_ten, kh.dia_chi
        HAVING SUM((pd.ngay_tra - pd.ngay_nhan) * pd.don_gia_phong) > (
            SELECT AVG(tong_kh)
            FROM (
                SELECT kh2.ma_kh,
                       COALESCE(SUM((pd2.ngay_tra - pd2.ngay_nhan) * pd2.don_gia_phong), 0) AS tong_kh
                FROM public.khach_hang kh2
                LEFT JOIN public.phieu_dat pd2
                    ON pd2.ma_kh = kh2.ma_kh AND pd2.trang_thai = 'DA_TRA'
                GROUP BY kh2.ma_kh
            ) bang_tam
        )
    ) q3;

    INSERT INTO tmp_bao_test_results VALUES (
        'TC-BAO-Q3', 'Cau 3 [Subquery]: khach chi tieu vuot trung binh',
        '> 0 khach hang', v_cnt || ' khach hang',
        CASE WHEN v_cnt > 0 THEN 'PASS' ELSE 'FAIL' END
    );

    SELECT COUNT(*) INTO v_cnt
    FROM (
        SELECT p.ma_phong, p.so_phong
        FROM public.phong p
        WHERE p.trang_thai <> 'BAO_TRI'
        EXCEPT
        SELECT p.ma_phong, p.so_phong
        FROM public.phong p
        JOIN public.phieu_dat pd ON pd.ma_phong = p.ma_phong
        WHERE pd.trang_thai <> 'DA_HUY'
          AND (CURRENT_DATE + 20) < pd.ngay_tra
          AND (CURRENT_DATE + 23) > pd.ngay_nhan
    ) q4;

    SELECT COUNT(*) INTO v_cnt_fn
    FROM public.fn_liet_ke_phong_trong(CURRENT_DATE + 20, CURRENT_DATE + 23);

    INSERT INTO tmp_bao_test_results VALUES (
        'TC-BAO-Q4', 'Cau 4 [EXCEPT]: khop ket qua ham fn_liet_ke_phong_trong',
        v_cnt_fn || ' phong', v_cnt || ' phong',
        CASE WHEN v_cnt = v_cnt_fn THEN 'PASS' ELSE 'FAIL' END
    );

    WITH tien_dich_vu AS (
        SELECT ma_phieu, SUM(so_luong * don_gia) AS tong_dv
        FROM public.su_dung_dich_vu
        GROUP BY ma_phieu
    ),
    tien_thanh_toan AS (
        SELECT ma_phieu, SUM(so_tien) AS tong_da_tt
        FROM public.thanh_toan
        GROUP BY ma_phieu
    )
    SELECT COUNT(*) INTO v_cnt
    FROM public.phieu_dat pd
    LEFT JOIN tien_dich_vu dv    ON dv.ma_phieu = pd.ma_phieu
    LEFT JOIN tien_thanh_toan tt ON tt.ma_phieu = pd.ma_phieu
    WHERE pd.trang_thai = 'DA_TRA'
      AND (
          (pd.ngay_tra - pd.ngay_nhan) * pd.don_gia_phong
          + COALESCE(dv.tong_dv, 0)
          - COALESCE(tt.tong_da_tt, 0)
      ) <> 0;

    INSERT INTO tmp_bao_test_results VALUES (
        'TC-BAO-Q5', 'Cau 5 [CTE]: so phieu DA_TRA con thieu tien',
        '0 phieu', v_cnt || ' phieu',
        CASE WHEN v_cnt = 0 THEN 'PASS' ELSE 'FAIL' END
    );

    WITH thong_ke_dv AS (
        SELECT dv.ma_dv, SUM(sd.so_luong * sd.don_gia) AS tong_doanh_thu
        FROM public.dich_vu dv
        JOIN public.su_dung_dich_vu sd ON sd.ma_dv = dv.ma_dv
        GROUP BY dv.ma_dv
    )
    SELECT COUNT(*) INTO v_cnt
    FROM (SELECT * FROM thong_ke_dv ORDER BY tong_doanh_thu DESC LIMIT 5) q6;

    INSERT INTO tmp_bao_test_results VALUES (
        'TC-BAO-Q6', 'Cau 6 [CTE + Top-N]: Top 5 dich vu doanh thu cao nhat',
        '5 dich vu', v_cnt || ' dich vu',
        CASE WHEN v_cnt = 5 THEN 'PASS' ELSE 'FAIL' END
    );

    SELECT COUNT(*) INTO v_cnt
    FROM public.fn_liet_ke_phong_trong(CURRENT_DATE + 40, CURRENT_DATE + 43);

    INSERT INTO tmp_bao_test_results VALUES (
        'TC-BAO-F1', 'Ham phong trong [R3]: khoang ngay trong hoan toan',
        v_phong_hd || ' phong', v_cnt || ' phong',
        CASE WHEN v_cnt = v_phong_hd THEN 'PASS' ELSE 'FAIL' END
    );

    SELECT COUNT(*) INTO v_cnt
    FROM public.fn_liet_ke_phong_trong(CURRENT_DATE + 20, CURRENT_DATE + 23);

    INSERT INTO tmp_bao_test_results VALUES (
        'TC-BAO-F2', 'Ham phong trong [R5, R7]: loai cac phong da dat',
        '< ' || v_phong_hd || ' phong', v_cnt || ' phong',
        CASE WHEN v_cnt > 0 AND v_cnt < v_phong_hd THEN 'PASS' ELSE 'FAIL' END
    );

    SELECT COUNT(*) INTO v_cnt
    FROM public.fn_liet_ke_phong_trong(CURRENT_DATE + 23, CURRENT_DATE + 25);

    INSERT INTO tmp_bao_test_results VALUES (
        'TC-BAO-F3', 'Ham phong trong [R6]: khoang ngay lien ke',
        v_phong_hd || ' phong', v_cnt || ' phong',
        CASE WHEN v_cnt = v_phong_hd THEN 'PASS' ELSE 'FAIL' END
    );

    BEGIN
        PERFORM * FROM public.fn_liet_ke_phong_trong(CURRENT_DATE + 10, CURRENT_DATE + 10);
        INSERT INTO tmp_bao_test_results VALUES (
            'TC-BAO-F4', 'Ham phong trong [R1]: ngay tra = ngay nhan',
            'Bao loi [R1]', 'Khong bao loi', 'FAIL'
        );
    EXCEPTION
        WHEN OTHERS THEN
            v_loi := SQLERRM;
            INSERT INTO tmp_bao_test_results VALUES (
                'TC-BAO-F4', 'Ham phong trong [R1]: ngay tra = ngay nhan',
                'Bao loi [R1]', v_loi,
                CASE WHEN v_loi LIKE '[R1]%' THEN 'PASS' ELSE 'FAIL' END
            );
    END;

    BEGIN
        PERFORM * FROM public.fn_liet_ke_phong_trong(CURRENT_DATE + 40, CURRENT_DATE + 43, 0);
        INSERT INTO tmp_bao_test_results VALUES (
            'TC-BAO-F5', 'Ham phong trong [R4]: so khach = 0',
            'Bao loi [R4]', 'Khong bao loi', 'FAIL'
        );
    EXCEPTION
        WHEN OTHERS THEN
            v_loi := SQLERRM;
            INSERT INTO tmp_bao_test_results VALUES (
                'TC-BAO-F5', 'Ham phong trong [R4]: so khach = 0',
                'Bao loi [R4]', v_loi,
                CASE WHEN v_loi LIKE '[R4]%' THEN 'PASS' ELSE 'FAIL' END
            );
    END;

    SELECT COUNT(*), COUNT(*) FILTER (WHERE ket_qua = 'PASS')
    INTO v_tong, v_dat FROM tmp_bao_test_results;

    RAISE NOTICE '====================================';
    RAISE NOTICE '[2/6 BAO] TONG SO CA: % | PASS: % | FAIL: %', v_tong, v_dat, v_tong - v_dat;
    RAISE NOTICE '====================================';
END;
$$;

SELECT * FROM tmp_bao_test_results ORDER BY ma_tc;


-- ============================================================
-- [3/6] KHUYEN - KIEM THU HAM TIEN PHONG & VIEW/MV
-- ============================================================
DO $$
DECLARE
    v_tien NUMERIC(14,2);
    v_msg  TEXT;
BEGIN
    SELECT public.fn_tinh_tien_phong(1) INTO v_tien;
    IF v_tien IS NULL OR v_tien < 0 THEN
        RAISE EXCEPTION '[3/6 KHUYEN] FAIL: fn_tinh_tien_phong(1) gia tri khong hop le: %', v_tien;
    END IF;
    RAISE NOTICE '[3/6 KHUYEN] PASS - fn_tinh_tien_phong(1) = %', v_tien;

    BEGIN
        PERFORM public.fn_tinh_tien_phong(-999);
        RAISE EXCEPTION 'TEST_FAIL: fn_tinh_tien_phong(-999) khong bao loi';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
        IF v_msg LIKE 'TEST_FAIL:%' THEN RAISE; END IF;
        RAISE NOTICE '[3/6 KHUYEN] PASS - fn_tinh_tien_phong(-999) bao loi: %', v_msg;
    END;

    PERFORM 1 FROM public.v_phieu_dat_chi_tiet LIMIT 1;
    PERFORM 1 FROM public.mv_doanh_thu_thang LIMIT 1;
    RAISE NOTICE '[3/6 KHUYEN] PASS - View & Materialized View truy van duoc';
END;
$$;


-- ============================================================
-- [4/6] CHAU - KIEM THU NHAN PHONG & TRIGGER R13
-- ============================================================
DO $$
DECLARE
    v_phieu_da_dat INTEGER;
    v_msg TEXT;
BEGIN
    SELECT ma_phieu INTO v_phieu_da_dat
    FROM public.phieu_dat
    WHERE trang_thai = 'DA_DAT' AND ngay_nhan <= CURRENT_DATE
    ORDER BY ma_phieu LIMIT 1;

    IF v_phieu_da_dat IS NULL THEN
        SELECT ma_phieu INTO v_phieu_da_dat
        FROM public.phieu_dat
        WHERE trang_thai = 'DA_DAT'
        ORDER BY ma_phieu LIMIT 1;

        IF v_phieu_da_dat IS NOT NULL THEN
            UPDATE public.phieu_dat
            SET ngay_nhan = CURRENT_DATE
            WHERE ma_phieu = v_phieu_da_dat;
        END IF;
    END IF;

    BEGIN
        CALL public.sp_nhan_phong(-9999, 'Test R8');
        RAISE EXCEPTION 'TEST_FAIL: Ma phieu am khong bi chan';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
        IF v_msg LIKE 'TEST_FAIL:%' THEN RAISE; END IF;
        RAISE NOTICE '[4/6 CHAU] PASS - Chan ma phieu khong ton tai';
    END;

    IF v_phieu_da_dat IS NOT NULL THEN
        CALL public.sp_nhan_phong(v_phieu_da_dat, 'Test tich hop 07_tests');
        IF NOT EXISTS (
            SELECT 1 FROM public.nhat_ky_trang_thai
            WHERE ma_phieu = v_phieu_da_dat AND trang_thai_moi = 'DA_NHAN'
        ) THEN
            RAISE EXCEPTION '[4/6 CHAU] FAIL: Trigger R13 khong ghi log DA_NHAN';
        END IF;
        RAISE NOTICE '[4/6 CHAU] PASS - Nhan phieu % & trigger R13 ghi log', v_phieu_da_dat;
    ELSE
        RAISE NOTICE '[4/6 CHAU] SKIP - Khong co phieu DA_DAT den ngay nhan trong du lieu mau';
    END IF;
END;
$$;


-- ============================================================
-- [5/6] HANG - KIEM THU 5 CA TRA PHONG (sp_tra_phong)
-- ============================================================
DO $$
DECLARE
    v_tong_tien  NUMERIC(14,2);
    v_ma_phong   INTEGER;
    v_trang_thai VARCHAR(20);
    v_ma_da_tra  INTEGER;
    v_ma_da_huy  INTEGER;
    v_ma_da_dat  INTEGER;
    v_ma_da_nhan INTEGER;
    v_msg        TEXT;
BEGIN
    -- TEST 1: Tu choi phieu DA_TRA
    SELECT ma_phieu INTO v_ma_da_tra
    FROM public.phieu_dat WHERE trang_thai = 'DA_TRA' ORDER BY ma_phieu LIMIT 1;

    IF v_ma_da_tra IS NULL THEN
        RAISE NOTICE '[5/6 HANG] TEST 1: SKIP - Khong co phieu DA_TRA';
    ELSE
        BEGIN
            CALL public.sp_tra_phong(v_ma_da_tra, v_tong_tien);
            RAISE EXCEPTION 'TEST_FAIL: Phieu DA_TRA khong bi tu choi';
        EXCEPTION WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
            IF v_msg LIKE 'TEST_FAIL:%' THEN RAISE; END IF;
            IF v_msg NOT LIKE '%dang o trang thai%' THEN RAISE EXCEPTION 'TEST 1 FAIL: %', v_msg; END IF;
            RAISE NOTICE '[5/6 HANG] TEST 1: PASS - Tu choi phieu DA_TRA (ma %)', v_ma_da_tra;
        END;
    END IF;

    -- TEST 2: Tu choi phieu DA_HUY
    SELECT ma_phieu INTO v_ma_da_huy
    FROM public.phieu_dat WHERE trang_thai = 'DA_HUY' ORDER BY ma_phieu LIMIT 1;

    IF v_ma_da_huy IS NULL THEN
        RAISE NOTICE '[5/6 HANG] TEST 2: SKIP - Khong co phieu DA_HUY';
    ELSE
        BEGIN
            CALL public.sp_tra_phong(v_ma_da_huy, v_tong_tien);
            RAISE EXCEPTION 'TEST_FAIL: Phieu DA_HUY khong bi tu choi';
        EXCEPTION WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
            IF v_msg LIKE 'TEST_FAIL:%' THEN RAISE; END IF;
            IF v_msg NOT LIKE '%dang o trang thai%' THEN RAISE EXCEPTION 'TEST 2 FAIL: %', v_msg; END IF;
            RAISE NOTICE '[5/6 HANG] TEST 2: PASS - Tu choi phieu DA_HUY (ma %)', v_ma_da_huy;
        END;
    END IF;

    -- TEST 3: Tu choi phieu DA_DAT
    SELECT ma_phieu INTO v_ma_da_dat
    FROM public.phieu_dat WHERE trang_thai = 'DA_DAT' ORDER BY ma_phieu LIMIT 1;

    IF v_ma_da_dat IS NULL THEN
        RAISE NOTICE '[5/6 HANG] TEST 3: SKIP - Khong co phieu DA_DAT';
    ELSE
        BEGIN
            CALL public.sp_tra_phong(v_ma_da_dat, v_tong_tien);
            RAISE EXCEPTION 'TEST_FAIL: Phieu DA_DAT khong bi tu choi';
        EXCEPTION WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
            IF v_msg LIKE 'TEST_FAIL:%' THEN RAISE; END IF;
            IF v_msg NOT LIKE '%dang o trang thai%' THEN RAISE EXCEPTION 'TEST 3 FAIL: %', v_msg; END IF;
            RAISE NOTICE '[5/6 HANG] TEST 3: PASS - Tu choi phieu DA_DAT (ma %)', v_ma_da_dat;
        END;
    END IF;

    -- TEST 4: Tu choi ma phieu khong ton tai
    BEGIN
        CALL public.sp_tra_phong(999999, v_tong_tien);
        RAISE EXCEPTION 'TEST_FAIL: Ma phieu khong ton tai khong bi tu choi';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
        IF v_msg LIKE 'TEST_FAIL:%' THEN RAISE; END IF;
        IF v_msg NOT LIKE '%Khong tim thay phieu dat%' THEN RAISE EXCEPTION 'TEST 4 FAIL: %', v_msg; END IF;
        RAISE NOTICE '[5/6 HANG] TEST 4: PASS - Tu choi ma phieu khong ton tai';
    END;

    -- TEST 5: Tra phong hop le cho 1 phieu DA_NHAN
    SELECT ma_phieu, ma_phong INTO v_ma_da_nhan, v_ma_phong
    FROM public.phieu_dat WHERE trang_thai = 'DA_NHAN' ORDER BY ma_phieu DESC LIMIT 1;

    IF v_ma_da_nhan IS NULL THEN
        RAISE NOTICE '[5/6 HANG] TEST 5: SKIP - Khong co phieu DA_NHAN';
    ELSE
        CALL public.sp_tra_phong(v_ma_da_nhan, v_tong_tien);

        SELECT trang_thai INTO v_trang_thai FROM public.phieu_dat WHERE ma_phieu = v_ma_da_nhan;
        IF v_trang_thai <> 'DA_TRA' THEN RAISE EXCEPTION 'TEST 5 FAIL: Trang thai phieu khong duoc cap nhat'; END IF;

        SELECT trang_thai INTO v_trang_thai FROM public.phong WHERE ma_phong = v_ma_phong;
        IF v_trang_thai <> 'TRONG' THEN RAISE EXCEPTION 'TEST 5 FAIL: Trang thai phong khong duoc cap nhat'; END IF;

        IF v_tong_tien IS NULL THEN RAISE EXCEPTION 'TEST 5 FAIL: Tong tien NULL'; END IF;

        RAISE NOTICE '[5/6 HANG] TEST 5: PASS - Tra phong thanh cong (ma %), tong tien = %', v_ma_da_nhan, v_tong_tien;
    END IF;
END;
$$;


-- ============================================================
-- [6/6] TRANG - KIEM THU TC-TR-01..04 (BEFORE INSERT & TONG TIEN)
-- ============================================================
DO $$
DECLARE
    v_ma_phong INTEGER;
    v_suc_chua INTEGER;
    v_don_gia  NUMERIC(14,2);
    v_ma_kh    INTEGER;
    v_tong     NUMERIC(14,2);
    v_phong_tp NUMERIC(14,2);
    v_dv_tp    NUMERIC(14,2);
    rec        RECORD;
BEGIN
    SELECT p.ma_phong, lp.suc_chua, lp.don_gia
    INTO v_ma_phong, v_suc_chua, v_don_gia
    FROM public.phong p
    JOIN public.loai_phong lp ON lp.ma_loai = p.ma_loai
    WHERE p.trang_thai = 'TRONG'
    ORDER BY p.ma_phong LIMIT 1;

    SELECT ma_kh INTO v_ma_kh FROM public.khach_hang ORDER BY ma_kh LIMIT 1;

    INSERT INTO public.phieu_dat (ma_kh, ma_phong, ngay_nhan, ngay_tra, so_khach, trang_thai, don_gia_phong)
    VALUES (v_ma_kh, v_ma_phong, CURRENT_DATE + 90, CURRENT_DATE + 92, GREATEST(1, v_suc_chua), 'DA_DAT', v_don_gia);
    RAISE NOTICE '[6/6 TRANG] TC-TR-01: PASS';

    BEGIN
        INSERT INTO public.phieu_dat (ma_kh, ma_phong, ngay_nhan, ngay_tra, so_khach, trang_thai, don_gia_phong)
        VALUES (v_ma_kh, v_ma_phong, CURRENT_DATE + 95, CURRENT_DATE + 97, v_suc_chua + 5, 'DA_DAT', v_don_gia);
        RAISE EXCEPTION 'TEST_FAIL: TC-TR-02 khong bi chan';
    EXCEPTION WHEN OTHERS THEN
        IF SQLERRM LIKE 'TEST_FAIL:%' THEN RAISE; END IF;
        RAISE NOTICE '[6/6 TRANG] TC-TR-02: PASS - %', SQLERRM;
    END;

    FOR rec IN SELECT ma_phieu FROM public.phieu_dat ORDER BY ma_phieu LIMIT 3 LOOP
        v_phong_tp := public.fn_tinh_tien_phong(rec.ma_phieu);
        SELECT COALESCE(SUM(so_luong * don_gia), 0) INTO v_dv_tp
        FROM public.su_dung_dich_vu WHERE ma_phieu = rec.ma_phieu;
        v_tong := public.fn_tinh_tong_tien_phieu_dat(rec.ma_phieu);
        IF v_tong <> (v_phong_tp + v_dv_tp) THEN
            RAISE EXCEPTION '[6/6 TRANG] TC-TR-03 FAIL tai phieu %', rec.ma_phieu;
        END IF;
    END LOOP;
    RAISE NOTICE '[6/6 TRANG] TC-TR-03: PASS';

    BEGIN
        PERFORM public.fn_tinh_tong_tien_phieu_dat(-999);
        RAISE EXCEPTION 'TEST_FAIL: TC-TR-04 khong bao loi';
    EXCEPTION WHEN OTHERS THEN
        IF SQLERRM LIKE 'TEST_FAIL:%' THEN RAISE; END IF;
        RAISE NOTICE '[6/6 TRANG] TC-TR-04: PASS - %', SQLERRM;
    END;
END;
$$;

ROLLBACK;