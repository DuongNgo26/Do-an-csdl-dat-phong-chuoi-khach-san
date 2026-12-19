CREATE OR REPLACE PROCEDURE sp_check_in(p_dat_phong_id int, p_nhan_vien_id int)
LANGUAGE plpgsql AS $$
DECLARE
  dp dat_phong%ROWTYPE;
BEGIN
  -- 1. Đọc đặt phòng và khóa dòng, tránh hai lễ tân nhận cùng một đơn
  SELECT * INTO dp
  FROM dat_phong
  WHERE dat_phong_id = p_dat_phong_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Khong tim thay dat phong %', p_dat_phong_id;
  END IF;

  -- 2. Chỉ check-in đơn đang ở trạng thái DA_DAT (không check-in đơn đã hủy)
  IF dp.trang_thai <> 'DA_DAT' THEN
    RAISE EXCEPTION 'Dat phong % o trang thai %, khong the check-in',
      dp.dat_phong_id, dp.trang_thai;
  END IF;

  -- 3. Đơn này chưa được check-in trước đó
  IF EXISTS (SELECT 1 FROM luu_tru WHERE dat_phong_id = dp.dat_phong_id) THEN
    RAISE EXCEPTION 'Dat phong % da duoc check-in truoc do', dp.dat_phong_id;
  END IF;

  -- 4. Phòng không đang bảo trì
  IF EXISTS (SELECT 1 FROM phong
             WHERE phong_id = dp.phong_id AND trang_thai = 'BAO_TRI') THEN
    RAISE EXCEPTION 'Phong % dang bao tri, khong the check-in', dp.phong_id;
  END IF;

  -- 5. Phòng không có khách khác đang lưu trú
  IF EXISTS (SELECT 1 FROM luu_tru
             WHERE phong_id = dp.phong_id AND trang_thai = 'DANG_O') THEN
    RAISE EXCEPTION 'Phong % dang co khach luu tru', dp.phong_id;
  END IF;

  -- 6. Tạo lưu trú
  INSERT INTO luu_tru (dat_phong_id, phong_id, nhan_vien_id, trang_thai)
  VALUES (dp.dat_phong_id, dp.phong_id, p_nhan_vien_id, 'DANG_O');
END $$;