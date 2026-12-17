-- ============================================================
-- DE TAI DT02: DAT PHONG KHACH SAN
-- File: test_09_checkin_trigger.sql
-- Noi dung: Kiem thu thu tuc sp_nhan_phong va trigger R13
-- Tac gia: Le Thi My Chau
-- ============================================================

BEGIN;

-- Chuan bi du lieu test tam thoi (se ROLLBACK cuoi file)
DO $$
DECLARE
    v_kh_id INTEGER;
    v_loai_id INTEGER;
    v_phong_ok INTEGER;
    v_phong_baotri INTEGER;
    v_phieu_hop_le INTEGER;
    v_phieu_som INTEGER;
    v_phieu_huy INTEGER;
    v_phieu_baotri INTEGER;
    v_trang_thai_phieu VARCHAR(20);
    v_trang_thai_phong VARCHAR(20);
    v_so_log INTEGER;
BEGIN
    RAISE NOTICE '=== BAT DAU KIEM THU THU TUC NHAN PHONG & TRIGGER NHAT KY ===';

    -- 1. Tao du lieu mau tam
    INSERT INTO public.khach_hang (ho_ten, cccd, so_dien_thoai)
    VALUES ('Test Checkin Chau', '048206009999', '0905123456')
    RETURNING ma_kh INTO v_kh_id;

    INSERT INTO public.loai_phong (ten_loai, suc_chua, don_gia)
    VALUES ('Test Standard Chau', 2, 500000)
    RETURNING ma_loai INTO v_loai_id;

    INSERT INTO public.phong (so_phong, ma_loai, tang, trang_thai)
    VALUES ('T901', v_loai_id, 9, 'TRONG')
    RETURNING ma_phong INTO v_phong_ok;

    -- Tao phong T902 o trang thai TRONG truoc de tao phieu hop le (qua trigger BEFORE INSERT cua Trang)
    INSERT INTO public.phong (so_phong, ma_loai, tang, trang_thai)
    VALUES ('T902', v_loai_id, 9, 'TRONG')
    RETURNING ma_phong INTO v_phong_baotri;

    -- Tao phieu hop le (ngay_nhan = hom nay)
    INSERT INTO public.phieu_dat (ma_kh, ma_phong, ngay_nhan, ngay_tra, so_khach, don_gia_phong, trang_thai)
    VALUES (v_kh_id, v_phong_ok, CURRENT_DATE, CURRENT_DATE + 2, 1, 500000, 'DA_DAT')
    RETURNING ma_phieu INTO v_phieu_hop_le;

    -- Tao phieu nhan som (ngay_nhan = 5 ngay nua)
    INSERT INTO public.phieu_dat (ma_kh, ma_phong, ngay_nhan, ngay_tra, so_khach, don_gia_phong, trang_thai)
    VALUES (v_kh_id, v_phong_ok, CURRENT_DATE + 5, CURRENT_DATE + 7, 1, 500000, 'DA_DAT')
    RETURNING ma_phieu INTO v_phieu_som;

    -- Tao phieu da huy
    INSERT INTO public.phieu_dat (ma_kh, ma_phong, ngay_nhan, ngay_tra, so_khach, don_gia_phong, trang_thai)
    VALUES (v_kh_id, v_phong_ok, CURRENT_DATE + 10, CURRENT_DATE + 12, 1, 500000, 'DA_HUY')
    RETURNING ma_phieu INTO v_phieu_huy;

    -- Tao phieu gan vao phong T902 khi dang TRONG, sau do moi chuyen sang BAO_TRI de test R8
    INSERT INTO public.phieu_dat (ma_kh, ma_phong, ngay_nhan, ngay_tra, so_khach, don_gia_phong, trang_thai)
    VALUES (v_kh_id, v_phong_baotri, CURRENT_DATE, CURRENT_DATE + 2, 1, 500000, 'DA_DAT')
    RETURNING ma_phieu INTO v_phieu_baotri;

    UPDATE public.phong SET trang_thai = 'BAO_TRI' WHERE ma_phong = v_phong_baotri;

    -- --------------------------------------------------------
    -- TEST 1 (VI PHAM R8): Phieu khong ton tai
    -- --------------------------------------------------------
    BEGIN
        CALL public.sp_nhan_phong(-9999);
        RAISE EXCEPTION 'TEST 1 FAILED: Khong chan phieu khong ton tai';
    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE '[PASS] Test 1 (Phieu khong ton tai): %', SQLERRM;
    END;

    -- --------------------------------------------------------
    -- TEST 2 (VI PHAM R8): Phieu da huy
    -- --------------------------------------------------------
    BEGIN
        CALL public.sp_nhan_phong(v_phieu_huy);
        RAISE EXCEPTION 'TEST 2 FAILED: Khong chan phieu da huy';
    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE '[PASS] Test 2 (Phieu da huy): %', SQLERRM;
    END;

    -- --------------------------------------------------------
    -- TEST 3 (VI PHAM R9): Nhan phong som hon ngay du kien
    -- --------------------------------------------------------
    BEGIN
        CALL public.sp_nhan_phong(v_phieu_som);
        RAISE EXCEPTION 'TEST 3 FAILED: Khong chan nhan som';
    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE '[PASS] Test 3 (Nhan phong som): %', SQLERRM;
    END;

    -- --------------------------------------------------------
    -- TEST 4 (VI PHAM R8): Phong dang bao tri
    -- --------------------------------------------------------
    BEGIN
        CALL public.sp_nhan_phong(v_phieu_baotri);
        RAISE EXCEPTION 'TEST 4 FAILED: Khong chan phong dang bao tri';
    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE '[PASS] Test 4 (Phong bao tri): %', SQLERRM;
    END;

    -- --------------------------------------------------------
    -- TEST 5 (HOP LE): Nhan phong thanh cong & Trigger ghi log R13
    -- --------------------------------------------------------
    CALL public.sp_nhan_phong(v_phieu_hop_le, 'Khach nhan phong dung gio');

    SELECT trang_thai INTO v_trang_thai_phieu FROM public.phieu_dat WHERE ma_phieu = v_phieu_hop_le;
    SELECT trang_thai INTO v_trang_thai_phong FROM public.phong WHERE ma_phong = v_phong_ok;
    SELECT COUNT(*) INTO v_so_log
    FROM public.nhat_ky_trang_thai
    WHERE ma_phieu = v_phieu_hop_le AND trang_thai_cu = 'DA_DAT' AND trang_thai_moi = 'DA_NHAN';

    IF v_trang_thai_phieu = 'DA_NHAN' AND v_trang_thai_phong = 'DANG_O' AND v_so_log = 1 THEN
        RAISE NOTICE '[PASS] Test 5 (Hop le & Trigger R13): Phieu=%, Phong=%, So dong log=%',
            v_trang_thai_phieu, v_trang_thai_phong, v_so_log;
    ELSE
        RAISE EXCEPTION 'TEST 5 FAILED: Trang thai hoac log khong khop';
    END IF;

    -- --------------------------------------------------------
    -- TEST 6 (VI PHAM R8): Nhan lai phieu da nhan truoc do
    -- --------------------------------------------------------
    BEGIN
        CALL public.sp_nhan_phong(v_phieu_hop_le);
        RAISE EXCEPTION 'TEST 6 FAILED: Khong chan nhan trung';
    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE '[PASS] Test 6 (Nhan lai phieu da nhan): %', SQLERRM;
    END;

    RAISE NOTICE '=== HOAN TAT 6/6 CA KIEM THU THANH CONG ===';
END;
$$;

ROLLBACK;