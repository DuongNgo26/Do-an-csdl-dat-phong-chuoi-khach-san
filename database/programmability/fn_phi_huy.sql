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
  RETURN dp.gia_chot / so_dem;
END $$;
-- ---------- Thử fn_phi_huy ----------
SET TIME ZONE 'Asia/Ho_Chi_Minh';

-- Tạo đặt phòng riêng cho việc thử (ngày nhận 20/12/2026, 2 đêm, giá chốt 3000000)
INSERT INTO dat_phong (khach_hang_id, phong_id, ngay_nhan, ngay_tra, so_khach, gia_chot)
VALUES (1, 1, DATE '2026-12-20', DATE '2026-12-22', 2, 3000000)
RETURNING dat_phong_id;

-- T1: hủy trước ngày nhận hơn 24 giờ (hủy lúc 18/12 12:00) -> phí 0
SELECT 'huy_som' AS ca,
       fn_phi_huy((SELECT MAX(dat_phong_id) FROM dat_phong),
                  TIMESTAMPTZ '2026-12-18 12:00:00+07') AS phi;   -- MONG ĐỢI: 0

-- T2: hủy trong vòng 24 giờ trước ngày nhận (hủy lúc 19/12 12:00) -> phí 1 đêm = 3000000 / 2 = 1500000
SELECT 'huy_gan' AS ca,
       fn_phi_huy((SELECT MAX(dat_phong_id) FROM dat_phong),
                  TIMESTAMPTZ '2026-12-19 12:00:00+07') AS phi;   -- MONG ĐỢI: 1500000.00