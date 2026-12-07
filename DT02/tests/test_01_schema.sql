
-- =====================================================
-- DT02 - KIEM TRA CAU TRUC CO SO DU LIEU
-- File: test_01_schema.sql
-- =====================================================

-- TEST 01: Danh sach cac bang
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
    AND table_type = 'BASE TABLE'
ORDER BY table_name;


-- TEST 02: So cot cua tung bang
SELECT table_name, COUNT(*) AS so_cot
FROM information_schema.columns
WHERE table_schema = 'public'
GROUP BY table_name
ORDER BY table_name;


-- TEST 03: Thong ke cac rang buoc
SELECT constraint_type, COUNT(*) AS so_luong
FROM information_schema.table_constraints
WHERE table_schema = 'public'
GROUP BY constraint_type
ORDER BY constraint_type;


-- TEST 04: Chi tiet khoa ngoai
SELECT
    conrelid::regclass AS bang_con,
    conname AS ten_khoa_ngoai,
    confrelid::regclass AS bang_cha,
    pg_get_constraintdef(oid) AS noi_dung
FROM pg_constraint
WHERE contype = 'f'
    AND connamespace = 'public'::regnamespace
ORDER BY bang_con, conname;


-- TEST 05: Danh sach chi muc bo sung
SELECT tablename, indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'public'
    AND LEFT(indexname, 4) = 'idx_'
ORDER BY tablename, indexname;


-- TEST 06: Rang buoc chong trung lich
SELECT
    conname AS ten_rang_buoc,
    pg_get_constraintdef(oid) AS noi_dung
FROM pg_constraint
WHERE conrelid = 'public.phieu_dat'::regclass
    AND contype = 'x';


-- TEST 07: Tong hop cau truc
SELECT
    (
        SELECT COUNT(*)
        FROM information_schema.tables
        WHERE table_schema = 'public'
            AND table_type = 'BASE TABLE'
    ) AS so_bang,

    (
        SELECT COUNT(*)
        FROM information_schema.columns
        WHERE table_schema = 'public'
    ) AS so_cot,

    (
        SELECT COUNT(*)
        FROM information_schema.table_constraints
        WHERE table_schema = 'public'
            AND constraint_type = 'PRIMARY KEY'
    ) AS so_khoa_chinh,

    (
        SELECT COUNT(*)
        FROM information_schema.table_constraints
        WHERE table_schema = 'public'
            AND constraint_type = 'FOREIGN KEY'
    ) AS so_khoa_ngoai,

    (
        SELECT COUNT(*)
        FROM pg_indexes
        WHERE schemaname = 'public'
            AND LEFT(indexname, 4) = 'idx_'
    ) AS so_index_bo_sung,

    (
        SELECT COUNT(*)
        FROM pg_constraint
        WHERE connamespace = 'public'::regnamespace
            AND contype = 'x'
    ) AS so_exclude;
