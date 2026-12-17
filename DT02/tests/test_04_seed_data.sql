
-- ============================================================
-- DE TAI DT02: DAT PHONG KHACH SAN
-- Mon hoc: He quan tri co so du lieu
-- File: test_04_seed_data.sql
-- Phu trach: Quach Hoang Thu An
-- Schema: v0.2
-- Seed data: v0.1
-- He quan tri: PostgreSQL 18
-- Muc dich: Kiem tra tinh nhat quan cua du lieu mau
-- ============================================================

WITH

-- ============================================================
-- NHOM A: SO LUONG VA TOAN VEN THAM CHIEU
-- ============================================================

a01 AS (
    SELECT
        (SELECT COUNT(*) FROM public.khach_hang) = 20
        AND (SELECT COUNT(*) FROM public.loai_phong) = 4
        AND (SELECT COUNT(*) FROM public.phong) = 20
        AND (SELECT COUNT(*) FROM public.dich_vu) = 8
        AND (SELECT COUNT(*) FROM public.phieu_dat) = 30
        AND (SELECT COUNT(*) FROM public.su_dung_dich_vu) = 25
        AND (SELECT COUNT(*) FROM public.thanh_toan) = 20
        AND (SELECT COUNT(*) FROM public.nhat_ky_trang_thai) = 40
        AS dat
),

a02 AS (
    SELECT NOT EXISTS (
        SELECT 1
        FROM public.khach_hang
        GROUP BY cccd
        HAVING COUNT(*) > 1
    )
    AND NOT EXISTS (
        SELECT 1
        FROM public.phong
        GROUP BY so_phong
        HAVING COUNT(*) > 1
    ) AS dat
),

a03 AS (
    SELECT NOT EXISTS (
        SELECT 1
        FROM public.phong p
        LEFT JOIN public.loai_phong lp
            ON p.ma_loai = lp.ma_loai
        WHERE lp.ma_loai IS NULL
    )
    AND NOT EXISTS (
        SELECT 1
        FROM public.phieu_dat pd
        LEFT JOIN public.khach_hang kh
            ON pd.ma_kh = kh.ma_kh
        LEFT JOIN public.phong p
            ON pd.ma_phong = p.ma_phong
        WHERE kh.ma_kh IS NULL
           OR p.ma_phong IS NULL
    )
    AND NOT EXISTS (
        SELECT 1
        FROM public.su_dung_dich_vu sd
        LEFT JOIN public.phieu_dat pd
            ON sd.ma_phieu = pd.ma_phieu
        LEFT JOIN public.dich_vu dv
            ON sd.ma_dv = dv.ma_dv
        WHERE pd.ma_phieu IS NULL
           OR dv.ma_dv IS NULL
    )
    AND NOT EXISTS (
        SELECT 1
        FROM public.thanh_toan tt
        LEFT JOIN public.phieu_dat pd
            ON tt.ma_phieu = pd.ma_phieu
        WHERE pd.ma_phieu IS NULL
    )
    AND NOT EXISTS (
        SELECT 1
        FROM public.nhat_ky_trang_thai nk
        LEFT JOIN public.phieu_dat pd
            ON nk.ma_phieu = pd.ma_phieu
        WHERE pd.ma_phieu IS NULL
    ) AS dat
),

-- ============================================================
-- NHOM B: PHONG VA SUC CHUA
-- ============================================================

b01 AS (
    SELECT NOT EXISTS (
        SELECT 1
        FROM public.phieu_dat pd
        JOIN public.phong p
            ON pd.ma_phong = p.ma_phong
        JOIN public.loai_phong lp
            ON p.ma_loai = lp.ma_loai
        WHERE pd.so_khach <= 0
           OR pd.so_khach > lp.suc_chua
    ) AS dat
),

b02 AS (
    SELECT NOT EXISTS (
        SELECT 1
        FROM public.phieu_dat pd
        JOIN public.phong p
            ON pd.ma_phong = p.ma_phong
        WHERE p.trang_thai = 'BAO_TRI'
          AND pd.trang_thai <> 'DA_HUY'
    ) AS dat
),

b03 AS (
    SELECT NOT EXISTS (
        SELECT 1
        FROM public.phong p
        WHERE
            (p.trang_thai = 'DANG_O')
            IS DISTINCT FROM
            (
                EXISTS (
                    SELECT 1
                    FROM public.phieu_dat pd
                    WHERE pd.ma_phong = p.ma_phong
                      AND pd.trang_thai = 'DA_NHAN'
                )
            )
    ) AS dat
),

b04 AS (
    SELECT
        COUNT(*) FILTER (
            WHERE trang_thai = 'TRONG'
        ) = 14
        AND COUNT(*) FILTER (
            WHERE trang_thai = 'DANG_O'
        ) = 5
        AND COUNT(*) FILTER (
            WHERE trang_thai = 'BAO_TRI'
        ) = 1 AS dat
    FROM public.phong
),

-- ============================================================
-- NHOM C: LICH DAT VA THOI GIAN LUU TRU
-- ============================================================

c01 AS (
    SELECT NOT EXISTS (
        SELECT 1
        FROM public.phieu_dat
        WHERE ngay_nhan >= ngay_tra
           OR ngay_dat::DATE > ngay_nhan
    ) AS dat
),

c02 AS (
    SELECT NOT EXISTS (
        SELECT 1
        FROM public.phieu_dat a
        JOIN public.phieu_dat b
            ON a.ma_phong = b.ma_phong
           AND a.ma_phieu < b.ma_phieu
        WHERE a.trang_thai <> 'DA_HUY'
          AND b.trang_thai <> 'DA_HUY'
          AND a.ngay_nhan < b.ngay_tra
          AND b.ngay_nhan < a.ngay_tra
    ) AS dat
),

c03 AS (
    SELECT NOT EXISTS (
        SELECT 1
        FROM public.phieu_dat
        WHERE
            (
                trang_thai IN ('DA_DAT', 'DA_HUY')
                AND (
                    thoi_gian_nhan IS NOT NULL
                    OR thoi_gian_tra IS NOT NULL
                )
            )
            OR
            (
                trang_thai = 'DA_NHAN'
                AND (
                    thoi_gian_nhan IS NULL
                    OR thoi_gian_tra IS NOT NULL
                )
            )
            OR
            (
                trang_thai = 'DA_TRA'
                AND (
                    thoi_gian_nhan IS NULL
                    OR thoi_gian_tra IS NULL
                    OR thoi_gian_tra <= thoi_gian_nhan
                )
            )
    ) AS dat
),

c04 AS (
    SELECT
        COUNT(*) FILTER (
            WHERE trang_thai = 'DA_DAT'
        ) = 5
        AND COUNT(*) FILTER (
            WHERE trang_thai = 'DA_NHAN'
        ) = 5
        AND COUNT(*) FILTER (
            WHERE trang_thai = 'DA_TRA'
        ) = 15
        AND COUNT(*) FILTER (
            WHERE trang_thai = 'DA_HUY'
        ) = 5 AS dat
    FROM public.phieu_dat
),

-- ============================================================
-- NHOM D: DU LIEU SU DUNG DICH VU
-- ============================================================

d01 AS (
    SELECT NOT EXISTS (
        SELECT 1
        FROM public.su_dung_dich_vu
        WHERE so_luong <= 0
           OR don_gia < 0
    ) AS dat
),

d02 AS (
    SELECT NOT EXISTS (
        SELECT 1
        FROM public.su_dung_dich_vu sd
        JOIN public.phieu_dat pd
            ON sd.ma_phieu = pd.ma_phieu
        WHERE pd.trang_thai
              NOT IN ('DA_NHAN', 'DA_TRA')
    ) AS dat
),

d03 AS (
    SELECT NOT EXISTS (
        SELECT 1
        FROM public.su_dung_dich_vu sd
        JOIN public.phieu_dat pd
            ON sd.ma_phieu = pd.ma_phieu
        WHERE pd.thoi_gian_nhan IS NULL
           OR sd.thoi_gian_sd IS NULL
           OR sd.thoi_gian_sd < pd.thoi_gian_nhan
           OR (
                pd.thoi_gian_tra IS NOT NULL
                AND sd.thoi_gian_sd > pd.thoi_gian_tra
           )
    ) AS dat
),

-- ============================================================
-- NHOM E: CHI PHI VA THANH TOAN
-- ============================================================

tong_dich_vu AS (
    SELECT
        ma_phieu,
        SUM(so_luong * don_gia) AS tien_dich_vu
    FROM public.su_dung_dich_vu
    GROUP BY ma_phieu
),

tong_thanh_toan AS (
    SELECT
        ma_phieu,
        SUM(so_tien) AS da_thanh_toan
    FROM public.thanh_toan
    GROUP BY ma_phieu
),

chi_phi AS (
    SELECT
        pd.ma_phieu,
        pd.trang_thai,
        (pd.ngay_tra - pd.ngay_nhan)
            * pd.don_gia_phong
            + COALESCE(dv.tien_dich_vu, 0)
            AS tong_tien,
        COALESCE(tt.da_thanh_toan, 0)
            AS da_thanh_toan
    FROM public.phieu_dat pd
    LEFT JOIN tong_dich_vu dv
        ON pd.ma_phieu = dv.ma_phieu
    LEFT JOIN tong_thanh_toan tt
        ON pd.ma_phieu = tt.ma_phieu
),

e01 AS (
    SELECT NOT EXISTS (
        SELECT 1
        FROM public.thanh_toan
        WHERE so_tien <= 0
           OR phuong_thuc NOT IN (
               'TIEN_MAT',
               'CHUYEN_KHOAN',
               'THE'
           )
    ) AS dat
),

e02 AS (
    SELECT NOT EXISTS (
        SELECT 1
        FROM chi_phi
        WHERE trang_thai = 'DA_TRA'
          AND da_thanh_toan <> tong_tien
    ) AS dat
),

e03 AS (
    SELECT NOT EXISTS (
        SELECT 1
        FROM chi_phi
        WHERE da_thanh_toan > tong_tien
           OR (
               trang_thai = 'DA_HUY'
               AND da_thanh_toan <> 0
           )
    ) AS dat
),

-- ============================================================
-- NHOM F: NHAT KY TRANG THAI
-- ============================================================

f01 AS (
    SELECT NOT EXISTS (
        SELECT 1
        FROM public.nhat_ky_trang_thai
        WHERE trang_thai_cu IS NULL
           OR trang_thai_moi IS NULL
           OR NOT (
                (
                    trang_thai_cu = 'DA_DAT'
                    AND trang_thai_moi IN (
                        'DA_NHAN', 'DA_HUY'
                    )
                )
                OR
                (
                    trang_thai_cu = 'DA_NHAN'
                    AND trang_thai_moi = 'DA_TRA'
                )
           )
    ) AS dat
),

f02 AS (
    SELECT NOT EXISTS (
        SELECT 1
        FROM public.phieu_dat pd
        LEFT JOIN LATERAL (
            SELECT nk.trang_thai_moi
            FROM public.nhat_ky_trang_thai nk
            WHERE nk.ma_phieu = pd.ma_phieu
            ORDER BY nk.thoi_gian DESC
            LIMIT 1
        ) nk ON TRUE
        WHERE pd.trang_thai IS DISTINCT FROM
            COALESCE(nk.trang_thai_moi, 'DA_DAT')
    ) AS dat
),

f03 AS (
    SELECT NOT EXISTS (
        SELECT 1
        FROM public.nhat_ky_trang_thai nk
        JOIN public.phieu_dat pd
            ON nk.ma_phieu = pd.ma_phieu
        WHERE nk.thoi_gian IS NULL
           OR nk.thoi_gian < pd.ngay_dat
           OR (
                nk.trang_thai_moi = 'DA_NHAN'
                AND nk.thoi_gian
                    IS DISTINCT FROM pd.thoi_gian_nhan
           )
           OR (
                nk.trang_thai_moi = 'DA_TRA'
                AND nk.thoi_gian
                    IS DISTINCT FROM pd.thoi_gian_tra
           )
           OR (
                nk.trang_thai_moi = 'DA_HUY'
                AND nk.thoi_gian::DATE >= pd.ngay_nhan
           )
    )
    AND NOT EXISTS (
        SELECT 1
        FROM (
            SELECT
                trang_thai_cu,
                LAG(
                    trang_thai_moi, 1, 'DA_DAT'
                ) OVER (
                    PARTITION BY ma_phieu
                    ORDER BY thoi_gian
                ) AS trang_thai_truoc
            FROM public.nhat_ky_trang_thai
        ) lich_su
        WHERE trang_thai_cu
            IS DISTINCT FROM trang_thai_truoc
    )
    AND NOT EXISTS (
        SELECT 1
        FROM public.nhat_ky_trang_thai
        GROUP BY ma_phieu, thoi_gian
        HAVING COUNT(*) > 1
    ) AS dat
),

-- ============================================================
-- TONG HOP 20 TRUONG HOP KIEM THU
-- ============================================================

ket_qua AS (
    SELECT 'A01' AS ma_test,
           'So luong 8 bang dung ke hoach' AS noi_dung,
           dat FROM a01
    UNION ALL
    SELECT 'A02', 'Khong trung CCCD va so phong',
           dat FROM a02
    UNION ALL
    SELECT 'A03', 'Toan ven 7 khoa ngoai',
           dat FROM a03
    UNION ALL
    SELECT 'B01', 'So khach khong vuot suc chua',
           dat FROM b01
    UNION ALL
    SELECT 'B02', 'Khong dat phong bao tri',
           dat FROM b02
    UNION ALL
    SELECT 'B03', 'Trang thai phong dong bo phieu dat',
           dat FROM b03
    UNION ALL
    SELECT 'B04', 'Phan bo trang thai 20 phong',
           dat FROM b04
    UNION ALL
    SELECT 'C01', 'Khoang ngay luu tru hop le',
           dat FROM c01
    UNION ALL
    SELECT 'C02', 'Khong trung lich dat phong',
           dat FROM c02
    UNION ALL
    SELECT 'C03', 'Thoi gian nhan tra hop trang thai',
           dat FROM c03
    UNION ALL
    SELECT 'C04', 'Phan bo trang thai 30 phieu dat',
           dat FROM c04
    UNION ALL
    SELECT 'D01', 'So luong va don gia dich vu hop le',
           dat FROM d01
    UNION ALL
    SELECT 'D02', 'Dich vu gan voi phieu luu tru',
           dat FROM d02
    UNION ALL
    SELECT 'D03', 'Thoi gian su dung dich vu hop le',
           dat FROM d03
    UNION ALL
    SELECT 'E01', 'So tien va phuong thuc thanh toan',
           dat FROM e01
    UNION ALL
    SELECT 'E02', 'Phieu da tra thanh toan day du',
           dat FROM e02
    UNION ALL
    SELECT 'E03', 'Khong thanh toan vuot chi phi',
           dat FROM e03
    UNION ALL
    SELECT 'F01', 'Chuyen trang thai hop le',
           dat FROM f01
    UNION ALL
    SELECT 'F02', 'Nhat ky dong bo trang thai hien tai',
           dat FROM f02
    UNION ALL
    SELECT 'F03', 'Trinh tu va thoi gian nhat ky hop le',
           dat FROM f03
)

SELECT
    ma_test,
    noi_dung,
    CASE
        WHEN dat IS TRUE THEN 'PASS'
        ELSE 'FAIL'
    END AS ket_qua
FROM ket_qua

UNION ALL

SELECT
    'TOTAL',
    'PASS: '
        || COUNT(*) FILTER (WHERE dat IS TRUE)
        || '/20 - FAIL: '
        || COUNT(*) FILTER (WHERE dat IS NOT TRUE),
    CASE
        WHEN COUNT(*) = 20
             AND BOOL_AND(dat IS TRUE)
        THEN 'PASS'
        ELSE 'FAIL'
    END
FROM ket_qua

ORDER BY ma_test;

-- ============================================================
-- END OF FILE
-- ============================================================
