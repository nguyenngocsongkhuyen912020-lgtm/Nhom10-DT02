
-- ============================================================
-- DE TAI DT02: DAT PHONG KHACH SAN
-- Mon hoc: He quan tri co so du lieu
-- File: 02_seed_data.sql
-- Phu trach: Quach Hoang Thu An
-- Phien ban du lieu: v0.1
-- Tuong thich schema: v0.2
-- He quan tri: PostgreSQL 18
-- ============================================================

BEGIN;

SET LOCAL search_path TO public;
SET LOCAL TIME ZONE 'Asia/Ho_Chi_Minh';
SET LOCAL client_min_messages TO notice;

-- ============================================================
-- 1. KIEM TRA TRANG THAI CO SO DU LIEU
-- ============================================================

LOCK TABLE
    khach_hang,
    loai_phong,
    phong,
    dich_vu,
    phieu_dat,
    su_dung_dich_vu,
    thanh_toan,
    nhat_ky_trang_thai
IN SHARE ROW EXCLUSIVE MODE;

DO $$
BEGIN
    IF current_database() <> 'dt02_hotel' THEN
        RAISE EXCEPTION
            'Sai co so du lieu. Can ket noi dt02_hotel.';
    END IF;

    IF EXISTS (SELECT 1 FROM khach_hang)
        OR EXISTS (SELECT 1 FROM loai_phong)
        OR EXISTS (SELECT 1 FROM phong)
        OR EXISTS (SELECT 1 FROM dich_vu)
        OR EXISTS (SELECT 1 FROM phieu_dat)
        OR EXISTS (SELECT 1 FROM su_dung_dich_vu)
        OR EXISTS (SELECT 1 FROM thanh_toan)
        OR EXISTS (SELECT 1 FROM nhat_ky_trang_thai)
    THEN
        RAISE EXCEPTION
            'CSDL da co du lieu. Dung seed de tranh trung lap.';
    END IF;

    RAISE NOTICE 'PASS: Co so du lieu dang trong.';
END $$;

-- ============================================================
-- 2. DU LIEU KHACH HANG: 20 BAN GHI
-- ============================================================

INSERT INTO khach_hang (
    ho_ten,
    cccd,
    so_dien_thoai,
    email,
    dia_chi,
    ngay_tao
)
SELECT
    'Khach hang mau ' || LPAD(i::TEXT, 2, '0'),
    '000000000' || LPAD(i::TEXT, 3, '0'),
    '00000000' || LPAD(i::TEXT, 2, '0'),
    'khach' || LPAD(i::TEXT, 2, '0')
        || '@example.com',
    CASE i % 5
        WHEN 0 THEN 'Da Nang'
        WHEN 1 THEN 'Ha Noi'
        WHEN 2 THEN 'TP. Ho Chi Minh'
        WHEN 3 THEN 'Hue'
        ELSE 'Quang Nam'
    END,
    CURRENT_DATE - INTERVAL '90 days'
FROM generate_series(1, 20) AS g(i);

-- ============================================================
-- 3. DU LIEU LOAI PHONG: 4 BAN GHI
-- ============================================================

INSERT INTO loai_phong (
    ten_loai,
    suc_chua,
    don_gia,
    mo_ta
)
VALUES
    ('Standard', 2, 450000,
        'Phong tieu chuan'),
    ('Superior', 2, 650000,
        'Phong nang cao'),
    ('Deluxe', 3, 850000,
        'Phong cao cap'),
    ('Suite', 4, 1500000,
        'Phong hang sang');

-- ============================================================
-- 4. DU LIEU PHONG: 20 BAN GHI
-- ============================================================

INSERT INTO phong (
    so_phong,
    ma_loai,
    tang,
    trang_thai,
    ghi_chu
)
SELECT
    (v.tang * 100 + g.i)::TEXT,
    lp.ma_loai,
    v.tang,
    CASE
        WHEN v.tang = 4 AND g.i = 5
            THEN 'BAO_TRI'
        ELSE 'TRONG'
    END,
    CASE
        WHEN v.tang = 4 AND g.i = 5
            THEN 'Bao tri dinh ky'
        ELSE NULL
    END
FROM (
    VALUES
        (1, 'Standard'),
        (2, 'Superior'),
        (3, 'Deluxe'),
        (4, 'Suite')
) AS v(tang, ten_loai)
JOIN loai_phong lp
    ON lp.ten_loai = v.ten_loai
CROSS JOIN generate_series(1, 5) AS g(i);

-- ============================================================
-- 5. DU LIEU DICH VU: 8 BAN GHI
-- ============================================================

INSERT INTO dich_vu (
    ten_dv,
    don_vi_tinh,
    don_gia,
    mo_ta
)
VALUES
    ('An sang', 'Suat', 100000,
        'Bua sang tai khach san'),
    ('Giat la', 'Kg', 50000,
        'Dich vu giat quan ao'),
    ('Dua don san bay', 'Luot', 250000,
        'Xe dua don khach'),
    ('Thue xe may', 'Ngay', 150000,
        'Thue xe may theo ngay'),
    ('Spa', 'Luot', 350000,
        'Dich vu cham soc thu gian'),
    ('Minibar', 'San pham', 40000,
        'Do an va nuoc uong'),
    ('An toi', 'Suat', 200000,
        'Bua toi tai nha hang'),
    ('Thue phong hop', 'Gio', 500000,
        'Dich vu phong hop');

-- ============================================================
-- 6. DU LIEU PHIEU DAT: 30 BAN GHI
-- ============================================================

WITH du_lieu AS (
    SELECT
        i,
        CASE
            WHEN i <= 15 THEN 'DA_TRA'
            WHEN i <= 20 THEN 'DA_NHAN'
            WHEN i <= 25 THEN 'DA_DAT'
            ELSE 'DA_HUY'
        END AS trang_thai,

        CASE
            WHEN i <= 15 THEN
                CURRENT_DATE - 60 + (i - 1) * 3
            WHEN i <= 20 THEN
                CURRENT_DATE - 1
            ELSE
                CURRENT_DATE + 5
        END AS ngay_nhan,

        CASE
            WHEN i <= 15 THEN
                CURRENT_DATE - 58 + (i - 1) * 3
            WHEN i <= 20 THEN
                CURRENT_DATE + 2
            ELSE
                CURRENT_DATE + 8
        END AS ngay_tra,

        CASE
            -- Hai lich lien ke tren phong 101
            WHEN i IN (1, 2) THEN '101'

            -- Cac phieu da tra con lai
            WHEN i <= 15 THEN
                (200 + ((i - 3) % 5) + 1)::TEXT

            -- Nam phong dang co khach
            WHEN i <= 20 THEN
                (100 + i - 15)::TEXT

            -- Lich tuong lai va lich da huy
            WHEN i <= 25 THEN
                (300 + i - 20)::TEXT
            ELSE
                (300 + i - 25)::TEXT
        END AS so_phong
    FROM generate_series(1, 30) AS g(i)
),
lich AS (
    SELECT
        i,
        trang_thai,
        so_phong,
        CASE
            WHEN i = 2 THEN CURRENT_DATE - 58
            ELSE ngay_nhan
        END AS ngay_nhan,
        CASE
            WHEN i = 2 THEN CURRENT_DATE - 56
            ELSE ngay_tra
        END AS ngay_tra
    FROM du_lieu
)
INSERT INTO phieu_dat (
    ma_kh,
    ma_phong,
    ngay_dat,
    ngay_nhan,
    ngay_tra,
    so_khach,
    don_gia_phong,
    thoi_gian_nhan,
    thoi_gian_tra,
    trang_thai,
    ghi_chu
)
SELECT
    kh.ma_kh,
    p.ma_phong,
    (l.ngay_nhan - 7) + TIME '09:00',
    l.ngay_nhan,
    l.ngay_tra,
    1 + (l.i % lp.suc_chua),
    lp.don_gia,

    CASE
        WHEN l.trang_thai IN ('DA_NHAN', 'DA_TRA')
            THEN l.ngay_nhan + TIME '14:00'
        ELSE NULL
    END,

    CASE
        WHEN l.trang_thai = 'DA_TRA'
            THEN l.ngay_tra + TIME '11:00'
        ELSE NULL
    END,

    l.trang_thai,
    'SEED-PD-' || LPAD(l.i::TEXT, 2, '0')

FROM lich l
JOIN khach_hang kh
    ON kh.cccd = '000000000'
        || LPAD(
            (((l.i - 1) % 20) + 1)::TEXT,
            3,
            '0'
        )
JOIN phong p
    ON p.so_phong = l.so_phong
JOIN loai_phong lp
    ON lp.ma_loai = p.ma_loai
ORDER BY l.i;

-- Dieu chinh thoi diem dat lai sau khi lich cu bi huy
UPDATE phieu_dat
SET ngay_dat = (ngay_nhan - 3) + TIME '09:00'
WHERE ghi_chu IN (
    'SEED-PD-21', 'SEED-PD-22', 'SEED-PD-23',
    'SEED-PD-24', 'SEED-PD-25'
);

-- Dong bo trang thai phong voi phieu da nhan
UPDATE phong p
SET trang_thai = 'DANG_O'
WHERE EXISTS (
    SELECT 1
    FROM phieu_dat pd
    WHERE pd.ma_phong = p.ma_phong
      AND pd.trang_thai = 'DA_NHAN'
);

-- ============================================================
-- 7. DU LIEU SU DUNG DICH VU: 25 BAN GHI
-- ============================================================

WITH du_lieu AS (
    SELECT
        i,
        CASE
            WHEN i <= 15 THEN i
            ELSE i - 15
        END AS so_phieu,

        CASE i % 8
            WHEN 0 THEN 'An sang'
            WHEN 1 THEN 'Giat la'
            WHEN 2 THEN 'Dua don san bay'
            WHEN 3 THEN 'Thue xe may'
            WHEN 4 THEN 'Spa'
            WHEN 5 THEN 'Minibar'
            WHEN 6 THEN 'An toi'
            ELSE 'Thue phong hop'
        END AS ten_dv

    FROM generate_series(1, 25) AS g(i)
)
INSERT INTO su_dung_dich_vu (
    ma_phieu,
    ma_dv,
    so_luong,
    don_gia,
    thoi_gian_sd,
    ghi_chu
)
SELECT
    pd.ma_phieu,
    dv.ma_dv,
    1 + (d.i % 2),
    dv.don_gia,
    pd.thoi_gian_nhan + INTERVAL '4 hours',
    'SEED-SD-' || LPAD(d.i::TEXT, 2, '0')
FROM du_lieu d
JOIN phieu_dat pd
    ON pd.ghi_chu = 'SEED-PD-'
        || LPAD(d.so_phieu::TEXT, 2, '0')
JOIN dich_vu dv
    ON dv.ten_dv = d.ten_dv;

-- ============================================================
-- 8. DU LIEU THANH TOAN: 20 BAN GHI
-- ============================================================

-- 8.1. Tinh tong chi phi cua 15 phieu da tra
-- Nam phieu dau thanh toan 2 lan.
-- Muoi phieu con lai thanh toan 1 lan.

WITH chi_phi AS (
    SELECT
        pd.ma_phieu,
        pd.ghi_chu,
        pd.ngay_dat,
        pd.thoi_gian_tra,
        (
            (pd.ngay_tra - pd.ngay_nhan)
            * pd.don_gia_phong
            + COALESCE((
                SELECT SUM(sd.so_luong * sd.don_gia)
                FROM su_dung_dich_vu sd
                WHERE sd.ma_phieu = pd.ma_phieu
            ), 0)
        ) AS tong_tien,

        RIGHT(pd.ghi_chu, 2)::INTEGER AS stt

    FROM phieu_dat pd
    WHERE pd.trang_thai = 'DA_TRA'
)
INSERT INTO thanh_toan (
    ma_phieu,
    so_tien,
    phuong_thuc,
    thoi_gian_tt,
    ghi_chu
)
SELECT
    ma_phieu,
    CASE
        WHEN stt <= 5 THEN ROUND(tong_tien * 0.3, 2)
        ELSE tong_tien
    END,
    CASE stt % 3
        WHEN 0 THEN 'TIEN_MAT'
        WHEN 1 THEN 'CHUYEN_KHOAN'
        ELSE 'THE'
    END,
    CASE
        WHEN stt <= 5 THEN ngay_dat
        ELSE thoi_gian_tra
    END,
    CASE
        WHEN stt <= 5 THEN 'Dat coc 30%'
        ELSE 'Thanh toan toan bo'
    END
FROM chi_phi;

-- 8.2. Thanh toan phan con lai cua 5 phieu dau

WITH chi_phi AS (
    SELECT
        pd.ma_phieu,
        pd.thoi_gian_tra,
        (
            (pd.ngay_tra - pd.ngay_nhan)
            * pd.don_gia_phong
            + COALESCE((
                SELECT SUM(sd.so_luong * sd.don_gia)
                FROM su_dung_dich_vu sd
                WHERE sd.ma_phieu = pd.ma_phieu
            ), 0)
        ) AS tong_tien
    FROM phieu_dat pd
    WHERE pd.ghi_chu IN (
        'SEED-PD-01',
        'SEED-PD-02',
        'SEED-PD-03',
        'SEED-PD-04',
        'SEED-PD-05'
    )
)
INSERT INTO thanh_toan (
    ma_phieu,
    so_tien,
    phuong_thuc,
    thoi_gian_tt,
    ghi_chu
)
SELECT
    cp.ma_phieu,
    cp.tong_tien - (
        SELECT SUM(tt.so_tien)
        FROM thanh_toan tt
        WHERE tt.ma_phieu = cp.ma_phieu
    ),
    'CHUYEN_KHOAN',
    cp.thoi_gian_tra,
    'Thanh toan phan con lai'
FROM chi_phi cp;

-- ============================================================
-- 9. DU LIEU NHAT KY TRANG THAI: 40 BAN GHI
-- ============================================================

-- 9.1. DA_DAT -> DA_NHAN: 20 ban ghi

INSERT INTO nhat_ky_trang_thai (
    ma_phieu,
    trang_thai_cu,
    trang_thai_moi,
    thoi_gian,
    nguoi_thay_doi,
    ghi_chu
)
SELECT
    ma_phieu,
    'DA_DAT',
    'DA_NHAN',
    thoi_gian_nhan,
    'seed_demo',
    'Khach nhan phong'
FROM phieu_dat
WHERE trang_thai IN ('DA_NHAN', 'DA_TRA');

-- 9.2. DA_NHAN -> DA_TRA: 15 ban ghi

INSERT INTO nhat_ky_trang_thai (
    ma_phieu,
    trang_thai_cu,
    trang_thai_moi,
    thoi_gian,
    nguoi_thay_doi,
    ghi_chu
)
SELECT
    ma_phieu,
    'DA_NHAN',
    'DA_TRA',
    thoi_gian_tra,
    'seed_demo',
    'Khach tra phong'
FROM phieu_dat
WHERE trang_thai = 'DA_TRA';

-- 9.3. DA_DAT -> DA_HUY: 5 ban ghi

INSERT INTO nhat_ky_trang_thai (
    ma_phieu,
    trang_thai_cu,
    trang_thai_moi,
    thoi_gian,
    nguoi_thay_doi,
    ghi_chu
)
SELECT
    ma_phieu,
    'DA_DAT',
    'DA_HUY',
    ngay_dat + INTERVAL '1 day',
    'seed_demo',
    'Khach huy dat phong'
FROM phieu_dat
WHERE trang_thai = 'DA_HUY';

-- ============================================================
-- 10. KIEM TRA VA KET THUC GIAO DICH
-- ============================================================

DO $$
BEGIN
    IF (SELECT COUNT(*) FROM khach_hang) <> 20
        OR (SELECT COUNT(*) FROM loai_phong) <> 4
        OR (SELECT COUNT(*) FROM phong) <> 20
        OR (SELECT COUNT(*) FROM dich_vu) <> 8
        OR (SELECT COUNT(*) FROM phieu_dat) <> 30
        OR (SELECT COUNT(*) FROM su_dung_dich_vu) <> 25
        OR (SELECT COUNT(*) FROM thanh_toan) <> 20
        OR (SELECT COUNT(*) FROM nhat_ky_trang_thai) <> 40
    THEN
        RAISE EXCEPTION
            'So luong du lieu khong dung ke hoach.';
    END IF;

    -- Kiem tra suc chua phong
    IF EXISTS (
        SELECT 1
        FROM phieu_dat pd
        JOIN phong p
            ON p.ma_phong = pd.ma_phong
        JOIN loai_phong lp
            ON lp.ma_loai = p.ma_loai
        WHERE pd.so_khach > lp.suc_chua
    ) THEN
        RAISE EXCEPTION 'Phat hien vuot suc chua.';
    END IF;

    -- Kiem tra khong dat phong bao tri
    IF EXISTS (
        SELECT 1
        FROM phieu_dat pd
        JOIN phong p
            ON p.ma_phong = pd.ma_phong
        WHERE p.trang_thai = 'BAO_TRI'
          AND pd.trang_thai <> 'DA_HUY'
    ) THEN
        RAISE EXCEPTION 'Phat hien dat phong bao tri.';
    END IF;

    RAISE NOTICE 'PASS: Khach hang = 20';
    RAISE NOTICE 'PASS: Loai phong = 4';
    RAISE NOTICE 'PASS: Phong = 20';
    RAISE NOTICE 'PASS: Dich vu = 8';
    RAISE NOTICE 'PASS: Phieu dat = 30';
    RAISE NOTICE 'PASS: Su dung dich vu = 25';
    RAISE NOTICE 'PASS: Thanh toan = 20';
    RAISE NOTICE 'PASS: Nhat ky trang thai = 40';
    RAISE NOTICE 'TONG SO BAN GHI = 167';
    RAISE NOTICE 'SEED DATA V0.1: SUCCESS';
END $$;

COMMIT;

-- ============================================================
-- END OF FILE
-- ============================================================
