-- Chạy SAU chung-minh-rang-buoc.sql (dữ liệu sạch)
INSERT INTO khuyen_mai (ma, gia_tri, ngay_het_han, so_luot_toi_da, so_luot_da_dung)
VALUES ('KM_TEST', 100000, DATE '2030-12-31', 5, 0);

-- SDP-T1: đặt hợp lệ, không khuyến mãi -> phải thành công
DO $$ BEGIN
  CALL sp_dat_phong(1, 1, DATE '2028-01-10', DATE '2028-01-12', 2, NULL);
  RAISE NOTICE 'SDP-T1 OK: dat phong thanh cong';
END $$;

-- SDP-T2: trùng khoảng ngày trên cùng phòng -> phải bị chặn
DO $$ BEGIN
  CALL sp_dat_phong(1, 1, DATE '2028-01-11', DATE '2028-01-13', 2, NULL);
  RAISE NOTICE 'SDP-T2 THAT BAI: lẽ ra phải bị chặn';
EXCEPTION WHEN OTHERS THEN
  RAISE NOTICE 'SDP-T2 OK: bi chan dung -> %', SQLERRM;
END $$;

-- SDP-T3: có khuyến mãi hợp lệ -> thành công, so_luot_da_dung tăng 1
DO $$ DECLARE km int; BEGIN
  SELECT khuyen_mai_id INTO km FROM khuyen_mai WHERE ma = 'KM_TEST';
  CALL sp_dat_phong(1, 1, DATE '2028-01-20', DATE '2028-01-21', 1, km);
  RAISE NOTICE 'SDP-T3 OK: dat phong co khuyen mai thanh cong';
END $$;
SELECT 'SDP-T3 so_luot' AS ca, ma, so_luot_da_dung FROM khuyen_mai WHERE ma = 'KM_TEST';
-- MONG ĐỢI: so_luot_da_dung = 1

-- SDP-T4: mã khuyến mãi không tồn tại -> phải bị chặn
DO $$ BEGIN
  CALL sp_dat_phong(1, 1, DATE '2028-02-01', DATE '2028-02-02', 1, 99999);
  RAISE NOTICE 'SDP-T4 THAT BAI: lẽ ra phải bị chặn';
EXCEPTION WHEN OTHERS THEN
  RAISE NOTICE 'SDP-T4 OK: bi chan dung -> %', SQLERRM;
END $$;