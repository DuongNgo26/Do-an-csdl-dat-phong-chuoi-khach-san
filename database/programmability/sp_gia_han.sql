CREATE OR REPLACE PROCEDURE sp_gia_han(p_luu_tru_id int, p_ngay_tra_moi date)
LANGUAGE plpgsql AS $$
DECLARE
  lt luu_tru%ROWTYPE;
  dp dat_phong%ROWTYPE;
  loai int;
  them numeric := 0;
  d date;
BEGIN
  -- 1. Đọc lưu trú và khóa dòng
  SELECT * INTO lt FROM luu_tru WHERE luu_tru_id = p_luu_tru_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Khong tim thay luu tru %', p_luu_tru_id;
  END IF;

  IF lt.trang_thai <> 'DANG_O' THEN
    RAISE EXCEPTION 'Luu tru % khong con dang o, khong the gia han', p_luu_tru_id;
  END IF;

  -- 2. Đọc đặt phòng gốc và khóa dòng
  SELECT * INTO dp FROM dat_phong WHERE dat_phong_id = lt.dat_phong_id FOR UPDATE;

  -- 3. Ngày trả mới phải lớn hơn ngày trả hiện tại
  IF p_ngay_tra_moi <= dp.ngay_tra THEN
    RAISE EXCEPTION 'Ngay tra moi (%) phai lon hon ngay tra hien tai (%)',
      p_ngay_tra_moi, dp.ngay_tra;
  END IF;

  -- 4. Lấy loại phòng để tra giá
  SELECT loai_phong_id INTO loai FROM phong WHERE phong_id = dp.phong_id;

  -- 5. Cộng tiền từng đêm mới: từ ngày trả cũ đến trước ngày trả mới
  d := dp.ngay_tra;
  WHILE d < p_ngay_tra_moi LOOP
    them := them + fn_tinh_gia(loai, d);
    d := d + 1;
  END LOOP;

  -- 6. Cập nhật đặt phòng. EXCLUSION chặn trùng khoảng ngày và báo lỗi rõ
  BEGIN
    UPDATE dat_phong
    SET ngay_tra = p_ngay_tra_moi,
        gia_chot = gia_chot + them
    WHERE dat_phong_id = dp.dat_phong_id;
  EXCEPTION
    WHEN exclusion_violation THEN
      RAISE EXCEPTION 'Khong gia han duoc: phong % da co khach dat trong khoang ngay moi',
        dp.phong_id;
  END;
END $$;