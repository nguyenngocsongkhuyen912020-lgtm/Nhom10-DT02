
-- ============================================================
-- DT02: DAT PHONG KHACH SAN
-- File: test_05_financial_summary.sql
-- Muc dich: Tong hop chi phi va thanh toan
-- ============================================================

WITH dich_vu AS (
    SELECT
        ma_phieu,
        SUM(so_luong * don_gia) AS tien_dich_vu
    FROM public.su_dung_dich_vu
    GROUP BY ma_phieu
),

thanh_toan AS (
    SELECT
        ma_phieu,
        SUM(so_tien) AS da_thanh_toan
    FROM public.thanh_toan
    GROUP BY ma_phieu
),

chi_phi AS (
    SELECT
        pd.ma_phieu,
        pd.ghi_chu AS ma_du_lieu_mau,
        p.so_phong,
        pd.trang_thai,
        pd.ngay_tra - pd.ngay_nhan AS so_dem,
        (pd.ngay_tra - pd.ngay_nhan)
            * pd.don_gia_phong AS tien_phong,
        COALESCE(dv.tien_dich_vu, 0)
            AS tien_dich_vu,
        COALESCE(tt.da_thanh_toan, 0)
            AS da_thanh_toan
    FROM public.phieu_dat pd
    JOIN public.phong p
        ON pd.ma_phong = p.ma_phong
    LEFT JOIN dich_vu dv
        ON pd.ma_phieu = dv.ma_phieu
    LEFT JOIN thanh_toan tt
        ON pd.ma_phieu = tt.ma_phieu
    WHERE pd.trang_thai = 'DA_TRA'
)

SELECT
    ma_du_lieu_mau,
    so_phong,
    so_dem,
    tien_phong,
    tien_dich_vu,
    tien_phong + tien_dich_vu AS tong_tien,
    da_thanh_toan,
    tien_phong + tien_dich_vu
        - da_thanh_toan AS con_no,
    CASE
        WHEN tien_phong + tien_dich_vu
             = da_thanh_toan
        THEN 'PASS'
        ELSE 'FAIL'
    END AS ket_qua
FROM chi_phi
ORDER BY ma_du_lieu_mau;
