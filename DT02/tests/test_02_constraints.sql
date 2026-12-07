-- DT02 - test_02_constraints.sql
-- Schema v0.2 | PostgreSQL 18
BEGIN;
SET LOCAL search_path TO public;
SET LOCAL client_min_messages TO notice;

DO $$
DECLARE
    v_ma_kh INTEGER;
    v_ma_loai INTEGER;
    v_ma_phong INTEGER;
    v_ma_phieu INTEGER;
    v_cccd VARCHAR(12);
    v_so_phong VARCHAR(10);
    v_constraint TEXT;
    v_pass INTEGER := 0;
    v_fail INTEGER := 0;
BEGIN
    -- TC01: Tao du lieu hop le, dung ma tu sinh
    SELECT lpad(n::text, 12, '0') INTO v_cccd
    FROM generate_series(990000000000::bigint, 990000000999::bigint) AS g(n)
    WHERE NOT EXISTS (SELECT 1 FROM khach_hang k WHERE k.cccd = lpad(n::text, 12, '0'))
    LIMIT 1;
    SELECT 'T' || n::text INTO v_so_phong
    FROM generate_series(100000, 100999) AS g(n)
    WHERE NOT EXISTS (SELECT 1 FROM phong p WHERE p.so_phong = 'T' || n::text)
    LIMIT 1;
    INSERT INTO khach_hang(ho_ten, cccd, so_dien_thoai)
    VALUES ('Khach kiem thu', v_cccd, '0900000000') RETURNING ma_kh INTO v_ma_kh;
    INSERT INTO loai_phong(ten_loai, suc_chua, don_gia)
    VALUES ('TEST_' || gen_random_uuid()::text, 2, 500000) RETURNING ma_loai INTO v_ma_loai;
    INSERT INTO phong(so_phong, ma_loai, tang)
    VALUES (v_so_phong, v_ma_loai, 1) RETURNING ma_phong INTO v_ma_phong;
    INSERT INTO phieu_dat(ma_kh, ma_phong, ngay_nhan, ngay_tra, don_gia_phong)
    VALUES (v_ma_kh, v_ma_phong, DATE '2030-01-10', DATE '2030-01-12', 500000)
    RETURNING ma_phieu INTO v_ma_phieu;
    v_pass := v_pass + 1;
    RAISE NOTICE 'TC01 PASS: Them du lieu hop le';

    -- TC02: Trung CCCD
    BEGIN
        INSERT INTO khach_hang(ho_ten, cccd, so_dien_thoai) VALUES ('Khach trung', v_cccd, '0900000001');
        v_fail := v_fail + 1;
        RAISE NOTICE 'TC02 FAIL: Du lieu sai duoc chap nhan';
    EXCEPTION WHEN unique_violation THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        IF v_constraint = 'uq_khach_hang_cccd' THEN
            v_pass := v_pass + 1;
            RAISE NOTICE 'TC02 PASS: Trung CCCD (%)', v_constraint;
        ELSE
            v_fail := v_fail + 1;
            RAISE NOTICE 'TC02 FAIL: Sai rang buoc (%)', v_constraint;
        END IF;
    WHEN OTHERS THEN
        v_fail := v_fail + 1;
        RAISE NOTICE 'TC02 FAIL: % (%)', SQLERRM, SQLSTATE;
    END;

    -- TC03: Suc chua bang 0
    BEGIN
        INSERT INTO loai_phong(ten_loai, suc_chua, don_gia) VALUES ('TEST_' || gen_random_uuid()::text, 0, 500000);
        v_fail := v_fail + 1;
        RAISE NOTICE 'TC03 FAIL: Du lieu sai duoc chap nhan';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        IF v_constraint = 'chk_loai_phong_suc_chua' THEN
            v_pass := v_pass + 1;
            RAISE NOTICE 'TC03 PASS: Suc chua bang 0 (%)', v_constraint;
        ELSE
            v_fail := v_fail + 1;
            RAISE NOTICE 'TC03 FAIL: Sai rang buoc (%)', v_constraint;
        END IF;
    WHEN OTHERS THEN
        v_fail := v_fail + 1;
        RAISE NOTICE 'TC03 FAIL: % (%)', SQLERRM, SQLSTATE;
    END;

    -- TC04: Khoang ngay sai
    BEGIN
        INSERT INTO phieu_dat(ma_kh, ma_phong, ngay_nhan, ngay_tra, don_gia_phong, trang_thai)
        VALUES (v_ma_kh, v_ma_phong, DATE '2030-01-15', DATE '2030-01-15', 500000, 'DA_DAT');
        v_fail := v_fail + 1;
        RAISE NOTICE 'TC04 FAIL: Du lieu sai duoc chap nhan';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        IF v_constraint = 'chk_phieu_dat_khoang_ngay' THEN
            v_pass := v_pass + 1;
            RAISE NOTICE 'TC04 PASS: Khoang ngay sai (%)', v_constraint;
        ELSE
            v_fail := v_fail + 1;
            RAISE NOTICE 'TC04 FAIL: Sai rang buoc (%)', v_constraint;
        END IF;
    WHEN OTHERS THEN
        v_fail := v_fail + 1;
        RAISE NOTICE 'TC04 FAIL: % (%)', SQLERRM, SQLSTATE;
    END;

    -- TC05: Trang thai sai
    BEGIN
        UPDATE phieu_dat SET trang_thai = 'SAI' WHERE ma_phieu = v_ma_phieu;
        v_fail := v_fail + 1;
        RAISE NOTICE 'TC05 FAIL: Du lieu sai duoc chap nhan';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        IF v_constraint = 'chk_phieu_dat_trang_thai' OR v_constraint = 'chk_phieu_dat_trang_thai_thoi_gian' THEN
            v_pass := v_pass + 1;
            RAISE NOTICE 'TC05 PASS: Trang thai sai (%)', v_constraint;
        ELSE
            v_fail := v_fail + 1;
            RAISE NOTICE 'TC05 FAIL: Sai rang buoc (%)', v_constraint;
        END IF;
    WHEN OTHERS THEN
        v_fail := v_fail + 1;
        RAISE NOTICE 'TC05 FAIL: % (%)', SQLERRM, SQLSTATE;
    END;

    -- TC06: Trung lich
    BEGIN
        INSERT INTO phieu_dat(ma_kh, ma_phong, ngay_nhan, ngay_tra, don_gia_phong, trang_thai)
        VALUES (v_ma_kh, v_ma_phong, DATE '2030-01-11', DATE '2030-01-13', 500000, 'DA_DAT');
        v_fail := v_fail + 1;
        RAISE NOTICE 'TC06 FAIL: Du lieu sai duoc chap nhan';
    EXCEPTION WHEN exclusion_violation THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        IF v_constraint = 'ex_phieu_dat_trung_lich' THEN
            v_pass := v_pass + 1;
            RAISE NOTICE 'TC06 PASS: Trung lich (%)', v_constraint;
        ELSE
            v_fail := v_fail + 1;
            RAISE NOTICE 'TC06 FAIL: Sai rang buoc (%)', v_constraint;
        END IF;
    WHEN OTHERS THEN
        v_fail := v_fail + 1;
        RAISE NOTICE 'TC06 FAIL: % (%)', SQLERRM, SQLSTATE;
    END;

    -- TC07: Lich lien ke
    BEGIN
        INSERT INTO phieu_dat(ma_kh, ma_phong, ngay_nhan, ngay_tra, don_gia_phong, trang_thai)
        VALUES (v_ma_kh, v_ma_phong, DATE '2030-01-12', DATE '2030-01-14', 500000, 'DA_DAT');
        v_pass := v_pass + 1;
        RAISE NOTICE 'TC07 PASS: Lich lien ke';
    EXCEPTION WHEN OTHERS THEN
        v_fail := v_fail + 1;
        RAISE NOTICE 'TC07 FAIL: % (%)', SQLERRM, SQLSTATE;
    END;

    -- TC08: Dat lai lich da huy
    BEGIN
        INSERT INTO phieu_dat(ma_kh, ma_phong, ngay_nhan, ngay_tra, don_gia_phong, trang_thai)
        VALUES (v_ma_kh, v_ma_phong, DATE '2030-01-20', DATE '2030-01-22', 500000, 'DA_HUY');
        INSERT INTO phieu_dat(ma_kh, ma_phong, ngay_nhan, ngay_tra, don_gia_phong, trang_thai)
        VALUES (v_ma_kh, v_ma_phong, DATE '2030-01-20', DATE '2030-01-22', 500000, 'DA_DAT');
        v_pass := v_pass + 1;
        RAISE NOTICE 'TC08 PASS: Dat lai lich da huy';
    EXCEPTION WHEN OTHERS THEN
        v_fail := v_fail + 1;
        RAISE NOTICE 'TC08 FAIL: % (%)', SQLERRM, SQLSTATE;
    END;

    -- TC09: Bao ve khoa ngoai
    BEGIN
        DELETE FROM khach_hang WHERE ma_kh = v_ma_kh;
        v_fail := v_fail + 1;
        RAISE NOTICE 'TC09 FAIL: Du lieu sai duoc chap nhan';
        
    EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN        
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        
        IF v_constraint = 'fk_phieu_dat_khach_hang' THEN
            v_pass := v_pass + 1;
            RAISE NOTICE 'TC09 PASS: Bao ve khoa ngoai (%)', v_constraint;
        ELSE
            v_fail := v_fail + 1;
            RAISE NOTICE 'TC09 FAIL: Sai rang buoc (%)', v_constraint;
        END IF;
    WHEN OTHERS THEN
        v_fail := v_fail + 1;
        RAISE NOTICE 'TC09 FAIL: % (%)', SQLERRM, SQLSTATE;
    END;

    -- TC10: So tien am
    BEGIN
        INSERT INTO thanh_toan(ma_phieu, so_tien, phuong_thuc) VALUES (v_ma_phieu, -100000, 'TIEN_MAT');
        v_fail := v_fail + 1;
        RAISE NOTICE 'TC10 FAIL: Du lieu sai duoc chap nhan';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        IF v_constraint = 'chk_thanh_toan_so_tien' THEN
            v_pass := v_pass + 1;
            RAISE NOTICE 'TC10 PASS: So tien am (%)', v_constraint;
        ELSE
            v_fail := v_fail + 1;
            RAISE NOTICE 'TC10 FAIL: Sai rang buoc (%)', v_constraint;
        END IF;
    WHEN OTHERS THEN
        v_fail := v_fail + 1;
        RAISE NOTICE 'TC10 FAIL: % (%)', SQLERRM, SQLSTATE;
    END;

    RAISE NOTICE 'TONG KET: %/10 PASS, % FAIL', v_pass, v_fail;
END;
$$;

ROLLBACK;
