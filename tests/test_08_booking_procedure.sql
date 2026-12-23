-- ============================================================
-- DE TAI DT02: DAT PHONG KHACH SAN
-- File: test_08_booking_procedure.sql
-- Tac gia: Quach Hoang Thu An
-- Schema: v0.2
-- Procedure: sp_dat_phong v0.1
-- Test version: v0.2
-- Muc dich: Kiem thu 24 tinh huong dat phong
-- ============================================================

BEGIN;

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
    -- ========================================================
    -- 1. CHUAN BI DU LIEU KIEM THU
    -- ========================================================

    SELECT GREATEST(
        CURRENT_DATE,
        COALESCE(MAX(ngay_tra), CURRENT_DATE)
    ) + 30
    INTO v_ngay
    FROM public.phieu_dat;

    SELECT ma_phong
    INTO v_phong_bao_tri
    FROM public.phong
    WHERE trang_thai = 'BAO_TRI'
    ORDER BY ma_phong
    LIMIT 1;

    SELECT COALESCE(MAX(ma_kh), 0) + 1000
    INTO v_kh_khong_ton_tai
    FROM public.khach_hang;

    SELECT COALESCE(MAX(ma_phong), 0) + 1000
    INTO v_phong_khong_ton_tai
    FROM public.phong;

    IF v_phong_bao_tri IS NULL THEN
        RAISE EXCEPTION 'Khong tim thay phong bao tri.';
    END IF;

    -- Tim phong khac de kiem thu TC24

SELECT p.ma_phong
INTO v_phong_khac
FROM public.phong AS p
JOIN public.loai_phong AS lp
    ON lp.ma_loai = p.ma_loai
WHERE p.ma_phong <> v_phong
  AND p.trang_thai = 'TRONG'
  AND lp.suc_chua >= 1
ORDER BY p.ma_phong
LIMIT 1;

IF v_phong_khac IS NULL THEN
    RAISE EXCEPTION
        'Khong tim thay phong khac de kiem thu TC24.';
END IF;

    -- Tao phieu goc: [v_ngay + 10, v_ngay + 15)

    CALL public.sp_dat_phong(
        v_kh,
        v_phong,
        v_ngay + 10,
        v_ngay + 15,
        v_phieu_goc,
        2
    );

    -- Tao phieu da huy de kiem tra R7

    CALL public.sp_dat_phong(
        v_kh,
        v_phong,
        v_ngay + 40,
        v_ngay + 45,
        v_phieu_huy,
        1
    );

    UPDATE public.phieu_dat
    SET trang_thai = 'DA_HUY'
    WHERE ma_phieu = v_phieu_huy;

    RAISE NOTICE 'Phieu goc: %, tu % den %',
        v_phieu_goc, v_ngay + 10, v_ngay + 15;

    -- ========================================================
    -- 2. DANH SACH 24 CA KIEM THU
    -- ========================================================

    FOR tc IN
        SELECT *
        FROM (VALUES

        -- TC, tinh huong, khach, phong,
        -- ngay nhan, ngay tra, so khach,
        -- dung mac dinh, mong doi

        ('TC01', 'Dat phong hop le',
         v_kh2, v_phong,
         v_ngay + 20, v_ngay + 23,
         2, FALSE, 'SUCCESS'),

        ('TC02', 'So khach mac dinh',
         v_kh2, v_phong,
         v_ngay + 25, v_ngay + 28,
         1, TRUE, 'SUCCESS'),

        ('TC03', 'Khoang moi nam trong khoang cu',
         v_kh2, v_phong,
         v_ngay + 11, v_ngay + 14,
         1, FALSE, 'R5'),

        ('TC04', 'Chom dau',
         v_kh2, v_phong,
         v_ngay + 8, v_ngay + 12,
         1, FALSE, 'R5'),

        ('TC05', 'Chom cuoi',
         v_kh2, v_phong,
         v_ngay + 13, v_ngay + 17,
         1, FALSE, 'R5'),

        ('TC06', 'Trung khit',
         v_kh2, v_phong,
         v_ngay + 10, v_ngay + 15,
         1, FALSE, 'R5'),

        ('TC07', 'Bao trum khoang cu',
         v_kh2, v_phong,
         v_ngay + 8, v_ngay + 17,
         1, FALSE, 'R5'),

        ('TC08', 'Trung ngay nhan',
         v_kh2, v_phong,
         v_ngay + 10, v_ngay + 13,
         1, FALSE, 'R5'),

        ('TC09', 'Khong giao nhau truoc',
         v_kh2, v_phong,
         v_ngay + 1, v_ngay + 5,
         1, FALSE, 'SUCCESS'),

        ('TC10', 'Khong giao nhau sau',
         v_kh2, v_phong,
         v_ngay + 30, v_ngay + 35,
         1, FALSE, 'SUCCESS'),

        ('TC11', 'Lien ke truoc',
         v_kh2, v_phong,
         v_ngay + 7, v_ngay + 10,
         1, FALSE, 'SUCCESS'),

        ('TC12', 'Lien ke sau',
         v_kh2, v_phong,
         v_ngay + 15, v_ngay + 18,
         1, FALSE, 'SUCCESS'),

        ('TC13', 'Dat lai phieu da huy',
         v_kh2, v_phong,
         v_ngay + 40, v_ngay + 45,
         1, FALSE, 'SUCCESS'),

        ('TC14', 'Ngay tra truoc ngay nhan',
         v_kh2, v_phong,
         v_ngay + 50, v_ngay + 48,
         1, FALSE, 'R1'),

        ('TC15', 'Ngay tra bang ngay nhan',
         v_kh2, v_phong,
         v_ngay + 50, v_ngay + 50,
         1, FALSE, 'R1'),

        ('TC16', 'Ngay nhan NULL',
         v_kh2, v_phong,
         NULL::DATE, v_ngay + 55,
         1, FALSE, 'R1'),

        ('TC17', 'Khach hang khong ton tai',
         v_kh_khong_ton_tai, v_phong,
         v_ngay + 50, v_ngay + 55,
         1, FALSE, 'R2'),

        ('TC18', 'Phong khong ton tai',
         v_kh2, v_phong_khong_ton_tai,
         v_ngay + 50, v_ngay + 55,
         1, FALSE, 'R2'),

        ('TC19', 'So khach bang 0',
         v_kh2, v_phong,
         v_ngay + 50, v_ngay + 55,
         0, FALSE, 'R4'),

        ('TC20', 'So khach am',
         v_kh2, v_phong,
         v_ngay + 50, v_ngay + 55,
         -1, FALSE, 'R4'),

        ('TC21', 'Vuot suc chua phong',
         v_kh2, v_phong,
         v_ngay + 50, v_ngay + 55,
         3, FALSE, 'R4'),

        ('TC22', 'Phong dang bao tri',
 v_kh2, v_phong_bao_tri,
 v_ngay + 50, v_ngay + 55,
 1, FALSE, 'R3'),

('TC23', 'Trung dung dem cuoi',
 v_kh2, v_phong,
 v_ngay + 14, v_ngay + 15,
 1, FALSE, 'R5'),

('TC24', 'Khac phong cung khoang ngay',
 v_kh2, v_phong_khac,
 v_ngay + 10, v_ngay + 15,
 1, FALSE, 'SUCCESS')

        ) AS t(
            ma_tc, tinh_huong, ma_kh, ma_phong,
            ngay_nhan, ngay_tra, so_khach,
            dung_mac_dinh, mong_doi
        )

    LOOP

        v_ma_phieu := NULL;
        v_pass := FALSE;
        v_thuc_te := NULL;

        BEGIN

            IF tc.dung_mac_dinh THEN

                CALL public.sp_dat_phong(
                    tc.ma_kh,
                    tc.ma_phong,
                    tc.ngay_nhan,
                    tc.ngay_tra,
                    v_ma_phieu
                );

            ELSE

                CALL public.sp_dat_phong(
                    tc.ma_kh,
                    tc.ma_phong,
                    tc.ngay_nhan,
                    tc.ngay_tra,
                    v_ma_phieu,
                    tc.so_khach
                );

            END IF;

            -- Kiem tra phieu thuc su duoc tao,
            -- OUT, so khach, trang thai va don gia

            IF EXISTS (
                SELECT 1
                FROM public.phieu_dat AS pd
                JOIN public.phong AS p
                    ON p.ma_phong = pd.ma_phong
                JOIN public.loai_phong AS lp
                    ON lp.ma_loai = p.ma_loai
                WHERE pd.ma_phieu = v_ma_phieu
                  AND pd.ma_kh = tc.ma_kh
                  AND pd.ma_phong = tc.ma_phong
                  AND pd.ngay_nhan = tc.ngay_nhan
                  AND pd.ngay_tra = tc.ngay_tra
                  AND pd.so_khach = tc.so_khach
                  AND pd.trang_thai = 'DA_DAT'
                  AND pd.don_gia_phong = lp.don_gia
            ) THEN

                v_thuc_te := 'SUCCESS - Ma phieu: '
                    || v_ma_phieu;

                v_pass := tc.mong_doi = 'SUCCESS';

            ELSE

                v_thuc_te :=
                    'Phieu tao ra khong dung du lieu';

                v_pass := FALSE;

            END IF;

            -- Hoan tac rieng ca kiem thu vua chay
            RAISE SQLSTATE 'ZX001'
                USING MESSAGE = 'Rollback test case';

        EXCEPTION

            WHEN SQLSTATE 'ZX001' THEN
                NULL;

            WHEN OTHERS THEN

                v_thuc_te := SQLERRM;

                v_pass :=
                    tc.mong_doi <> 'SUCCESS'
                    AND SQLSTATE = 'P0001'
                    AND SQLERRM LIKE
                        (tc.mong_doi || ':%');

        END;

        INSERT INTO tmp_booking_test_results
        VALUES (
            tc.ma_tc,
            tc.tinh_huong,
            tc.mong_doi,
            v_thuc_te,
            CASE
                WHEN v_pass THEN 'PASS'
                ELSE 'FAIL'
            END
        );

    END LOOP;

    -- ========================================================
    -- 3. TONG HOP KET QUA
    -- ========================================================

    SELECT COUNT(*),
           COUNT(*) FILTER (WHERE ket_qua = 'PASS')
    INTO v_tong, v_dat
    FROM tmp_booking_test_results;

    RAISE NOTICE '====================================';
    RAISE NOTICE 'TONG SO CA KIEM THU: %', v_tong;
    RAISE NOTICE 'PASS: %', v_dat;
    RAISE NOTICE 'FAIL: %', v_tong - v_dat;
    RAISE NOTICE '====================================';

END;
$$;

-- ============================================================
-- 4. HIEN THI BANG KET QUA
-- ============================================================

SELECT *
FROM tmp_booking_test_results
ORDER BY ma_tc;

-- Sau khi luu minh chung, chay rieng lenh:
-- ROLLBACK;