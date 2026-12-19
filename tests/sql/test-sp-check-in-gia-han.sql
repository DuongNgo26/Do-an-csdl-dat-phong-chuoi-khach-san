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

-- ---------- Chuẩn bị: nhân viên lễ tân ----------
INSERT INTO nguoi_dung (ten_dang_nhap, mat_khau_hash, vai_tro)
VALUES ('le_tan_test', 'hash_test', 'LE_TAN');
INSERT INTO nhan_vien (nguoi_dung_id, ho_ten, so_dien_thoai)
SELECT nguoi_dung_id, 'Le tan test', '0900000002'
FROM nguoi_dung WHERE ten_dang_nhap = 'le_tan_test';

-- ---------- Chuẩn bị: đặt phòng 10/05 đến 12/05/2028, phòng 1 ----------
INSERT INTO dat_phong (khach_hang_id, phong_id, ngay_nhan, ngay_tra, so_khach, gia_chot)
VALUES (1, 1, DATE '2028-05-10', DATE '2028-05-12', 2, 3000000);

-- ---------- CI-T1: check-in hợp lệ -> phải thành công ----------
DO $$ DECLARE dp int; nv int; BEGIN
  SELECT dat_phong_id INTO dp FROM dat_phong WHERE ngay_nhan = DATE '2028-05-10';
  SELECT nguoi_dung_id INTO nv FROM nhan_vien WHERE ho_ten = 'Le tan test';
  CALL sp_check_in(dp, nv);
  RAISE NOTICE 'PASS CI-T1: check-in thanh cong';
END $$;

SELECT 'CI-T1 luu_tru_dang_o' AS ca, COUNT(*) AS ket_qua   -- MONG ĐỢI: 1
FROM luu_tru lt JOIN dat_phong dp ON dp.dat_phong_id = lt.dat_phong_id
WHERE dp.ngay_nhan = DATE '2028-05-10' AND lt.trang_thai = 'DANG_O';

SELECT 'CI-T1 trang_thai_dat_phong' AS ca, trang_thai AS ket_qua   -- MONG ĐỢI: DA_DAT
FROM dat_phong WHERE ngay_nhan = DATE '2028-05-10';

-- ---------- CI-T2: check-in lần hai -> phải báo "da duoc check-in" ----------
SELECT 'CI-T2' AS ca, test_expect_error(
  format('CALL sp_check_in(%s, %s)',
    (SELECT dat_phong_id FROM dat_phong WHERE ngay_nhan = DATE '2028-05-10'),
    (SELECT nguoi_dung_id FROM nhan_vien WHERE ho_ten = 'Le tan test')),
  'da duoc check-in truoc do') AS ket_qua;

-- ---------- CI-T3: đơn không tồn tại -> phải báo "Khong tim thay dat phong" ----------
SELECT 'CI-T3' AS ca, test_expect_error(
  format('CALL sp_check_in(999999, %s)',
    (SELECT nguoi_dung_id FROM nhan_vien WHERE ho_ten = 'Le tan test')),
  'Khong tim thay dat phong') AS ket_qua;

-- ---------- CI-T4: đơn đã hủy -> phải báo "DA_HUY" ----------
INSERT INTO dat_phong (khach_hang_id, phong_id, ngay_nhan, ngay_tra, so_khach, gia_chot, trang_thai)
VALUES (1, 1, DATE '2028-06-01', DATE '2028-06-03', 2, 3000000, 'DA_HUY');

SELECT 'CI-T4' AS ca, test_expect_error(
  format('CALL sp_check_in(%s, %s)',
    (SELECT dat_phong_id FROM dat_phong WHERE ngay_nhan = DATE '2028-06-01'),
    (SELECT nguoi_dung_id FROM nhan_vien WHERE ho_ten = 'Le tan test')),
  'DA_HUY') AS ket_qua;

-- ---------- CI-T5: phòng đang bảo trì -> phải báo "bao tri" ----------
UPDATE phong SET trang_thai = 'BAO_TRI' WHERE phong_id = 1;
INSERT INTO dat_phong (khach_hang_id, phong_id, ngay_nhan, ngay_tra, so_khach, gia_chot)
VALUES (1, 1, DATE '2028-07-01', DATE '2028-07-03', 2, 3000000);

SELECT 'CI-T5' AS ca, test_expect_error(
  format('CALL sp_check_in(%s, %s)',
    (SELECT dat_phong_id FROM dat_phong WHERE ngay_nhan = DATE '2028-07-01'),
    (SELECT nguoi_dung_id FROM nhan_vien WHERE ho_ten = 'Le tan test')),
  'bao tri') AS ket_qua;

UPDATE phong SET trang_thai = 'SAN_SANG' WHERE phong_id = 1;

-- ---------- CI-T6: phòng đang có khách lưu trú (CI-T1 còn DANG_O) -> phải báo "dang co khach" ----------
INSERT INTO dat_phong (khach_hang_id, phong_id, ngay_nhan, ngay_tra, so_khach, gia_chot)
VALUES (1, 1, DATE '2028-08-01', DATE '2028-08-03', 2, 3000000);

SELECT 'CI-T6' AS ca, test_expect_error(
  format('CALL sp_check_in(%s, %s)',
    (SELECT dat_phong_id FROM dat_phong WHERE ngay_nhan = DATE '2028-08-01'),
    (SELECT nguoi_dung_id FROM nhan_vien WHERE ho_ten = 'Le tan test')),
  'dang co khach luu tru') AS ket_qua;

-- ---------- GH-T1: gia hạn 12/05 -> 13/05, phải thành công ----------
-- Mong đợi: ngay_tra = 2028-05-13, gia_chot = 3000000 + 1500000 = 4500000
DO $$ DECLARE lt int; BEGIN
  SELECT lt_.luu_tru_id INTO lt FROM luu_tru lt_
    JOIN dat_phong dp ON dp.dat_phong_id = lt_.dat_phong_id
    WHERE dp.ngay_nhan = DATE '2028-05-10' AND lt_.trang_thai = 'DANG_O';
  CALL sp_gia_han(lt, DATE '2028-05-13');
  RAISE NOTICE 'PASS GH-T1: gia han thanh cong';
END $$;

SELECT 'GH-T1 ngay_tra_gia_chot' AS ca, ngay_tra, gia_chot   -- MONG ĐỢI: 2028-05-13, 4500000.00
FROM dat_phong WHERE ngay_nhan = DATE '2028-05-10';

-- ---------- GH-T2: ngày trả mới không lớn hơn hiện tại -> phải báo "phai lon hon" ----------
SELECT 'GH-T2' AS ca, test_expect_error(
  format('CALL sp_gia_han(%s, DATE %L)',
    (SELECT lt_.luu_tru_id FROM luu_tru lt_
       JOIN dat_phong dp ON dp.dat_phong_id = lt_.dat_phong_id
       WHERE dp.ngay_nhan = DATE '2028-05-10' AND lt_.trang_thai = 'DANG_O'),
    '2028-05-13'),
  'phai lon hon ngay tra hien tai') AS ket_qua;

-- ---------- GH-T3: phòng đã có khách 14/05 đến 16/05 -> gia hạn đến 15/05 phải bị chặn ----------
INSERT INTO dat_phong (khach_hang_id, phong_id, ngay_nhan, ngay_tra, so_khach, gia_chot)
VALUES (1, 1, DATE '2028-05-14', DATE '2028-05-16', 1, 3000000);

SELECT 'GH-T3' AS ca, test_expect_error(
  format('CALL sp_gia_han(%s, DATE %L)',
    (SELECT lt_.luu_tru_id FROM luu_tru lt_
       JOIN dat_phong dp ON dp.dat_phong_id = lt_.dat_phong_id
       WHERE dp.ngay_nhan = DATE '2028-05-10' AND lt_.trang_thai = 'DANG_O'),
    '2028-05-15'),
  'da co khach dat trong khoang') AS ket_qua;