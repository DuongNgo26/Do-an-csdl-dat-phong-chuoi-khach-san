-- =====================================================================
-- database/seed/seed_du_lieu_lon.sql
-- Sinh dữ liệu lớn cho Chương 5 bằng script (tiếng Việt, đúng ràng buộc)
-- Quy mô: 5 khách sạn, 15 loại phòng, 300 phòng,
--         2.010 người dùng khách, 10 nhân viên,
--         khoảng 130.000 đặt phòng (01/01/2025 đến 31/12/2027),
--         khoảng 80.000 lưu trú đã trả, hóa đơn, thanh toán, dịch vụ.
-- CHẠY TRÊN DATABASE TEST. Lệnh đầu tiên XÓA toàn bộ dữ liệu hiện có.
-- Điều kiện: đã áp dụng migration, đã nạp fn_tinh_gia.sql
--            và trg_phong_suc_chua.sql.
-- =====================================================================
 
SELECT setseed(0.42);
 
TRUNCATE nhat_ky_audit, thanh_toan, hoa_don, dich_vu_su_dung, luu_tru,
         dat_phong, khuyen_mai, bang_gia_mua, phong, loai_phong, dich_vu,
         nhan_vien, khach_hang, khach_san, nguoi_dung
RESTART IDENTITY CASCADE;
 
-- ---------- 1. Khách sạn ----------
INSERT INTO khach_san (ten, thanh_pho, dia_chi, so_sao, trang_thai) VALUES
  ('Grand Hotel Hà Nội',   'Hà Nội',          '12 Lý Thường Kiệt, Hoàn Kiếm', 5, true),
  ('Sunrise Đà Nẵng',      'Đà Nẵng',         '45 Võ Nguyên Giáp, Sơn Trà',   4, true),
  ('Saigon Riverside',     'TP. Hồ Chí Minh', '88 Nguyễn Huệ, Quận 1',        5, true),
  ('Biển Xanh Nha Trang',  'Nha Trang',       '20 Trần Phú, Lộc Thọ',         3, true),
  ('Đồi Thông Đà Lạt',     'Đà Lạt',          '7 Phan Đình Phùng, Phường 2',  4, true);
 
-- ---------- 2. Loại phòng (3 loại cho mỗi khách sạn) ----------
INSERT INTO loai_phong (khach_san_id, ten, suc_chua, gia_co_ban)
SELECT ks.khach_san_id, lp.ten, lp.suc_chua, lp.gia
FROM khach_san ks
CROSS JOIN (VALUES
  ('Standard', 2, 800000::numeric),
  ('Deluxe',   2, 1200000::numeric),
  ('Suite',    4, 2500000::numeric)
) AS lp(ten, suc_chua, gia);
 
-- ---------- 3. Phòng (20 phòng cho mỗi loại, 2% đang bảo trì) ----------
INSERT INTO phong (loai_phong_id, so_phong, trang_thai)
SELECT l.loai_phong_id,
       (100 + g)::text,
       CASE WHEN random() < 0.02
            THEN 'BAO_TRI'::"TrangThaiPhong"
            ELSE 'SAN_SANG'::"TrangThaiPhong" END
FROM loai_phong l
CROSS JOIN generate_series(1, 20) AS g;
 
-- ---------- 4. Bảng giá theo mùa (2 mùa mỗi năm, không chồng chéo) ----------
INSERT INTO bang_gia_mua (loai_phong_id, ten_mua, ngay_bat_dau, ngay_ket_thuc, gia_moi_dem)
SELECT l.loai_phong_id, 'Cao điểm Hè ' || y,
       make_date(y, 6, 1), make_date(y, 8, 31), round(l.gia_co_ban * 1.40, 2)
FROM loai_phong l
CROSS JOIN generate_series(2025, 2027) AS y
UNION ALL
SELECT l.loai_phong_id, 'Cuối năm ' || y,
       make_date(y, 12, 20), make_date(y, 12, 31), round(l.gia_co_ban * 1.60, 2)
FROM loai_phong l
CROSS JOIN generate_series(2025, 2027) AS y;
 
-- ---------- 5. Khuyến mãi toàn chuỗi (10 mã) ----------
INSERT INTO khuyen_mai (khach_san_id, ma, gia_tri, ngay_het_han, so_luot_toi_da, so_luot_da_dung)
SELECT NULL,
       'KM' || LPAD(g::text, 3, '0'),
       (100000 * (1 + g % 3))::numeric,
       DATE '2030-12-31', 100000, 0
FROM generate_series(1, 10) AS g;
 
-- ---------- 6. Người dùng: 10 nhân viên và 2.000 khách ----------
INSERT INTO nguoi_dung (ten_dang_nhap, mat_khau_hash, vai_tro)
SELECT 'nv' || LPAD(g::text, 3, '0'), 'hash_seed', 'LE_TAN'::"VaiTro"
FROM generate_series(1, 10) AS g;
 
INSERT INTO nguoi_dung (ten_dang_nhap, mat_khau_hash, vai_tro)
SELECT 'kh' || LPAD(g::text, 5, '0'), 'hash_seed', 'KHACH'::"VaiTro"
FROM generate_series(1, 2000) AS g;
 
INSERT INTO nhan_vien (nguoi_dung_id, khach_san_id, ho_ten, so_dien_thoai)
SELECT nd.nguoi_dung_id,
       ((ROW_NUMBER() OVER (ORDER BY nd.nguoi_dung_id) - 1) / 2) + 1,
       (ARRAY['Nguyễn','Trần','Lê','Phạm','Hoàng','Huỳnh','Phan','Vũ','Đặng','Bùi'])[1 + floor(random()*10)::int]
         || ' ' || (ARRAY['Văn','Thị','Minh','Thanh','Ngọc','Anh','Thu','Quốc'])[1 + floor(random()*8)::int]
         || ' ' || (ARRAY['Bình','Châu','Dũng','Hà','Hải','Lan','Mai','Nam','Thảo','Yến'])[1 + floor(random()*10)::int],
       '08' || LPAD((20000000 + nd.nguoi_dung_id * 53)::text, 8, '0')
FROM nguoi_dung nd
WHERE nd.vai_tro = 'LE_TAN'::"VaiTro";
 
INSERT INTO khach_hang (nguoi_dung_id, ho_ten, so_dien_thoai, email, cccd)
SELECT nd.nguoi_dung_id,
       (ARRAY['Nguyễn','Trần','Lê','Phạm','Hoàng','Huỳnh','Phan','Vũ','Võ','Đặng','Bùi','Đỗ'])[1 + floor(random()*12)::int]
         || ' ' || (ARRAY['Văn','Thị','Hữu','Minh','Thanh','Ngọc','Anh','Thu','Quốc','Đức'])[1 + floor(random()*10)::int]
         || ' ' || (ARRAY['An','Bình','Châu','Dũng','Giang','Hà','Hải','Hương','Khánh','Lan','Long','Mai','Nam','Phúc','Quang','Thảo','Trang','Tuấn','Vy','Yến'])[1 + floor(random()*20)::int],
       '09' || LPAD((10000000 + nd.nguoi_dung_id * 37)::text, 8, '0'),
       'kh' || LPAD(nd.nguoi_dung_id::text, 5, '0') || '@test.vn',
       LPAD((10000000000 + nd.nguoi_dung_id * 17)::text, 12, '0')
FROM nguoi_dung nd
WHERE nd.vai_tro = 'KHACH'::"VaiTro";
 
-- ---------- 7. Dịch vụ (3 dịch vụ cho mỗi khách sạn) ----------
INSERT INTO dich_vu (khach_san_id, ten, don_vi, don_gia)
SELECT ks.khach_san_id, dv.ten, dv.don_vi, dv.don_gia
FROM khach_san ks
CROSS JOIN (VALUES
  ('Giặt ủi nhanh',    'kg',   80000::numeric),
  ('Spa thư giãn',     'lượt', 650000::numeric),
  ('Đưa đón sân bay',  'lượt', 350000::numeric)
) AS dv(ten, don_vi, don_gia);
 
-- ---------- 8. Tắt trigger ghi nhật ký khi nạp hàng loạt ----------
-- Trigger BR06 (sức chứa) VẪN BẬT để dữ liệu đúng ràng buộc.
ALTER TABLE dat_phong DISABLE TRIGGER trg_audit_dat_phong;
ALTER TABLE luu_tru DISABLE TRIGGER trg_audit_luu_tru;
ALTER TABLE hoa_don DISABLE TRIGGER trg_audit_hoa_don;
ALTER TABLE thanh_toan DISABLE TRIGGER trg_audit_thanh_toan;
 
-- ---------- 9. Đặt phòng: nối tiếp theo từng phòng, không chồng khoảng ngày ----------
DO $$
DECLARE
  p        RECORD;
  kh_ids   int[];
  km_ids   int[];
  hom_nay  date := CURRENT_DATE;
  ngay_bd  date := DATE '2025-01-01';
  ngay_kt  date := DATE '2027-12-31';
  d        date;
  so_dem   int;
  nghi     int;
  so_kh    int;
  kh_id    int;
  km_id    int;
  tong     numeric;
  tt       "TrangThaiDatPhong";
BEGIN
  SELECT array_agg(nguoi_dung_id) INTO kh_ids FROM khach_hang;
  SELECT array_agg(khuyen_mai_id) INTO km_ids FROM khuyen_mai;
 
  FOR p IN
    SELECT ph.phong_id, ph.loai_phong_id, lp.suc_chua
    FROM phong ph
    JOIN loai_phong lp ON lp.loai_phong_id = ph.loai_phong_id
    ORDER BY ph.phong_id
  LOOP
    d := ngay_bd + floor(random() * 3)::int;
    WHILE d <= ngay_kt LOOP
      so_dem := 1 + floor(random() * 3)::int;      -- 1 đến 3 đêm
      nghi   := floor(random() * 2)::int;          -- 0 hoặc 1 đêm trống
      kh_id  := kh_ids[1 + floor(random() * array_length(kh_ids, 1))::int];
      IF random() < 0.03 THEN
        km_id := km_ids[1 + floor(random() * array_length(km_ids, 1))::int];
      ELSE
        km_id := NULL;
      END IF;
      so_kh := 1 + floor(random() * p.suc_chua)::int;   -- không vượt sức chứa
      tong  := (SELECT COALESCE(SUM(fn_tinh_gia(p.loai_phong_id, d + g)), 0)
                FROM generate_series(0, so_dem - 1) AS g);
      IF d + so_dem <= hom_nay THEN
        IF random() < 0.05 THEN tt := 'DA_HUY'; ELSE tt := 'HOAN_THANH'; END IF;
      ELSE
        tt := 'DA_DAT';
      END IF;
      INSERT INTO dat_phong (khach_hang_id, phong_id, khuyen_mai_id,
                             ngay_nhan, ngay_tra, so_khach, gia_chot, trang_thai)
      VALUES (kh_id, p.phong_id, km_id, d, d + so_dem, so_kh, tong, tt);
      d := d + so_dem + nghi;
    END LOOP;
  END LOOP;
END $$;
 
-- ---------- 10. Lưu trú đã trả cho đặt phòng đã hoàn thành ----------
-- Nhân viên được chọn ngẫu nhiên trong ĐÚNG khách sạn của phòng.
INSERT INTO luu_tru (dat_phong_id, phong_id, nhan_vien_id, gio_check_in, gio_check_out, trang_thai)
SELECT dp.dat_phong_id, dp.phong_id, nv.nguoi_dung_id,
       (dp.ngay_nhan::timestamp + interval '14 hours') AT TIME ZONE 'Asia/Ho_Chi_Minh',
       (dp.ngay_tra::timestamp + interval '12 hours') AT TIME ZONE 'Asia/Ho_Chi_Minh',
       'DA_TRA'::"TrangThaiLuuTru"
FROM dat_phong dp
JOIN phong ph ON ph.phong_id = dp.phong_id
JOIN loai_phong lp ON lp.loai_phong_id = ph.loai_phong_id
JOIN LATERAL (
  SELECT n.nguoi_dung_id
  FROM nhan_vien n
  WHERE n.khach_san_id = lp.khach_san_id
  ORDER BY random()
  LIMIT 1
) nv ON TRUE
WHERE dp.trang_thai = 'HOAN_THANH'::"TrangThaiDatPhong";
 
-- ---------- 11. Dịch vụ sử dụng (khoảng 30% lưu trú) ----------
INSERT INTO dich_vu_su_dung (luu_tru_id, stt, dich_vu_id, so_luong, gia_luc_do, thoi_diem)
SELECT lt.luu_tru_id, 1, dv.dich_vu_id,
       1 + floor(random() * 3)::int,
       dv.don_gia,
       lt.gio_check_out - interval '1 hour'
FROM luu_tru lt
JOIN phong ph ON ph.phong_id = lt.phong_id
JOIN loai_phong lp ON lp.loai_phong_id = ph.loai_phong_id
JOIN LATERAL (
  SELECT d.dich_vu_id, d.don_gia
  FROM dich_vu d
  WHERE d.khach_san_id = lp.khach_san_id
  ORDER BY random()
  LIMIT 1
) dv ON TRUE
WHERE random() < 0.30;
 
-- ---------- 12. Hóa đơn và thanh toán cho lưu trú đã trả ----------
INSERT INTO hoa_don (luu_tru_id, trang_thai, ngay_lap)
SELECT lt.luu_tru_id, 'DA_THANH_TOAN'::"TrangThaiHoaDon", lt.gio_check_out
FROM luu_tru lt
WHERE lt.trang_thai = 'DA_TRA'::"TrangThaiLuuTru";
 
INSERT INTO thanh_toan (hoa_don_id, nhan_vien_id, so_tien, phuong_thuc, thoi_diem)
SELECT hd.hoa_don_id,
       lt.nhan_vien_id,
       GREATEST(
         dp.gia_chot
         + COALESCE((SELECT SUM(d.so_luong * d.gia_luc_do)
                     FROM dich_vu_su_dung d
                     WHERE d.luu_tru_id = lt.luu_tru_id), 0)
         - COALESCE((SELECT km.gia_tri
                     FROM khuyen_mai km
                     WHERE km.khuyen_mai_id = dp.khuyen_mai_id), 0),
         0),
       (ARRAY['TIEN_MAT','THE','CHUYEN_KHOAN'])[1 + floor(random() * 3)::int]::"PhuongThucThanhToan",
       lt.gio_check_out
FROM hoa_don hd
JOIN luu_tru lt ON lt.luu_tru_id = hd.luu_tru_id
JOIN dat_phong dp ON dp.dat_phong_id = lt.dat_phong_id;
 
-- ---------- 13. Bật lại trigger ghi nhật ký ----------
ALTER TABLE dat_phong ENABLE TRIGGER trg_audit_dat_phong;
ALTER TABLE luu_tru ENABLE TRIGGER trg_audit_luu_tru;
ALTER TABLE hoa_don ENABLE TRIGGER trg_audit_hoa_don;
ALTER TABLE thanh_toan ENABLE TRIGGER trg_audit_thanh_toan;
 
-- ---------- 14. Thống kê và cập nhật bộ đếm của PostgreSQL ----------
ANALYZE;
 
SELECT 'khach_san' AS bang, COUNT(*) AS so_dong FROM khach_san
UNION ALL SELECT 'phong', COUNT(*) FROM phong
UNION ALL SELECT 'khach_hang', COUNT(*) FROM khach_hang
UNION ALL SELECT 'dat_phong', COUNT(*) FROM dat_phong
UNION ALL SELECT 'luu_tru', COUNT(*) FROM luu_tru
UNION ALL SELECT 'hoa_don', COUNT(*) FROM hoa_don
UNION ALL SELECT 'thanh_toan', COUNT(*) FROM thanh_toan
UNION ALL SELECT 'dich_vu_su_dung', COUNT(*) FROM dich_vu_su_dung;
 
SELECT tgname, tgenabled
FROM pg_trigger
WHERE tgrelid = 'dat_phong'::regclass AND NOT tgisinternal;
