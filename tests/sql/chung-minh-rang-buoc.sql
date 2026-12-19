-- =====================================================================
-- MỤC 4.1: CHỨNG MINH RÀNG BUỘC TOÀN VẸN
-- Mỗi ca ghi rõ MONG ĐỢI. Lỗi là KẾT QUẢ ĐÚNG với ca bị từ chối.
-- =====================================================================

-- ---------- Dọn dữ liệu cũ và tạo dữ liệu nền ----------
TRUNCATE dat_phong, luu_tru, hoa_don, thanh_toan, dich_vu_su_dung,
         bang_gia_mua, khuyen_mai, phong, loai_phong, khach_san,
         nhan_vien, khach_hang, nguoi_dung RESTART IDENTITY CASCADE;

INSERT INTO nguoi_dung (ten_dang_nhap, mat_khau_hash, vai_tro)
  VALUES ('kh_test', 'hash_test', 'KHACH');
INSERT INTO khach_hang (nguoi_dung_id, ho_ten, so_dien_thoai, email, cccd)
  VALUES (1, 'Nguyen Van Test', '0900000001', 'test@test.vn', '001099000001');
INSERT INTO khach_san (ten, thanh_pho, dia_chi, so_sao)
  VALUES ('KS Kiem Chung', 'Ha Noi', 'Duong Test', 5);
INSERT INTO loai_phong (khach_san_id, ten, suc_chua, gia_co_ban)
  VALUES (1, 'Deluxe', 2, 1500000);
INSERT INTO phong (loai_phong_id, so_phong) VALUES (1, '101');

-- ---------- T1: đặt phòng hợp lệ ----------
-- MONG ĐỢI: INSERT 0 1 (thành công)
INSERT INTO dat_phong (khach_hang_id, phong_id, ngay_nhan, ngay_tra, so_khach, gia_chot)
VALUES (1, 1, '2026-12-10', '2026-12-13', 2, 4500000);

-- ---------- T2: đặt trùng ngày trên cùng phòng (BR01) ----------
-- MONG ĐỢI: LỖI exclusion violation "ex_dat_phong_khoang_ngay"
INSERT INTO dat_phong (khach_hang_id, phong_id, ngay_nhan, ngay_tra, so_khach, gia_chot)
VALUES (1, 1, '2026-12-11', '2026-12-12', 2, 1500000);

-- ---------- T3: ngày trả bằng ngày nhận (BR02) ----------
-- MONG ĐỢI: LỖI check violation "ck_dat_phong_ngay"
INSERT INTO dat_phong (khach_hang_id, phong_id, ngay_nhan, ngay_tra, so_khach, gia_chot)
VALUES (1, 1, '2026-12-20', '2026-12-20', 2, 1500000);

-- ---------- T4: giá mùa chồng chéo (BR05) ----------
-- Mùa 1 hợp lệ: MONG ĐỢI INSERT 0 1
INSERT INTO bang_gia_mua (loai_phong_id, ten_mua, ngay_bat_dau, ngay_ket_thuc, gia_moi_dem)
VALUES (1, 'Cao diem He', '2026-06-01', '2026-08-31', 2000000);
-- Mùa 2 chồng lên mùa 1: MONG ĐỢI LỖI exclusion "ex_bang_gia_khoang_ngay"
INSERT INTO bang_gia_mua (loai_phong_id, ten_mua, ngay_bat_dau, ngay_ket_thuc, gia_moi_dem)
VALUES (1, 'Mua Chong', '2026-08-15', '2026-09-15', 2200000);

-- ---------- T5: đặt trùng sau khi hủy (điều kiện WHERE của BR01) ----------
-- Hủy đơn T1 rồi đặt lại đúng khoảng ngày: MONG ĐỢI thành công
UPDATE dat_phong SET trang_thai = 'DA_HUY' WHERE dat_phong_id = 1;
INSERT INTO dat_phong (khach_hang_id, phong_id, ngay_nhan, ngay_tra, so_khach, gia_chot)
VALUES (1, 1, '2026-12-10', '2026-12-13', 2, 4500000);

-- ---------- T6: số khách không hợp lệ (CHECK so_khach > 0) ----------
-- MONG ĐỢI: LỖI check violation "ck_dat_phong_so_khach"
INSERT INTO dat_phong (khach_hang_id, phong_id, ngay_nhan, ngay_tra, so_khach, gia_chot)
VALUES (1, 1, '2026-12-20', '2026-12-22', 0, 1500000);

-- ---------- T7: số sao ngoài khoảng 1–5 (CHECK) ----------
-- MONG ĐỢI: LỖI check violation "ck_khach_san_so_sao"
INSERT INTO khach_san (ten, thanh_pho, dia_chi, so_sao)
VALUES ('KS Sai Sao', 'Ha Noi', 'X', 6);

-- ---------- T8: khuyến mãi dùng vượt số lượt (CHECK) ----------
-- MONG ĐỢI: LỖI check violation "ck_khuyen_mai_luot"
INSERT INTO khuyen_mai (ma, gia_tri, ngay_het_han, so_luot_toi_da, so_luot_da_dung)
VALUES ('TEST_LUOT', 100000, '2026-12-31', 5, 6);

-- ---------- T9: giá âm (CHECK) ----------
-- MONG ĐỢI: LỖI check violation "ck_loai_phong_gia"
INSERT INTO loai_phong (khach_san_id, ten, suc_chua, gia_co_ban)
VALUES (1, 'Gia Am', 2, -100);

-- ---------- T10: UNIQUE tên khách sạn ----------
-- MONG ĐỢI: LỖI duplicate key "khach_san_ten_key"
INSERT INTO khach_san (ten, thanh_pho, dia_chi, so_sao)
VALUES ('KS Kiem Chung', 'Da Nang', 'Y', 4);

-- ---------- Kết thúc: đếm dữ liệu còn lại ----------
-- MONG ĐỢI: dat_phong có 2 dòng (T1 đã hủy + T5), bang_gia_mua có 1 dòng
SELECT COUNT(*) AS so_dat_phong FROM dat_phong;
SELECT COUNT(*) AS so_bang_gia_mua FROM bang_gia_mua;