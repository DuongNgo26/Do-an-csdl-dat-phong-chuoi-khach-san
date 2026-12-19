CREATE OR REPLACE FUNCTION fn_phi_huy(p_dat_phong_id int, p_thoi_diem timestamptz)
RETURNS numeric LANGUAGE plpgsql AS $$
DECLARE dp dat_phong%ROWTYPE; so_dem int;
BEGIN
  SELECT * INTO dp FROM dat_phong WHERE dat_phong_id = p_dat_phong_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'Khong tim thay dat phong'; END IF;
  IF (dp.ngay_nhan::timestamptz - p_thoi_diem) >= interval '24 hours' THEN
    RETURN 0;
  END IF;
  so_dem := dp.ngay_tra - dp.ngay_nhan;
  RETURN ROUND(dp.gia_chot / so_dem, 2);
END $$;