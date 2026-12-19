-- =====================================================================
-- Kiểm thử mục 4.6: trigger BR06 (sức chứa) và BR12 (nhật ký audit)
-- Chạy SAU: chung-minh-rang-buoc.sql, trg_audit.sql, trg_phong_suc_chua.sql
-- Phòng 1 thuộc loại phòng 1, sức chứa 2 khách.
-- =====================================================================

-- Hàm phụ: chạy một lệnh, kiểm tra lỗi đúng nội dung mong đợi
CREATE OR REPLACE FUNCTION test_expect_error(p_sql text, p_expect text)
RETURNS text LANGUAGE plpgsql AS $$
BEGIN
  EXECUTE p_sql;
  RETURN 'FAIL: khong bi chan';
EXCEPTION WHEN OTHERS THEN
  IF SQLERRM LIKE '%' || p_expect || '%' THEN
    RETURN 'PASS: ' || SQLERRM;
  ELSE
    RETURN 'FAIL: sai ly do -> ' || SQLERRM;
  END IF;
END $$;

-- ---------- BR06: sức chứa ----------

-- BR06-T1: 3 khách > sức chứa 2 -> phải bị chặn
SELECT 'BR06-T1 vuot suc chua' AS ca, test_expect_error(
  'INSERT INTO dat_phong (khach_hang_id, phong_id, ngay_nhan, ngay_tra, so_khach, gia_chot)
   VALUES (1, 1, DATE ''2029-09-01'', DATE ''2029-09-03'', 3, 3000000)',
  'vuot suc chua') AS ket_qua;

-- BR06-T2: 2 khách = sức chứa -> phải thành công
INSERT INTO dat_phong (khach_hang_id, phong_id, ngay_nhan, ngay_tra, so_khach, gia_chot)
VALUES (1, 1, DATE '2029-09-05', DATE '2029-09-07', 2, 3000000);

-- ---------- BR12: nhật ký audit ----------

-- AUD-T1: INSERT phải ghi thêm đúng 1 dòng nhật ký
DO $$ DECLARE n0 int; n1 int; BEGIN
  SELECT COUNT(*) INTO n0 FROM nhat_ky_audit;
  INSERT INTO dat_phong (khach_hang_id, phong_id, ngay_nhan, ngay_tra, so_khach, gia_chot)
  VALUES (1, 1, DATE '2029-09-10', DATE '2029-09-12', 2, 3000000);
  SELECT COUNT(*) INTO n1 FROM nhat_ky_audit;
  IF n1 = n0 + 1 THEN
    RAISE NOTICE 'PASS AUD-T1: INSERT duoc ghi nhat ky (+1)';
  ELSE
    RAISE NOTICE 'FAIL AUD-T1: so dong % -> %', n0, n1;
  END IF;
END $$;

-- AUD-T2: UPDATE phải ghi thêm đúng 1 dòng nhật ký
DO $$ DECLARE n0 int; n1 int; BEGIN
  SELECT COUNT(*) INTO n0 FROM nhat_ky_audit;
  UPDATE dat_phong SET so_khach = so_khach
  WHERE ngay_nhan = DATE '2029-09-10';
  SELECT COUNT(*) INTO n1 FROM nhat_ky_audit;
  IF n1 = n0 + 1 THEN
    RAISE NOTICE 'PASS AUD-T2: UPDATE duoc ghi nhat ky (+1)';
  ELSE
    RAISE NOTICE 'FAIL AUD-T2: so dong % -> %', n0, n1;
  END IF;
END $$;

-- AUD-T3: DELETE phải ghi thêm đúng 1 dòng nhật ký
DO $$ DECLARE n0 int; n1 int; BEGIN
  SELECT COUNT(*) INTO n0 FROM nhat_ky_audit;
  DELETE FROM dat_phong WHERE ngay_nhan = DATE '2029-09-10';
  SELECT COUNT(*) INTO n1 FROM nhat_ky_audit;
  IF n1 = n0 + 1 THEN
    RAISE NOTICE 'PASS AUD-T3: DELETE duoc ghi nhat ky (+1)';
  ELSE
    RAISE NOTICE 'FAIL AUD-T3: so dong % -> %', n0, n1;
  END IF;
END $$;

-- AUD-T4: lệnh bị BR06 chặn thì KHÔNG được ghi nhật ký
DO $$ DECLARE n0 int; n1 int; BEGIN
  SELECT COUNT(*) INTO n0 FROM nhat_ky_audit;
  BEGIN
  INSERT INTO dat_phong (khach_hang_id, phong_id, ngay_nhan, ngay_tra, so_khach, gia_chot)
    VALUES (1, 1, DATE '2029-09-15', DATE '2029-09-17', 3, 3000000);
  EXCEPTION WHEN OTHERS THEN
    NULL;
  END;
  SELECT COUNT(*) INTO n1 FROM nhat_ky_audit;
  IF n1 = n0 THEN
    RAISE NOTICE 'PASS AUD-T4: lenh bi chan khong sinh nhat ky';
  ELSE
    RAISE NOTICE 'FAIL AUD-T4: co nhat ky du lenh bi chan (% -> %)', n0, n1;
  END IF;
END $$;

-- ---------- Kết quả nhật ký gần nhất (để chụp ảnh) ----------
SELECT nhat_ky_id, ten_bang, hanh_dong, khoa_ban_ghi
FROM nhat_ky_audit
ORDER BY nhat_ky_id DESC
LIMIT 4;