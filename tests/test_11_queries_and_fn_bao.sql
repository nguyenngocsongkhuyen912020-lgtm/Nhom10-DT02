-- ============================================================
-- DE TAI DT02: DAT PHONG KHACH SAN
-- File: test_11_queries_and_fn_bao.sql
-- Tac gia: Gia Bao
-- Schema: v0.2 | PostgreSQL 18
-- Muc dich: Kiem thu 6 truy van trong 03_queries_views.sql
--           va ham fn_liet_ke_phong_trong (gui Trang gop vao 07_tests.sql)
-- ============================================================

BEGIN;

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

    -- ========================================================
    -- PHAN 1: KIEM THU 6 TRUY VAN NGHIEP VU (03_queries_views.sql)
    -- ========================================================

    -- TC-BAO-Q1: Cau 1 (JOIN 4 bang - phieu DA_NHAN va DA_DAT)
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

    -- TC-BAO-Q2: Cau 2 (GROUP BY / HAVING >= 60 trieu)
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

    -- TC-BAO-Q3: Cau 3 (Subquery + LEFT JOIN tinh ca khach chua luu tru = 0)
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

    -- TC-BAO-Q4: Cau 4 (EXCEPT) doi chieu khop voi ham fn_liet_ke_phong_trong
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

    -- TC-BAO-Q5: Cau 5 (CTE doi chieu cong no DA_TRA -> con_thieu = 0)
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

    -- TC-BAO-Q6: Cau 6 (CTE + Top-N LIMIT 5 dich vu)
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

    -- ========================================================
    -- PHAN 2: KIEM THU HAM fn_liet_ke_phong_trong (05_functions.sql)
    -- ========================================================

    -- TC-BAO-F1: Hop le - khoang ngay trong hoan toan (loai phong BAO_TRI - R3)
    SELECT COUNT(*) INTO v_cnt
    FROM public.fn_liet_ke_phong_trong(CURRENT_DATE + 40, CURRENT_DATE + 43);

    INSERT INTO tmp_bao_test_results VALUES (
        'TC-BAO-F1', 'Ham phong trong [R3]: khoang ngay trong hoan toan',
        v_phong_hd || ' phong', v_cnt || ' phong',
        CASE WHEN v_cnt = v_phong_hd THEN 'PASS' ELSE 'FAIL' END
    );

    -- TC-BAO-F2: Hop le - khoang ngay co phong DA_DAT (R5 & R7)
    SELECT COUNT(*) INTO v_cnt
    FROM public.fn_liet_ke_phong_trong(CURRENT_DATE + 20, CURRENT_DATE + 23);

    INSERT INTO tmp_bao_test_results VALUES (
        'TC-BAO-F2', 'Ham phong trong [R5, R7]: loai cac phong da dat',
        '< ' || v_phong_hd || ' phong', v_cnt || ' phong',
        CASE WHEN v_cnt > 0 AND v_cnt < v_phong_hd THEN 'PASS' ELSE 'FAIL' END
    );

    -- TC-BAO-F3: Hop le - lien ke R6 (nhan dung ngay tra phieu truoc)
    SELECT COUNT(*) INTO v_cnt
    FROM public.fn_liet_ke_phong_trong(CURRENT_DATE + 23, CURRENT_DATE + 25);

    INSERT INTO tmp_bao_test_results VALUES (
        'TC-BAO-F3', 'Ham phong trong [R6]: khoang ngay lien ke',
        v_phong_hd || ' phong', v_cnt || ' phong',
        CASE WHEN v_cnt = v_phong_hd THEN 'PASS' ELSE 'FAIL' END
    );

    -- TC-BAO-F4: Vi pham R1 (ngay tra = ngay nhan)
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

    -- TC-BAO-F5: Vi pham R4 (so khach = 0)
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

    -- ========================================================
    -- TONG HOP KET QUA
    -- ========================================================
    SELECT COUNT(*), COUNT(*) FILTER (WHERE ket_qua = 'PASS')
    INTO v_tong, v_dat
    FROM tmp_bao_test_results;

    RAISE NOTICE '====================================';
    RAISE NOTICE 'KIEM THU PHAN BAO (03_queries_views & fn_liet_ke_phong_trong)';
    RAISE NOTICE 'TONG SO CA: % | PASS: % | FAIL: %', v_tong, v_dat, v_tong - v_dat;
    RAISE NOTICE '====================================';
END;
$$;

SELECT *
FROM tmp_bao_test_results
ORDER BY ma_tc;

-- Sau khi luu minh chung, chay rieng lenh:
-- ROLLBACK;
