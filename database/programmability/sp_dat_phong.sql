CREATE OR REPLACE PROCEDURE sp_dat_phong(
  p_khach_hang_id int, p_phong_id int, p_ngay_nhan date, p_ngay_tra date,
  p_so_khach int, p_khuyen_mai_id int DEFAULT NULL)
LANGUAGE plpgsql AS $$
DECLARE loai int; tong numeric := 0; i int;
BEGIN
  SELECT loai_phong_id INTO loai FROM phong WHERE phong_id = p_phong_id;
  IF loai IS NULL THEN RAISE EXCEPTION 'Phong khong ton tai'; END IF;
  IF p_khuyen_mai_id IS NOT NULL THEN
    PERFORM 1 FROM khuyen_mai
      WHERE khuyen_mai_id = p_khuyen_mai_id
        AND ngay_het_han >= CURRENT_DATE
        AND so_luot_da_dung < so_luot_toi_da
      FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Ma khuyen mai khong hop le hoac het luot'; END IF;
    UPDATE khuyen_mai SET so_luot_da_dung = so_luot_da_dung + 1
      WHERE khuyen_mai_id = p_khuyen_mai_id;
  END IF;
  FOR i IN 0 .. (p_ngay_tra - p_ngay_nhan) - 1 LOOP
    tong := tong + fn_tinh_gia(loai, p_ngay_nhan + i);
  END LOOP;
  INSERT INTO dat_phong (khach_hang_id, phong_id, khuyen_mai_id,
                         ngay_nhan, ngay_tra, so_khach, gia_chot)
  VALUES (p_khach_hang_id, p_phong_id, p_khuyen_mai_id,
          p_ngay_nhan, p_ngay_tra, p_so_khach, tong);
EXCEPTION
  WHEN exclusion_violation THEN RAISE EXCEPTION 'Phong da duoc dat trong khoang ngay nay';
END $$;