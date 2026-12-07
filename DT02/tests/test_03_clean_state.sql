
-- ============================================================
-- DT02: DAT PHONG KHACH SAN
-- File: test_03_clean_state.sql
-- Schema: v0.2
-- PostgreSQL 18
-- Muc dich: Kiem tra du lieu sau khi kiem thu rang buoc
-- ============================================================

SELECT 'khach_hang' AS ten_bang, COUNT(*) AS so_ban_ghi
FROM public.khach_hang

UNION ALL

SELECT 'loai_phong', COUNT(*)
FROM public.loai_phong

UNION ALL

SELECT 'phong', COUNT(*)
FROM public.phong

UNION ALL

SELECT 'phieu_dat', COUNT(*)
FROM public.phieu_dat

UNION ALL

SELECT 'dich_vu', COUNT(*)
FROM public.dich_vu

UNION ALL

SELECT 'su_dung_dich_vu', COUNT(*)
FROM public.su_dung_dich_vu

UNION ALL

SELECT 'thanh_toan', COUNT(*)
FROM public.thanh_toan

UNION ALL

SELECT 'nhat_ky_trang_thai', COUNT(*)
FROM public.nhat_ky_trang_thai

ORDER BY ten_bang;
