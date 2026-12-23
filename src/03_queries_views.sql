-- ============================================================
-- DE TAI DT02: DAT PHONG KHACH SAN
-- File: 03_queries_views.sql
-- Tac gia: Gia Bao (6 truy van nghiep vu)
--          Khuyen (VIEW va MATERIALIZED VIEW - gop o cuoi file)
-- Schema: v0.2
-- PostgreSQL 18
-- ============================================================

-- ============================================================
-- CAU 1 [JOIN nhieu bang]:
-- Danh sach cac phieu dang o (DA_NHAN) va da dat truoc (DA_DAT)
-- kem thong tin khach hang, phong, loai phong, so dem va tien phong du kien.
-- ============================================================
SELECT
    pd.ma_phieu,
    kh.ho_ten,
    p.so_phong,
    lp.ten_loai,
    pd.ngay_nhan,
    pd.ngay_tra,
    (pd.ngay_tra - pd.ngay_nhan) AS so_dem,
    (pd.ngay_tra - pd.ngay_nhan) * pd.don_gia_phong AS tien_phong_du_kien,
    pd.trang_thai
FROM phieu_dat pd
JOIN khach_hang kh ON kh.ma_kh = pd.ma_kh
JOIN phong p       ON p.ma_phong = pd.ma_phong
JOIN loai_phong lp ON lp.ma_loai = p.ma_loai
WHERE pd.trang_thai IN ('DA_NHAN', 'DA_DAT')
ORDER BY pd.ngay_nhan, p.so_phong;

-- ============================================================
-- CAU 2 [GROUP BY / HAVING]:
-- Thong ke so luot dat va tong doanh thu tien phong theo tung loai phong
-- (chi tinh phieu DA_TRA), loc cac loai phong co doanh thu tu 60 trieu tro len.
-- ============================================================
SELECT
    lp.ma_loai,
    lp.ten_loai,
    COUNT(pd.ma_phieu) AS so_luot_dat,
    SUM(pd.ngay_tra - pd.ngay_nhan) AS tong_so_dem,
    SUM((pd.ngay_tra - pd.ngay_nhan) * pd.don_gia_phong) AS tong_doanh_thu_phong
FROM loai_phong lp
JOIN phong p       ON p.ma_loai = lp.ma_loai
JOIN phieu_dat pd  ON pd.ma_phong = p.ma_phong
WHERE pd.trang_thai = 'DA_TRA'
GROUP BY lp.ma_loai, lp.ten_loai
HAVING SUM((pd.ngay_tra - pd.ngay_nhan) * pd.don_gia_phong) >= 60000000
ORDER BY tong_doanh_thu_phong DESC;

-- ============================================================
-- CAU 3 [Truy van long - Subquery]:
-- Tim cac khach hang co tong tien phong (DA_TRA) cao hon
-- muc chi tieu tien phong trung binh cua tat ca khach hang.
-- Khach hang chua tung luu tru duoc tinh muc chi tieu bang 0.
-- ============================================================
SELECT
    kh.ma_kh,
    kh.ho_ten,
    kh.dia_chi,
    COUNT(pd.ma_phieu) AS so_lan_o,
    SUM((pd.ngay_tra - pd.ngay_nhan) * pd.don_gia_phong) AS tong_tien_phong
FROM khach_hang kh
JOIN phieu_dat pd ON pd.ma_kh = kh.ma_kh
WHERE pd.trang_thai = 'DA_TRA'
GROUP BY kh.ma_kh, kh.ho_ten, kh.dia_chi
HAVING SUM((pd.ngay_tra - pd.ngay_nhan) * pd.don_gia_phong) > (
    SELECT AVG(tong_kh)
    FROM (
        SELECT
            kh2.ma_kh,
            COALESCE(
                SUM((pd2.ngay_tra - pd2.ngay_nhan) * pd2.don_gia_phong),
                0
            ) AS tong_kh
        FROM khach_hang kh2
        LEFT JOIN phieu_dat pd2
            ON pd2.ma_kh = kh2.ma_kh
           AND pd2.trang_thai = 'DA_TRA'
        GROUP BY kh2.ma_kh
    ) AS bang_tam
)
ORDER BY tong_tien_phong DESC;

-- ============================================================
-- CAU 4 [Phep tap hop - EXCEPT]:
-- Liet ke cac phong khong bao tri nhung chua co phieu dat hop le nao
-- trong khoang [CURRENT_DATE + 20, CURRENT_DATE + 23).
-- ============================================================
SELECT
    p.ma_phong,
    p.so_phong
FROM phong p
WHERE p.trang_thai <> 'BAO_TRI'

EXCEPT

SELECT
    p.ma_phong,
    p.so_phong
FROM phong p
JOIN phieu_dat pd ON pd.ma_phong = p.ma_phong
WHERE pd.trang_thai <> 'DA_HUY'
  AND (CURRENT_DATE + 20) < pd.ngay_tra
  AND (CURRENT_DATE + 23) > pd.ngay_nhan
ORDER BY so_phong;

-- ============================================================
-- CAU 5 [CTE - WITH]:
-- Doi chieu tong hoa don (tien phong + tien dich vu) voi tong da thanh toan
-- va so tien con thieu cua tung phieu DA_TRA.
-- ============================================================
WITH tien_dich_vu AS (
    SELECT
        ma_phieu,
        SUM(so_luong * don_gia) AS tong_dv
    FROM su_dung_dich_vu
    GROUP BY ma_phieu
),
tien_thanh_toan AS (
    SELECT
        ma_phieu,
        SUM(so_tien) AS tong_da_tt
    FROM thanh_toan
    GROUP BY ma_phieu
)
SELECT
    pd.ma_phieu,
    kh.ho_ten,
    p.so_phong,
    (pd.ngay_tra - pd.ngay_nhan) * pd.don_gia_phong AS tien_phong,
    COALESCE(dv.tong_dv, 0) AS tien_dv,
    (pd.ngay_tra - pd.ngay_nhan) * pd.don_gia_phong + COALESCE(dv.tong_dv, 0) AS tong_phai_thu,
    COALESCE(tt.tong_da_tt, 0) AS da_thanh_toan,
    (
        (pd.ngay_tra - pd.ngay_nhan) * pd.don_gia_phong
        + COALESCE(dv.tong_dv, 0)
        - COALESCE(tt.tong_da_tt, 0)
    ) AS con_thieu
FROM phieu_dat pd
JOIN khach_hang kh      ON kh.ma_kh = pd.ma_kh
JOIN phong p            ON p.ma_phong = pd.ma_phong
LEFT JOIN tien_dich_vu dv    ON dv.ma_phieu = pd.ma_phieu
LEFT JOIN tien_thanh_toan tt ON tt.ma_phieu = pd.ma_phieu
WHERE pd.trang_thai = 'DA_TRA'
ORDER BY pd.ma_phieu;

-- ============================================================
-- CAU 6 [CTE + Top-N]:
-- Thong ke Top 5 dich vu mang lai doanh thu cao nhat.
-- ============================================================
WITH thong_ke_dv AS (
    SELECT
        dv.ma_dv,
        dv.ten_dv,
        dv.don_vi_tinh,
        COUNT(sd.ma_sd) AS so_luot_su_dung,
        SUM(sd.so_luong) AS tong_so_luong,
        SUM(sd.so_luong * sd.don_gia) AS tong_doanh_thu
    FROM dich_vu dv
    JOIN su_dung_dich_vu sd ON sd.ma_dv = dv.ma_dv
    GROUP BY dv.ma_dv, dv.ten_dv, dv.don_vi_tinh
)
SELECT *
FROM thong_ke_dv
ORDER BY tong_doanh_thu DESC
LIMIT 5;

-- ============================================================
-- View va materialized view (Nguyen Ngoc Song Khuyen)
-- Tien phong tinh bang (ngay_tra - ngay_nhan) * don_gia_phong,
-- cung cong thuc voi fn_tinh_tien_phong, vi file 03 chay truoc file 05.
-- ============================================================

-- ---------------------------------------------------------------------
-- VIEW: chi tiet phieu dat kem tien phong, tien dich vu, da thanh toan
-- ---------------------------------------------------------------------
-- Tac gia: Nguyen Ngoc Song Khuyen
-- Moi dong la mot phieu dat.
CREATE OR REPLACE VIEW public.v_phieu_dat_chi_tiet AS
SELECT pd.ma_phieu,
       kh.ho_ten,
       ph.so_phong,
       lp.ten_loai,
       pd.ngay_nhan,
       pd.ngay_tra,
       (pd.ngay_tra - pd.ngay_nhan)                         AS so_dem,
       pd.trang_thai,
       (pd.ngay_tra - pd.ngay_nhan) * pd.don_gia_phong               AS tien_phong,
       COALESCE(dv.tien_dich_vu, 0)                         AS tien_dich_vu,
       (pd.ngay_tra - pd.ngay_nhan) * pd.don_gia_phong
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
       SUM((pd.ngay_tra - pd.ngay_nhan) * pd.don_gia_phong)           AS doanh_thu_phong,
       COALESCE(SUM(dv.tien_dich_vu), 0)                     AS doanh_thu_dich_vu,
       SUM((pd.ngay_tra - pd.ngay_nhan) * pd.don_gia_phong)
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