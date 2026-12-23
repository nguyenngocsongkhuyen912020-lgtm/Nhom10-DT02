-- ============================================================
-- DE TAI DT02: DAT PHONG KHACH SAN
-- File: 02_data.sql
-- Tac gia: Gia Bao
-- PostgreSQL 18
-- ============================================================

BEGIN;

-- ============================================================
-- 1. KHACH HANG: 40 dong (ma_kh tu 1 den 40)
-- ============================================================
INSERT INTO khach_hang (ho_ten, cccd, so_dien_thoai, email, dia_chi, ngay_tao)
SELECT
    'Khach hang ' || LPAD(i::TEXT, 2, '0'),
    '048090000' || LPAD(i::TEXT, 3, '0'),     -- Du 12 chu so theo rang buoc CCCD
    '09050000' || LPAD(i::TEXT, 2, '0'),
    'khach' || LPAD(i::TEXT, 2, '0') || '@example.com',
    CASE i % 5
        WHEN 0 THEN 'Da Nang'
        WHEN 1 THEN 'Ha Noi'
        WHEN 2 THEN 'TP. Ho Chi Minh'
        WHEN 3 THEN 'Hue'
        ELSE 'Quang Nam'
    END,
    CURRENT_DATE - INTERVAL '180 days'
FROM generate_series(1, 40) AS i;

-- ============================================================
-- 2. LOAI PHONG: 4 dong (ma_loai tu 1 den 4)
-- ============================================================
INSERT INTO loai_phong (ten_loai, suc_chua, don_gia, mo_ta)
VALUES
    ('Standard', 2,  450000, 'Phong tieu chuan'),
    ('Superior', 2,  650000, 'Phong nang cao'),
    ('Deluxe',   3,  850000, 'Phong cao cap'),
    ('Suite',    4, 1500000, 'Phong hang sang');

-- ============================================================
-- 3. PHONG: 25 dong (ma_phong tu 1 den 25; phong 505 dang BAO_TRI)
-- ============================================================
INSERT INTO phong (so_phong, ma_loai, tang, trang_thai, ghi_chu)
VALUES
    ('101', 1, 1, 'TRONG', NULL),   ('102', 1, 1, 'TRONG', NULL),
    ('103', 1, 1, 'TRONG', NULL),   ('104', 1, 1, 'TRONG', NULL),
    ('105', 1, 1, 'TRONG', NULL),

    ('201', 2, 2, 'TRONG', NULL),   ('202', 2, 2, 'TRONG', NULL),
    ('203', 2, 2, 'TRONG', NULL),   ('204', 2, 2, 'TRONG', NULL),
    ('205', 2, 2, 'TRONG', NULL),

    ('301', 3, 3, 'TRONG', NULL),   ('302', 3, 3, 'TRONG', NULL),
    ('303', 3, 3, 'TRONG', NULL),   ('304', 3, 3, 'TRONG', NULL),
    ('305', 3, 3, 'TRONG', NULL),

    ('401', 3, 4, 'TRONG', NULL),   ('402', 3, 4, 'TRONG', NULL),
    ('403', 3, 4, 'TRONG', NULL),   ('404', 3, 4, 'TRONG', NULL),
    ('405', 3, 4, 'TRONG', NULL),

    ('501', 4, 5, 'TRONG', NULL),   ('502', 4, 5, 'TRONG', NULL),
    ('503', 4, 5, 'TRONG', NULL),   ('504', 4, 5, 'TRONG', NULL),
    ('505', 4, 5, 'BAO_TRI', 'Bao tri dinh ky');

-- ============================================================
-- 4. DICH VU: 20 dong (ma_dv tu 1 den 20)
-- ============================================================
INSERT INTO dich_vu (ten_dv, don_vi_tinh, don_gia, mo_ta)
VALUES
    ('An sang',          'Suat',     100000, 'Bua sang tai khach san'),
    ('Giat la',          'Kg',        50000, 'Dich vu giat quan ao'),
    ('Dua don san bay',  'Luot',     250000, 'Xe dua don san bay'),
    ('Thue xe may',      'Ngay',     150000, 'Thue xe may theo ngay'),
    ('Spa',              'Luot',     350000, 'Dich vu cham soc thu gian'),
    ('Minibar',          'San pham',  40000, 'Do an va nuoc uong trong phong'),
    ('An toi',           'Suat',     200000, 'Bua toi tai nha hang'),
    ('Thue phong hop',   'Gio',      500000, 'Dich vu phong hop'),
    ('An trua',          'Suat',     180000, 'Bua trua tai nha hang'),
    ('Giat kho',         'Bo',       120000, 'Giat kho trang phuc cao cap'),
    ('Dua don ga tau',   'Luot',     150000, 'Xe dua don nha ga'),
    ('Thue xe dap',      'Ngay',      80000, 'Thue xe dap dao pho'),
    ('Ve be boi',        'Luot',      90000, 'Su dung be boi'),
    ('Phong gym',        'Luot',      70000, 'Phong tap the hinh'),
    ('Massage chan',     'Luot',     220000, 'Thu gian chan 45 phut'),
    ('Trang tri phong',  'Lan',      400000, 'Trang tri ky niem'),
    ('Giuong phu',       'Dem',      300000, 'Bo sung giuong phu'),
    ('Tra chieu',        'Set',      160000, 'Set tra chieu va banh ngot'),
    ('Ca phe sang',      'Ly',        55000, 'Ca phe phuc vu tai phong'),
    ('In an tai lieu',   'Lan',       30000, 'Ho tro in an');

-- ============================================================
-- 5. PHIEU DAT: 220 dong (tach rieng tung trang thai cho de doc)
-- ============================================================

-- 5.1. 160 phieu DA_TRA: 20 phong dau (ma_phong 1..20) x 8 dot (k = 1..8)
--      Moi dot o 3 dem, cach nhau 10 ngay nen khong bao gio trung lich.
--      Rieng phong 101 (ma_phong = 1) dot 2 dat lien ke dot 1 de test quy tac R6.
INSERT INTO phieu_dat (
    ma_kh, ma_phong, ngay_dat, ngay_nhan, ngay_tra,
    so_khach, don_gia_phong, thoi_gian_nhan, thoi_gian_tra, trang_thai, ghi_chu
)
SELECT
    ((p.ma_phong * 8 + k) % 35) + 1,
    p.ma_phong,
    (CURRENT_DATE - 155 + (k - 1) * 10) + TIME '09:00',
    CASE
        WHEN p.ma_phong = 1 AND k = 2 THEN CURRENT_DATE - 147
        ELSE CURRENT_DATE - 150 + (k - 1) * 10
    END,
    CASE
        WHEN p.ma_phong = 1 AND k = 2 THEN CURRENT_DATE - 144
        ELSE CURRENT_DATE - 147 + (k - 1) * 10
    END,
    1 + (k % lp.suc_chua),
    lp.don_gia,
    CASE
        WHEN p.ma_phong = 1 AND k = 2 THEN (CURRENT_DATE - 147) + TIME '14:00'
        ELSE (CURRENT_DATE - 150 + (k - 1) * 10) + TIME '14:00'
    END,
    CASE
        WHEN p.ma_phong = 1 AND k = 2 THEN (CURRENT_DATE - 144) + TIME '11:00'
        ELSE (CURRENT_DATE - 147 + (k - 1) * 10) + TIME '11:00'
    END,
    'DA_TRA',
    'Phieu da tra - phong ' || p.so_phong || ' dot ' || k
FROM phong p
JOIN loai_phong lp ON lp.ma_loai = p.ma_loai
CROSS JOIN generate_series(1, 8) AS k
WHERE p.ma_phong BETWEEN 1 AND 20;

-- 5.2. 10 phieu DA_NHAN: 10 phong dau (ma_phong 1..10) dang co khach o
INSERT INTO phieu_dat (
    ma_kh, ma_phong, ngay_dat, ngay_nhan, ngay_tra,
    so_khach, don_gia_phong, thoi_gian_nhan, thoi_gian_tra, trang_thai, ghi_chu
)
SELECT
    p.ma_phong,
    p.ma_phong,
    (CURRENT_DATE - 6) + TIME '09:00',
    CURRENT_DATE - 1,
    CURRENT_DATE + 2,
    1,
    lp.don_gia,
    (CURRENT_DATE - 1) + TIME '14:00',
    NULL,
    'DA_NHAN',
    'Khach dang o - phong ' || p.so_phong
FROM phong p
JOIN loai_phong lp ON lp.ma_loai = p.ma_loai
WHERE p.ma_phong BETWEEN 1 AND 10;

-- 5.3. 30 phieu DA_DAT trong tuong lai (10 phieu sau 5 ngay + 20 phieu sau 20 ngay)
INSERT INTO phieu_dat (
    ma_kh, ma_phong, ngay_dat, ngay_nhan, ngay_tra,
    so_khach, don_gia_phong, thoi_gian_nhan, thoi_gian_tra, trang_thai, ghi_chu
)
SELECT
    p.ma_phong,
    p.ma_phong,
    CURRENT_DATE + TIME '09:00',
    CURRENT_DATE + 5,
    CURRENT_DATE + 8,
    2,
    lp.don_gia,
    NULL,
    NULL,
    'DA_DAT',
    'Dat truoc 5 ngay - phong ' || p.so_phong
FROM phong p
JOIN loai_phong lp ON lp.ma_loai = p.ma_loai
WHERE p.ma_phong BETWEEN 11 AND 20;

INSERT INTO phieu_dat (
    ma_kh, ma_phong, ngay_dat, ngay_nhan, ngay_tra,
    so_khach, don_gia_phong, thoi_gian_nhan, thoi_gian_tra, trang_thai, ghi_chu
)
SELECT
    p.ma_phong + 10,
    p.ma_phong,
    CURRENT_DATE + TIME '10:00',
    CURRENT_DATE + 20,
    CURRENT_DATE + 23,
    2,
    lp.don_gia,
    NULL,
    NULL,
    'DA_DAT',
    'Dat truoc 20 ngay - phong ' || p.so_phong
FROM phong p
JOIN loai_phong lp ON lp.ma_loai = p.ma_loai
WHERE p.ma_phong BETWEEN 1 AND 20;

-- 5.4. 20 phieu DA_HUY: trung khoang ngay [D+20, D+23) de test quy tac R7 (phieu huy khong tinh trung lich)
INSERT INTO phieu_dat (
    ma_kh, ma_phong, ngay_dat, ngay_nhan, ngay_tra,
    so_khach, don_gia_phong, thoi_gian_nhan, thoi_gian_tra, trang_thai, ghi_chu
)
SELECT
    p.ma_phong + 20,
    p.ma_phong,
    (CURRENT_DATE - 3) + TIME '09:00',
    CURRENT_DATE + 20,
    CURRENT_DATE + 23,
    1,
    lp.don_gia,
    NULL,
    NULL,
    'DA_HUY',
    'Phieu da huy - phong ' || p.so_phong
FROM phong p
JOIN loai_phong lp ON lp.ma_loai = p.ma_loai
WHERE p.ma_phong BETWEEN 1 AND 20;

-- 5.5. Cap nhat trang thai phong DANG_O cho 10 phong dang co khach
UPDATE phong
SET trang_thai = 'DANG_O'
WHERE ma_phong IN (
    SELECT ma_phong FROM phieu_dat WHERE trang_thai = 'DA_NHAN'
);

-- ============================================================
-- 6. SU DUNG DICH VU: 240 dong
-- ============================================================

-- 6.1. Lan 1: moi phieu DA_TRA hoac DA_NHAN (170 phieu) dung 1 dich vu
INSERT INTO su_dung_dich_vu (ma_phieu, ma_dv, so_luong, don_gia, thoi_gian_sd, ghi_chu)
SELECT
    pd.ma_phieu,
    dv.ma_dv,
    1 + (pd.ma_phieu % 3),
    dv.don_gia,
    pd.thoi_gian_nhan + INTERVAL '4 hours',
    'Dich vu lan 1'
FROM phieu_dat pd
JOIN dich_vu dv ON dv.ma_dv = ((pd.ma_phieu - 1) % 20) + 1
WHERE pd.trang_thai IN ('DA_TRA', 'DA_NHAN');

-- 6.2. Lan 2: 70 phieu DA_TRA dau tien dung them 1 dich vu nua
INSERT INTO su_dung_dich_vu (ma_phieu, ma_dv, so_luong, don_gia, thoi_gian_sd, ghi_chu)
SELECT
    pd.ma_phieu,
    dv.ma_dv,
    1,
    dv.don_gia,
    pd.thoi_gian_nhan + INTERVAL '1 day',
    'Dich vu lan 2'
FROM phieu_dat pd
JOIN dich_vu dv ON dv.ma_dv = ((pd.ma_phieu + 4) % 20) + 1
WHERE pd.ma_phieu <= 70;

-- ============================================================
-- 7. THANH TOAN: 210 dong (cho 160 phieu DA_TRA)
-- ============================================================

-- 7.1. 110 phieu (ma_phieu 51..160): thanh toan 1 lan toan bo
INSERT INTO thanh_toan (ma_phieu, so_tien, phuong_thuc, thoi_gian_tt, ghi_chu)
SELECT
    pd.ma_phieu,
    (pd.ngay_tra - pd.ngay_nhan) * pd.don_gia_phong
        + COALESCE((SELECT SUM(sd.so_luong * sd.don_gia) FROM su_dung_dich_vu sd WHERE sd.ma_phieu = pd.ma_phieu), 0),
    CASE pd.ma_phieu % 3
        WHEN 0 THEN 'TIEN_MAT'
        WHEN 1 THEN 'CHUYEN_KHOAN'
        ELSE 'THE'
    END,
    pd.thoi_gian_tra,
    'Thanh toan toan bo'
FROM phieu_dat pd
WHERE pd.trang_thai = 'DA_TRA'
  AND pd.ma_phieu > 50;

-- 7.2. 50 phieu dau (ma_phieu 1..50): dat coc truoc 30%
INSERT INTO thanh_toan (ma_phieu, so_tien, phuong_thuc, thoi_gian_tt, ghi_chu)
SELECT
    pd.ma_phieu,
    ROUND((
        (pd.ngay_tra - pd.ngay_nhan) * pd.don_gia_phong
        + COALESCE((SELECT SUM(sd.so_luong * sd.don_gia) FROM su_dung_dich_vu sd WHERE sd.ma_phieu = pd.ma_phieu), 0)
    ) * 0.3, 2),
    'CHUYEN_KHOAN',
    pd.ngay_dat,
    'Dat coc 30%'
FROM phieu_dat pd
WHERE pd.trang_thai = 'DA_TRA'
  AND pd.ma_phieu <= 50;

-- 7.3. 50 phieu dau (ma_phieu 1..50): thanh toan phan con lai khi tra phong
INSERT INTO thanh_toan (ma_phieu, so_tien, phuong_thuc, thoi_gian_tt, ghi_chu)
SELECT
    pd.ma_phieu,
    (
        (pd.ngay_tra - pd.ngay_nhan) * pd.don_gia_phong
        + COALESCE((SELECT SUM(sd.so_luong * sd.don_gia) FROM su_dung_dich_vu sd WHERE sd.ma_phieu = pd.ma_phieu), 0)
    ) - (SELECT SUM(tt.so_tien) FROM thanh_toan tt WHERE tt.ma_phieu = pd.ma_phieu),
    'TIEN_MAT',
    pd.thoi_gian_tra,
    'Thanh toan phan con lai'
FROM phieu_dat pd
WHERE pd.trang_thai = 'DA_TRA'
  AND pd.ma_phieu <= 50;

-- ============================================================
-- 8. NHAT KY TRANG THAI: 350 dong
-- ============================================================

-- DA_DAT -> DA_NHAN (170 dong)
INSERT INTO nhat_ky_trang_thai (ma_phieu, trang_thai_cu, trang_thai_moi, thoi_gian, nguoi_thay_doi, ghi_chu)
SELECT ma_phieu, 'DA_DAT', 'DA_NHAN', thoi_gian_nhan, 'seed_bao', 'Khach nhan phong'
FROM phieu_dat
WHERE trang_thai IN ('DA_NHAN', 'DA_TRA');

-- DA_NHAN -> DA_TRA (160 dong)
INSERT INTO nhat_ky_trang_thai (ma_phieu, trang_thai_cu, trang_thai_moi, thoi_gian, nguoi_thay_doi, ghi_chu)
SELECT ma_phieu, 'DA_NHAN', 'DA_TRA', thoi_gian_tra, 'seed_bao', 'Khach tra phong'
FROM phieu_dat
WHERE trang_thai = 'DA_TRA';

-- DA_DAT -> DA_HUY (20 dong)
INSERT INTO nhat_ky_trang_thai (ma_phieu, trang_thai_cu, trang_thai_moi, thoi_gian, nguoi_thay_doi, ghi_chu)
SELECT ma_phieu, 'DA_DAT', 'DA_HUY', ngay_dat + INTERVAL '1 day', 'seed_bao', 'Khach huy phong'
FROM phieu_dat
WHERE trang_thai = 'DA_HUY';

COMMIT;
