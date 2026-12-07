
-- ============================================================
-- DE TAI DT02: DAT PHONG KHACH SAN
-- Mon hoc: He quan tri co so du lieu
-- File: test_06_business_scenarios.sql
-- Phu trach: Quach Hoang Thu An
-- Schema: v0.2
-- Seed data: v0.1
-- He quan tri: PostgreSQL 18
-- Muc dich: Kiem tra 12 tinh huong nghiep vu
-- ============================================================

WITH

-- ============================================================
-- NV01: KHACH DAT PHONG THANH CONG
-- Mong doi: 5 phieu
-- ============================================================

nv01 AS (
    SELECT COUNT(*) AS thuc_te
    FROM public.phieu_dat pd
    JOIN public.khach_hang kh
        ON pd.ma_kh = kh.ma_kh
    JOIN public.phong p
        ON pd.ma_phong = p.ma_phong
    JOIN public.loai_phong lp
        ON p.ma_loai = lp.ma_loai
    WHERE pd.trang_thai = 'DA_DAT'
      AND pd.ngay_nhan < pd.ngay_tra
      AND pd.so_khach BETWEEN 1 AND lp.suc_chua
      AND p.trang_thai <> 'BAO_TRI'
      AND pd.thoi_gian_nhan IS NULL
      AND pd.thoi_gian_tra IS NULL
),

-- ============================================================
-- NV02: KHACH DA NHAN PHONG
-- Mong doi: 5 phieu
-- ============================================================

nv02 AS (
    SELECT COUNT(*) AS thuc_te
    FROM public.phieu_dat pd
    JOIN public.phong p
        ON pd.ma_phong = p.ma_phong
    WHERE pd.trang_thai = 'DA_NHAN'
      AND pd.thoi_gian_nhan IS NOT NULL
      AND pd.thoi_gian_tra IS NULL
      AND p.trang_thai = 'DANG_O'
),

-- ============================================================
-- NV03: KHACH DA TRA PHONG
-- Mong doi: 15 phieu
-- ============================================================

nv03 AS (
    SELECT COUNT(*) AS thuc_te
    FROM public.phieu_dat
    WHERE trang_thai = 'DA_TRA'
      AND thoi_gian_nhan IS NOT NULL
      AND thoi_gian_tra IS NOT NULL
      AND thoi_gian_tra > thoi_gian_nhan
),

-- ============================================================
-- NV04: KHACH HUY DAT PHONG
-- Mong doi: 5 phieu
-- ============================================================

nv04 AS (
    SELECT COUNT(*) AS thuc_te
    FROM public.phieu_dat pd
    WHERE pd.trang_thai = 'DA_HUY'
      AND pd.thoi_gian_nhan IS NULL
      AND pd.thoi_gian_tra IS NULL
      AND EXISTS (
          SELECT 1
          FROM public.nhat_ky_trang_thai nk
          WHERE nk.ma_phieu = pd.ma_phieu
            AND nk.trang_thai_cu = 'DA_DAT'
            AND nk.trang_thai_moi = 'DA_HUY'
      )
),

-- ============================================================
-- NV05: HAI LICH DAT PHONG LIEN KE
-- Mong doi: 1 cap phieu
-- ============================================================

nv05 AS (
    SELECT COUNT(*) AS thuc_te
    FROM public.phieu_dat a
    JOIN public.phieu_dat b
        ON a.ma_phong = b.ma_phong
       AND a.ma_phieu <> b.ma_phieu
       AND a.ngay_tra = b.ngay_nhan
    WHERE a.trang_thai <> 'DA_HUY'
      AND b.trang_thai <> 'DA_HUY'
),

-- ============================================================
-- NV06: DAT LAI PHONG SAU KHI LICH CU BI HUY
-- Mong doi: 5 cap phieu
-- ============================================================

nv06 AS (
    SELECT COUNT(*) AS thuc_te
    FROM public.phieu_dat cu
    JOIN public.phieu_dat moi
        ON cu.ma_phong = moi.ma_phong
       AND cu.ma_phieu <> moi.ma_phieu
       AND cu.ngay_nhan = moi.ngay_nhan
       AND cu.ngay_tra = moi.ngay_tra
    WHERE cu.trang_thai = 'DA_HUY'
      AND moi.trang_thai = 'DA_DAT'
      AND EXISTS (
          SELECT 1
          FROM public.nhat_ky_trang_thai nk
          WHERE nk.ma_phieu = cu.ma_phieu
            AND nk.trang_thai_moi = 'DA_HUY'
            AND nk.thoi_gian <= moi.ngay_dat
      )
),

-- ============================================================
-- NV07: PHIEU SU DUNG NHIEU DICH VU
-- Mong doi: 10 phieu
-- ============================================================

nv07 AS (
    SELECT COUNT(*) AS thuc_te
    FROM (
        SELECT sd.ma_phieu
        FROM public.su_dung_dich_vu sd
        JOIN public.phieu_dat pd
            ON sd.ma_phieu = pd.ma_phieu
        WHERE pd.trang_thai IN ('DA_NHAN', 'DA_TRA')
        GROUP BY sd.ma_phieu
        HAVING COUNT(DISTINCT sd.ma_dv) >= 2
    ) ds
),

-- ============================================================
-- NV08: KHACH DA NHAN PHONG CHUA SU DUNG DICH VU
-- Mong doi: 5 phieu
-- ============================================================

nv08 AS (
    SELECT COUNT(*) AS thuc_te
    FROM public.phieu_dat pd
    WHERE pd.trang_thai = 'DA_NHAN'
      AND NOT EXISTS (
          SELECT 1
          FROM public.su_dung_dich_vu sd
          WHERE sd.ma_phieu = pd.ma_phieu
      )
),

-- ============================================================
-- NV09: PHIEU THANH TOAN NHIEU LAN
-- Mong doi: 5 phieu
-- ============================================================

nv09 AS (
    SELECT COUNT(*) AS thuc_te
    FROM (
        SELECT tt.ma_phieu
        FROM public.thanh_toan tt
        JOIN public.phieu_dat pd
            ON tt.ma_phieu = pd.ma_phieu
        WHERE pd.trang_thai = 'DA_TRA'
        GROUP BY tt.ma_phieu
        HAVING COUNT(*) >= 2
    ) ds
),

-- ============================================================
-- NV10: PHIEU DA DAT NHUNG CHUA THANH TOAN
-- Mong doi: 5 phieu
-- ============================================================

nv10 AS (
    SELECT COUNT(*) AS thuc_te
    FROM public.phieu_dat pd
    WHERE pd.trang_thai = 'DA_DAT'
      AND NOT EXISTS (
          SELECT 1
          FROM public.thanh_toan tt
          WHERE tt.ma_phieu = pd.ma_phieu
      )
),

-- ============================================================
-- NV11: PHONG DANG BAO TRI
-- Mong doi: 1 phong
-- ============================================================

nv11 AS (
    SELECT COUNT(*) AS thuc_te
    FROM public.phong p
    WHERE p.trang_thai = 'BAO_TRI'
      AND NOT EXISTS (
          SELECT 1
          FROM public.phieu_dat pd
          WHERE pd.ma_phong = p.ma_phong
            AND pd.trang_thai IN ('DA_DAT', 'DA_NHAN')
      )
),

-- ============================================================
-- NV12: PHIEU CO NHAT KY THAY DOI TRANG THAI
-- Mong doi: 25 phieu
-- ============================================================

nv12 AS (
    SELECT COUNT(*) AS thuc_te
    FROM public.phieu_dat pd
    WHERE pd.trang_thai IN (
        'DA_NHAN', 'DA_TRA', 'DA_HUY'
    )
    AND EXISTS (
        SELECT 1
        FROM public.nhat_ky_trang_thai nk
        WHERE nk.ma_phieu = pd.ma_phieu
    )
),

-- ============================================================
-- TONG HOP KET QUA
-- ============================================================

ket_qua AS (
    SELECT
        'NV01' AS ma_test,
        'Dat phong thanh cong' AS noi_dung,
        thuc_te,
        5 AS mong_doi
    FROM nv01

    UNION ALL
    SELECT 'NV02', 'Khach da nhan phong',
           thuc_te, 5 FROM nv02

    UNION ALL
    SELECT 'NV03', 'Khach da tra phong',
           thuc_te, 15 FROM nv03

    UNION ALL
    SELECT 'NV04', 'Khach huy dat phong',
           thuc_te, 5 FROM nv04

    UNION ALL
    SELECT 'NV05', 'Hai lich dat phong lien ke',
           thuc_te, 1 FROM nv05

    UNION ALL
    SELECT 'NV06', 'Dat lai phong sau khi huy',
           thuc_te, 5 FROM nv06

    UNION ALL
    SELECT 'NV07', 'Su dung nhieu dich vu',
           thuc_te, 10 FROM nv07

    UNION ALL
    SELECT 'NV08', 'Dang o chua su dung dich vu',
           thuc_te, 5 FROM nv08

    UNION ALL
    SELECT 'NV09', 'Thanh toan nhieu lan',
           thuc_te, 5 FROM nv09

    UNION ALL
    SELECT 'NV10', 'Da dat chua thanh toan',
           thuc_te, 5 FROM nv10

    UNION ALL
    SELECT 'NV11', 'Phong dang bao tri',
           thuc_te, 1 FROM nv11

    UNION ALL
    SELECT 'NV12', 'Phieu co nhat ky trang thai',
           thuc_te, 25 FROM nv12
)

SELECT
    ma_test,
    noi_dung,
    thuc_te,
    mong_doi,
    CASE
        WHEN thuc_te = mong_doi THEN 'PASS'
        ELSE 'FAIL'
    END AS ket_qua
FROM ket_qua

UNION ALL

SELECT
    'TOTAL',
    'PASS: '
        || COUNT(*) FILTER (
            WHERE thuc_te = mong_doi
        )
        || '/12 - FAIL: '
        || COUNT(*) FILTER (
            WHERE thuc_te <> mong_doi
        ),
    COUNT(*) FILTER (
        WHERE thuc_te = mong_doi
    ),
    12,
    CASE
        WHEN COUNT(*) = 12
         AND BOOL_AND(thuc_te = mong_doi)
        THEN 'PASS'
        ELSE 'FAIL'
    END
FROM ket_qua

ORDER BY ma_test;

-- ============================================================
-- END OF FILE
-- ============================================================
