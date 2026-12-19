INSERT INTO dat_phong (khach_hang_id, phong_id, ngay_nhan, ngay_tra, so_khach, gia_chot)
VALUES (1, 1, DATE '2027-03-10', DATE '2027-03-12', 2, 3000000);

SELECT 'huy_som' AS ca,
       fn_phi_huy((SELECT MAX(dat_phong_id) FROM dat_phong),
                  TIMESTAMPTZ '2027-03-08 12:00:00+07') AS phi;   -- MONG ĐỢI 0
SELECT 'huy_gan' AS ca,
       fn_phi_huy((SELECT MAX(dat_phong_id) FROM dat_phong),
                  TIMESTAMPTZ '2027-03-09 12:00:00+07') AS phi;   -- MONG ĐỢI 1500000.00