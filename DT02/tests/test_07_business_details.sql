
-- ============================================================
-- DT02: DAT PHONG KHACH SAN
-- File: test_07_business_details.sql
-- Muc dich: Minh chung chi tiet nghiep vu
-- ============================================================

-- ============================================================
-- Q01: CHI TIET HAI LICH DAT PHONG LIEN KE
-- ============================================================

SELECT
    p.so_phong,
    a.ghi_chu AS phieu_truoc,
    a.ngay_nhan AS nhan_truoc,
    a.ngay_tra AS tra_truoc,
    b.ghi_chu AS phieu_sau,
    b.ngay_nhan AS nhan_sau,
    b.ngay_tra AS tra_sau,
    'PASS' AS ket_qua
FROM public.phieu_dat a
JOIN public.phieu_dat b
    ON a.ma_phong = b.ma_phong
   AND a.ma_phieu <> b.ma_phieu
   AND a.ngay_tra = b.ngay_nhan
JOIN public.phong p
    ON a.ma_phong = p.ma_phong
WHERE a.trang_thai <> 'DA_HUY'
  AND b.trang_thai <> 'DA_HUY'
ORDER BY p.so_phong, a.ngay_nhan;


-- ============================================================
-- Q02: CHI TIET DAT LAI PHONG SAU KHI HUY
-- ============================================================

SELECT
    p.so_phong,
    cu.ghi_chu AS phieu_da_huy,
    nk.thoi_gian AS thoi_gian_huy,
    moi.ghi_chu AS phieu_dat_lai,
    moi.ngay_dat AS thoi_gian_dat_lai,
    moi.ngay_nhan,
    moi.ngay_tra,
    CASE
        WHEN nk.thoi_gian <= moi.ngay_dat
        THEN 'PASS'
        ELSE 'FAIL'
    END AS ket_qua
FROM public.phieu_dat cu
JOIN public.phieu_dat moi
    ON cu.ma_phong = moi.ma_phong
   AND cu.ma_phieu <> moi.ma_phieu
   AND cu.ngay_nhan = moi.ngay_nhan
   AND cu.ngay_tra = moi.ngay_tra
JOIN public.phong p
    ON cu.ma_phong = p.ma_phong
JOIN public.nhat_ky_trang_thai nk
    ON nk.ma_phieu = cu.ma_phieu
   AND nk.trang_thai_moi = 'DA_HUY'
WHERE cu.trang_thai = 'DA_HUY'
  AND moi.trang_thai = 'DA_DAT'
ORDER BY p.so_phong;


-- ============================================================
-- Q03: CHI TIET PHIEU SU DUNG NHIEU DICH VU
-- ============================================================

SELECT
    pd.ghi_chu AS ma_du_lieu_mau,
    COUNT(*) AS so_luot_su_dung,
    COUNT(DISTINCT sd.ma_dv) AS so_loai_dich_vu,
    STRING_AGG(
        DISTINCT dv.ten_dv,
        ', ' ORDER BY dv.ten_dv
    ) AS danh_sach_dich_vu,
    SUM(sd.so_luong * sd.don_gia)
        AS tong_tien_dich_vu
FROM public.phieu_dat pd
JOIN public.su_dung_dich_vu sd
    ON pd.ma_phieu = sd.ma_phieu
JOIN public.dich_vu dv
    ON sd.ma_dv = dv.ma_dv
WHERE pd.trang_thai IN ('DA_NHAN', 'DA_TRA')
GROUP BY pd.ma_phieu, pd.ghi_chu
HAVING COUNT(DISTINCT sd.ma_dv) >= 2
ORDER BY pd.ghi_chu;


-- ============================================================
-- Q04: CHI TIET PHIEU THANH TOAN NHIEU LAN
-- ============================================================

SELECT
    pd.ghi_chu AS ma_du_lieu_mau,
    COUNT(tt.ma_tt) AS so_lan_thanh_toan,
    MIN(tt.thoi_gian_tt) AS thanh_toan_dau,
    MAX(tt.thoi_gian_tt) AS thanh_toan_cuoi,
    SUM(tt.so_tien) AS tong_da_thanh_toan
FROM public.phieu_dat pd
JOIN public.thanh_toan tt
    ON pd.ma_phieu = tt.ma_phieu
WHERE pd.trang_thai = 'DA_TRA'
GROUP BY pd.ma_phieu, pd.ghi_chu
HAVING COUNT(tt.ma_tt) >= 2
ORDER BY pd.ghi_chu;


-- ============================================================
-- Q05: LICH SU TRANG THAI PHIEU SEED-PD-01
-- ============================================================

SELECT
    pd.ghi_chu AS ma_du_lieu_mau,
    nk.trang_thai_cu,
    nk.trang_thai_moi,
    nk.thoi_gian,
    nk.nguoi_thay_doi,
    nk.ghi_chu
FROM public.nhat_ky_trang_thai nk
JOIN public.phieu_dat pd
    ON nk.ma_phieu = pd.ma_phieu
WHERE pd.ghi_chu = 'SEED-PD-01'
ORDER BY nk.thoi_gian, nk.ma_nk;

-- ============================================================
-- END OF FILE
-- ============================================================
