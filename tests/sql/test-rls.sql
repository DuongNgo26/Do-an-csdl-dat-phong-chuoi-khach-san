-- =====================================================================
-- MỤC 4.2: KIỂM CHỨNG ROW LEVEL SECURITY
-- Chạy SAU khi đã áp dụng migration rls_theo_khach_san.
-- Dùng vai trò test_rls (không phải superuser, không sở hữu bảng)
-- vì postgres là superuser nên luôn bỏ qua RLS.
-- =====================================================================

-- ---------- Tạo khách sạn thứ hai để có dữ liệu ở hai nơi ----------
INSERT INTO khach_san (ten, thanh_pho, dia_chi, so_sao)
  VALUES ('KS Thu Hai', 'Da Nang', 'Y', 4);

INSERT INTO loai_phong (khach_san_id, ten, suc_chua, gia_co_ban)
  SELECT khach_san_id, 'Standard', 2, 800000
  FROM khach_san WHERE ten = 'KS Thu Hai';

INSERT INTO phong (loai_phong_id, so_phong)
  SELECT loai_phong_id, '201'
  FROM loai_phong WHERE ten = 'Standard';

INSERT INTO dat_phong (khach_hang_id, phong_id, ngay_nhan, ngay_tra, so_khach, gia_chot)
  SELECT 1, p.phong_id, DATE '2026-12-10', DATE '2026-12-12', 1, 1600000
  FROM phong p
  JOIN loai_phong l ON l.loai_phong_id = p.loai_phong_id
  WHERE l.ten = 'Standard';

-- ---------- Vai trò thử ----------
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'test_rls') THEN
    CREATE ROLE test_rls NOLOGIN;
  END IF;
END $$;

GRANT USAGE ON SCHEMA public TO test_rls;
GRANT SELECT ON dat_phong, phong, loai_phong TO test_rls;

-- ---------- Lấy ID thật của hai khách sạn theo tên ----------
SELECT set_config('test.ks1', (SELECT khach_san_id::text FROM khach_san WHERE ten = 'KS Kiem Chung'), false) AS ks1_id;
SELECT set_config('test.ks2', (SELECT khach_san_id::text FROM khach_san WHERE ten = 'KS Thu Hai'), false) AS ks2_id;

-- ---------- Kiểm tra ----------
SET ROLE test_rls;

SELECT set_config('app.khach_san_id', current_setting('test.ks1'), false);
SELECT 'ks1' AS kiem_tra, COUNT(*) AS so_dat_phong FROM dat_phong;     -- MONG ĐỢI: 2

SELECT set_config('app.khach_san_id', current_setting('test.ks2'), false);
SELECT 'ks2' AS kiem_tra, COUNT(*) AS so_dat_phong FROM dat_phong;     -- MONG ĐỢI: 1

SELECT set_config('app.khach_san_id', '', false);
SELECT 'chua_dat_bien' AS kiem_tra, COUNT(*) AS so_dat_phong FROM dat_phong;  -- MONG ĐỢI: 0

RESET ROLE;