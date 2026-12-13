-- =====================================================================
-- DT02 - Phan cua Khuyen trong 03_queries_views.sql (dan SAU phan truy van cua Bao)
-- YEU CAU: hai view goi fn_tinh_tien_phong (nam trong 05_functions.sql),
-- nen phai chay SAU khi ham da duoc tao. Xem README ve thu tu chay.
-- =====================================================================

-- ---------------------------------------------------------------------
-- VIEW: chi tiet phieu dat kem tien phong, tien dich vu, da thanh toan
-- ---------------------------------------------------------------------
-- Tac gia: Nguyen Ngoc Song Khuyen
-- Moi dong la mot phieu dat. Tien phong lay tu fn_tinh_tien_phong
-- (khong viet lai cong thuc o day).
CREATE OR REPLACE VIEW public.v_phieu_dat_chi_tiet AS
SELECT pd.ma_phieu,
       kh.ho_ten,
       ph.so_phong,
       lp.ten_loai,
       pd.ngay_nhan,
       pd.ngay_tra,
       (pd.ngay_tra - pd.ngay_nhan)                         AS so_dem,
       pd.trang_thai,
       public.fn_tinh_tien_phong(pd.ma_phieu)               AS tien_phong,
       COALESCE(dv.tien_dich_vu, 0)                         AS tien_dich_vu,
       public.fn_tinh_tien_phong(pd.ma_phieu)
         + COALESCE(dv.tien_dich_vu, 0)                     AS tong_tien,
       COALESCE(tt.da_thanh_toan, 0)                        AS da_thanh_toan
  FROM public.phieu_dat   AS pd
  JOIN public.khach_hang  AS kh ON kh.ma_kh    = pd.ma_kh
  JOIN public.phong       AS ph ON ph.ma_phong = pd.ma_phong
  JOIN public.loai_phong  AS lp ON lp.ma_loai  = ph.ma_loai
  LEFT JOIN (SELECT ma_phieu, SUM(so_luong * don_gia) AS tien_dich_vu
               FROM public.su_dung_dich_vu
              GROUP BY ma_phieu) AS dv ON dv.ma_phieu = pd.ma_phieu
  LEFT JOIN (SELECT ma_phieu, SUM(so_tien) AS da_thanh_toan
               FROM public.thanh_toan
              GROUP BY ma_phieu) AS tt ON tt.ma_phieu = pd.ma_phieu;

COMMENT ON VIEW public.v_phieu_dat_chi_tiet IS
    'Moi phieu dat: khach, phong, so dem, tien phong, tien dich vu, tong tien, da thanh toan';

-- ---------------------------------------------------------------------
-- MATERIALIZED VIEW: doanh thu theo thang va loai phong
-- ---------------------------------------------------------------------
-- Tac gia: Nguyen Ngoc Song Khuyen
-- Chi tinh phieu DA_TRA (da tra phong). Thang tinh theo ngay_tra.
DROP MATERIALIZED VIEW IF EXISTS public.mv_doanh_thu_thang;

CREATE MATERIALIZED VIEW public.mv_doanh_thu_thang AS
SELECT date_trunc('month', pd.ngay_tra)::date                AS thang,
       lp.ma_loai,
       lp.ten_loai,
       COUNT(*)                                              AS so_phieu,
       SUM(pd.ngay_tra - pd.ngay_nhan)                       AS so_dem,
       SUM(public.fn_tinh_tien_phong(pd.ma_phieu))           AS doanh_thu_phong,
       COALESCE(SUM(dv.tien_dich_vu), 0)                     AS doanh_thu_dich_vu,
       SUM(public.fn_tinh_tien_phong(pd.ma_phieu))
         + COALESCE(SUM(dv.tien_dich_vu), 0)                 AS tong_doanh_thu
  FROM public.phieu_dat  AS pd
  JOIN public.phong      AS ph ON ph.ma_phong = pd.ma_phong
  JOIN public.loai_phong AS lp ON lp.ma_loai  = ph.ma_loai
  LEFT JOIN (SELECT ma_phieu, SUM(so_luong * don_gia) AS tien_dich_vu
               FROM public.su_dung_dich_vu
              GROUP BY ma_phieu) AS dv ON dv.ma_phieu = pd.ma_phieu
 WHERE pd.trang_thai = 'DA_TRA'
 GROUP BY date_trunc('month', pd.ngay_tra)::date, lp.ma_loai, lp.ten_loai
WITH DATA;

-- Chi muc duy nhat: bat buoc de dung REFRESH ... CONCURRENTLY
CREATE UNIQUE INDEX uq_mv_doanh_thu_thang
    ON public.mv_doanh_thu_thang (thang, ma_loai);

COMMENT ON MATERIALIZED VIEW public.mv_doanh_thu_thang IS
    'Doanh thu phieu DA_TRA theo thang (ngay_tra) va loai phong; lam moi bang REFRESH MATERIALIZED VIEW CONCURRENTLY';

-- Lam moi khi du lieu phieu dat thay doi:
--   REFRESH MATERIALIZED VIEW CONCURRENTLY public.mv_doanh_thu_thang;
