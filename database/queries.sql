-- =====================================================================
-- database/queries.sql  (mục 5.1: 20 truy vấn nghiệp vụ)
-- Phụ trách: Ngô Ánh Dương. Chạy sau khi đã nạp seed_du_lieu_lon.sql.
-- Loại truy vấn:
--   JOIN nhiều bảng: Q01, Q02, Q20
--   OUTER JOIN: Q03, Q04, Q13
--   GROUP BY + HAVING: Q05, Q06, Q18
--   Truy vấn con tương quan: Q07, Q08, Q19
--   CTE (Q09 và Q10 đệ quy): Q09, Q10
--   Window function: Q11, Q12, Q14
--   NOT EXISTS / phép chia: Q15, Q16, Q17
-- Mỗi truy vấn có chú thích: câu hỏi nghiệp vụ và loại truy vấn.
-- =====================================================================
 
-- Q01 [JOIN 4 bảng]
-- Câu hỏi: Đơn đặt phòng có ngày nhận trong tháng 12/2026 kèm tên khách sạn và loại phòng.
SELECT dp.dat_phong_id, ks.ten AS khach_san, lp.ten AS loai_phong, p.so_phong,
       dp.ngay_nhan, dp.ngay_tra, dp.gia_chot, dp.trang_thai
FROM dat_phong dp
JOIN phong p ON p.phong_id = dp.phong_id
JOIN loai_phong lp ON lp.loai_phong_id = p.loai_phong_id
JOIN khach_san ks ON ks.khach_san_id = lp.khach_san_id
WHERE dp.ngay_nhan >= DATE '2026-12-01' AND dp.ngay_nhan < DATE '2027-01-01'
ORDER BY dp.ngay_nhan, dp.dat_phong_id
LIMIT 20;
 
-- Q02 [JOIN 4 bảng + GROUP BY]
-- Câu hỏi: Doanh thu năm 2026 của từng loại phòng ở từng khách sạn (đơn hoàn thành).
SELECT ks.ten AS khach_san, lp.ten AS loai_phong,
       COUNT(*) AS so_don, SUM(dp.gia_chot) AS doanh_thu
FROM dat_phong dp
JOIN phong p ON p.phong_id = dp.phong_id
JOIN loai_phong lp ON lp.loai_phong_id = p.loai_phong_id
JOIN khach_san ks ON ks.khach_san_id = lp.khach_san_id
WHERE dp.trang_thai = 'HOAN_THANH'
  AND dp.ngay_nhan >= DATE '2026-01-01' AND dp.ngay_nhan < DATE '2027-01-01'
GROUP BY ks.ten, lp.ten
ORDER BY ks.ten, doanh_thu DESC;
 
-- Q03 [OUTER JOIN]
-- Câu hỏi: Phòng nào chưa từng có đơn đặt phòng nào?
-- Ghi chú: 0 dòng là kết quả đúng với dữ liệu seed (mọi phòng đều đã có đơn).
SELECT p.phong_id, p.so_phong, lp.ten AS loai_phong
FROM phong p
JOIN loai_phong lp ON lp.loai_phong_id = p.loai_phong_id
LEFT JOIN dat_phong dp ON dp.phong_id = p.phong_id
WHERE dp.dat_phong_id IS NULL
ORDER BY p.phong_id;
 
-- Q04 [OUTER JOIN]
-- Câu hỏi: Khách hàng nào chưa có đơn nào ở trạng thái HOAN_THANH?
-- Ghi chú: 0 dòng là kết quả đúng với dữ liệu seed.
SELECT kh.nguoi_dung_id, kh.ho_ten
FROM khach_hang kh
LEFT JOIN dat_phong dp
  ON dp.khach_hang_id = kh.nguoi_dung_id AND dp.trang_thai = 'HOAN_THANH'
WHERE dp.dat_phong_id IS NULL
ORDER BY kh.nguoi_dung_id;
 
-- Q05 [GROUP BY + HAVING]
-- Câu hỏi: Khách sạn nào có ít nhất 1.000 đơn hoàn thành trong năm 2026, và doanh thu bao nhiêu?
SELECT ks.ten AS khach_san, COUNT(*) AS so_don_hoan_thanh,
       SUM(dp.gia_chot) AS doanh_thu
FROM dat_phong dp
JOIN phong p ON p.phong_id = dp.phong_id
JOIN loai_phong lp ON lp.loai_phong_id = p.loai_phong_id
JOIN khach_san ks ON ks.khach_san_id = lp.khach_san_id
WHERE dp.trang_thai = 'HOAN_THANH'
  AND dp.ngay_nhan >= DATE '2026-01-01' AND dp.ngay_nhan < DATE '2027-01-01'
GROUP BY ks.ten
HAVING COUNT(*) >= 1000
ORDER BY doanh_thu DESC;
 
-- Q06 [GROUP BY + HAVING]
-- Câu hỏi: Loại phòng nào có tỷ lệ hủy từ 3% trở lên (chỉ xét nhóm có trên 100 đơn)?
SELECT lp.ten AS loai_phong, ks.ten AS khach_san, COUNT(*) AS tong_don,
       SUM(CASE WHEN dp.trang_thai = 'DA_HUY' THEN 1 ELSE 0 END) AS so_huy,
       ROUND(100.0 * SUM(CASE WHEN dp.trang_thai = 'DA_HUY' THEN 1 ELSE 0 END)
             / COUNT(*), 2) AS ty_le_huy_pct
FROM dat_phong dp
JOIN phong p ON p.phong_id = dp.phong_id
JOIN loai_phong lp ON lp.loai_phong_id = p.loai_phong_id
JOIN khach_san ks ON ks.khach_san_id = lp.khach_san_id
GROUP BY lp.ten, ks.ten
HAVING COUNT(*) > 100
   AND SUM(CASE WHEN dp.trang_thai = 'DA_HUY' THEN 1 ELSE 0 END) * 1.0 / COUNT(*) >= 0.03
ORDER BY ty_le_huy_pct DESC;
 
-- Q07 [Truy vấn con tương quan]
-- Câu hỏi: Khách nào đặt nhiều đơn hơn trong năm 2026 so với năm 2025? (20 khách đầu)
SELECT kh.nguoi_dung_id, kh.ho_ten,
       (SELECT COUNT(*) FROM dat_phong d
        WHERE d.khach_hang_id = kh.nguoi_dung_id
          AND d.ngay_nhan >= DATE '2026-01-01' AND d.ngay_nhan < DATE '2027-01-01') AS so_don_2026
FROM khach_hang kh
WHERE (SELECT COUNT(*) FROM dat_phong d
       WHERE d.khach_hang_id = kh.nguoi_dung_id
         AND d.ngay_nhan >= DATE '2026-01-01' AND d.ngay_nhan < DATE '2027-01-01')
    > (SELECT COUNT(*) FROM dat_phong d
       WHERE d.khach_hang_id = kh.nguoi_dung_id
         AND d.ngay_nhan >= DATE '2025-01-01' AND d.ngay_nhan < DATE '2026-01-01')
ORDER BY so_don_2026 DESC
LIMIT 20;
 
-- Q08 [Truy vấn con tương quan]
-- Câu hỏi: Ngày nhận phòng gần nhất và tổng số đơn của từng khách (20 khách mới nhất).
SELECT kh.nguoi_dung_id, kh.ho_ten,
       (SELECT MAX(d.ngay_nhan) FROM dat_phong d
        WHERE d.khach_hang_id = kh.nguoi_dung_id) AS ngay_nhan_gan_nhat,
       (SELECT COUNT(*) FROM dat_phong d
        WHERE d.khach_hang_id = kh.nguoi_dung_id) AS tong_so_don
FROM khach_hang kh
ORDER BY ngay_nhan_gan_nhat DESC NULLS LAST
LIMIT 20;
 
-- Q09 [CTE đệ quy]
-- Câu hỏi: Mỗi ngày trong tháng 12/2026, khách sạn 1 có bao nhiêu phòng đang có khách?
WITH RECURSIVE lich AS (
  SELECT DATE '2026-12-01' AS ngay
  UNION ALL
  SELECT ngay + 1 FROM lich WHERE ngay < DATE '2026-12-31'
)
SELECT l.ngay, COUNT(DISTINCT dp.phong_id) AS so_phong_co_khach
FROM lich l
LEFT JOIN (
  SELECT dp.dat_phong_id, dp.phong_id, dp.ngay_nhan, dp.ngay_tra
  FROM dat_phong dp
  JOIN phong p ON p.phong_id = dp.phong_id
  JOIN loai_phong lp ON lp.loai_phong_id = p.loai_phong_id
  WHERE lp.khach_san_id = 1 AND dp.trang_thai <> 'DA_HUY'
) dp ON l.ngay >= dp.ngay_nhan AND l.ngay < dp.ngay_tra
GROUP BY l.ngay
ORDER BY l.ngay;
 
-- Q10 [CTE đệ quy]
-- Câu hỏi: Các chuỗi đặt phòng liền kề (đơn sau nhận phòng đúng ngày đơn trước trả phòng)
--          trong năm 2026, chuỗi nào dài nhất? (10 chuỗi dài nhất)
WITH RECURSIVE chuoi AS (
  -- Gốc: đơn trong 2026 mà không có đơn liền kề phía trước
  SELECT dp.dat_phong_id AS goc_id, dp.phong_id, dp.ngay_nhan, dp.ngay_tra, 1 AS do_dai
  FROM dat_phong dp
  WHERE dp.trang_thai <> 'DA_HUY'
    AND dp.ngay_nhan >= DATE '2026-01-01' AND dp.ngay_nhan < DATE '2027-01-01'
    AND NOT EXISTS (
      SELECT 1 FROM dat_phong tr
      WHERE tr.phong_id = dp.phong_id
        AND tr.trang_thai <> 'DA_HUY'
        AND tr.ngay_tra = dp.ngay_nhan
    )
  UNION ALL
  -- Đệ quy: đơn kế tiếp nhận phòng đúng ngày trả của đơn trước
  SELECT c.goc_id, nx.phong_id, nx.ngay_nhan, nx.ngay_tra, c.do_dai + 1
  FROM chuoi c
  JOIN dat_phong nx ON nx.phong_id = c.phong_id
                   AND nx.ngay_nhan = c.ngay_tra
                   AND nx.trang_thai <> 'DA_HUY'
)
SELECT c.goc_id, MAX(c.do_dai) AS do_dai_chuoi,
       MIN(c.ngay_nhan) AS bat_dau, MAX(c.ngay_tra) AS ket_thuc
FROM chuoi c
GROUP BY c.goc_id
ORDER BY do_dai_chuoi DESC, c.goc_id
LIMIT 10;
 
-- Q11 [Window function: RANK]
-- Câu hỏi: Xếp hạng các khách sạn theo doanh thu năm 2026 (đơn hoàn thành).
WITH doanh_thu AS (
  SELECT ks.khach_san_id, ks.ten, SUM(dp.gia_chot) AS doanh_thu
  FROM dat_phong dp
  JOIN phong p ON p.phong_id = dp.phong_id
  JOIN loai_phong lp ON lp.loai_phong_id = p.loai_phong_id
  JOIN khach_san ks ON ks.khach_san_id = lp.khach_san_id
  WHERE dp.trang_thai = 'HOAN_THANH'
    AND dp.ngay_nhan >= DATE '2026-01-01' AND dp.ngay_nhan < DATE '2027-01-01'
  GROUP BY ks.khach_san_id, ks.ten
)
SELECT ten AS khach_san, doanh_thu,
       RANK() OVER (ORDER BY doanh_thu DESC) AS xep_hang
FROM doanh_thu
ORDER BY xep_hang;
 
-- Q12 [Window function: SUM lũy kế]
-- Câu hỏi: Doanh thu từng tháng năm 2026 của mỗi khách sạn và doanh thu lũy kế đến tháng đó.
WITH thang AS (
  SELECT lp.khach_san_id,
         DATE_TRUNC('month', dp.ngay_nhan)::date AS thang,
         SUM(dp.gia_chot) AS doanh_thu
  FROM dat_phong dp
  JOIN phong p ON p.phong_id = dp.phong_id
  JOIN loai_phong lp ON lp.loai_phong_id = p.loai_phong_id
  WHERE dp.trang_thai = 'HOAN_THANH'
    AND dp.ngay_nhan >= DATE '2026-01-01' AND dp.ngay_nhan < DATE '2027-01-01'
  GROUP BY lp.khach_san_id, DATE_TRUNC('month', dp.ngay_nhan)::date
)
SELECT khach_san_id, thang, doanh_thu,
       SUM(doanh_thu) OVER (PARTITION BY khach_san_id ORDER BY thang
                            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS luy_ke
FROM thang
ORDER BY khach_san_id, thang;
 
-- Q13 [OUTER JOIN]
-- Câu hỏi: Dịch vụ nào không được khách sử dụng lần nào trong năm 2026?
-- Ghi chú: 0 dòng là kết quả đúng nếu mọi dịch vụ đều đã có người dùng.
SELECT dv.dich_vu_id, dv.ten AS dich_vu, ks.ten AS khach_san
FROM dich_vu dv
JOIN khach_san ks ON ks.khach_san_id = dv.khach_san_id
LEFT JOIN dich_vu_su_dung dvsd
  ON dvsd.dich_vu_id = dv.dich_vu_id
 AND dvsd.thoi_diem >= TIMESTAMPTZ '2026-01-01 00:00:00+07'
 AND dvsd.thoi_diem <  TIMESTAMPTZ '2027-01-01 00:00:00+07'
WHERE dvsd.stt IS NULL
ORDER BY ks.ten, dv.ten;
 
-- Q14 [Window function: ROW_NUMBER]
-- Câu hỏi: Nhân viên lập nhiều lưu trú nhất ở mỗi khách sạn là ai?
WITH so_luu_tru AS (
  SELECT nv.khach_san_id, nv.nguoi_dung_id, nv.ho_ten, COUNT(*) AS so_luot
  FROM luu_tru lt
  JOIN nhan_vien nv ON nv.nguoi_dung_id = lt.nhan_vien_id
  GROUP BY nv.khach_san_id, nv.nguoi_dung_id, nv.ho_ten
),
xep AS (
  SELECT s.*,
         ROW_NUMBER() OVER (PARTITION BY khach_san_id
                            ORDER BY so_luot DESC, nguoi_dung_id) AS stt
  FROM so_luu_tru s
)
SELECT khach_san_id, nguoi_dung_id, ho_ten, so_luot
FROM xep
WHERE stt = 1
ORDER BY khach_san_id;
 
-- Q15 [NOT EXISTS]
-- Câu hỏi: Phòng nào không có đơn nào (không hủy) chồng lên tháng 12/2026?
SELECT p.phong_id, p.so_phong, lp.ten AS loai_phong, ks.ten AS khach_san
FROM phong p
JOIN loai_phong lp ON lp.loai_phong_id = p.loai_phong_id
JOIN khach_san ks ON ks.khach_san_id = lp.khach_san_id
WHERE NOT EXISTS (
  SELECT 1
  FROM dat_phong dp
  WHERE dp.phong_id = p.phong_id
    AND dp.trang_thai <> 'DA_HUY'
    AND dp.ngay_nhan < DATE '2027-01-01'
    AND dp.ngay_tra > DATE '2026-12-01'
)
ORDER BY ks.ten, p.so_phong;
 
-- Q16 [NOT EXISTS]
-- Câu hỏi: Lưu trú hoàn thành nào chưa từng dùng dịch vụ nào? (50 dòng đầu)
SELECT dp.dat_phong_id, dp.khach_hang_id, dp.ngay_nhan, dp.ngay_tra
FROM dat_phong dp
JOIN luu_tru lt ON lt.dat_phong_id = dp.dat_phong_id
WHERE dp.trang_thai = 'HOAN_THANH'
  AND NOT EXISTS (
    SELECT 1 FROM dich_vu_su_dung dvsd
    WHERE dvsd.luu_tru_id = lt.luu_tru_id
  )
ORDER BY dp.dat_phong_id
LIMIT 50;
 
-- Q17 [Phép chia]
-- Câu hỏi: Khách nào đã từng lưu trú tại MỌI khách sạn của chuỗi? (20 khách đầu)
-- Ghi chú: 0 dòng là kết quả hợp lệ nếu không khách nào đã ở đủ mọi khách sạn.
SELECT kh.nguoi_dung_id, kh.ho_ten
FROM khach_hang kh
WHERE NOT EXISTS (
  SELECT 1
  FROM khach_san ks
  WHERE NOT EXISTS (
    SELECT 1
    FROM dat_phong dp
    JOIN luu_tru lt ON lt.dat_phong_id = dp.dat_phong_id
    JOIN phong p ON p.phong_id = dp.phong_id
    JOIN loai_phong lp ON lp.loai_phong_id = p.loai_phong_id
    WHERE dp.khach_hang_id = kh.nguoi_dung_id
      AND lp.khach_san_id = ks.khach_san_id
  )
)
ORDER BY kh.nguoi_dung_id
LIMIT 20;
 
-- Q18 [Phép chia dạng GROUP BY]
-- Câu hỏi: Tên loại phòng nào xuất hiện ở MỌI khách sạn của chuỗi?
SELECT lp.ten AS loai_phong
FROM loai_phong lp
GROUP BY lp.ten
HAVING COUNT(DISTINCT lp.khach_san_id) = (SELECT COUNT(*) FROM khach_san);
 
-- Q19 [Truy vấn con tương quan]
-- Câu hỏi: Khách nào có số đơn bị hủy cao hơn mức trung bình của mọi khách? (20 khách đầu)
SELECT kh.nguoi_dung_id, kh.ho_ten,
       (SELECT COUNT(*) FROM dat_phong d
        WHERE d.khach_hang_id = kh.nguoi_dung_id AND d.trang_thai = 'DA_HUY') AS so_huy
FROM khach_hang kh
WHERE (SELECT COUNT(*) FROM dat_phong d
       WHERE d.khach_hang_id = kh.nguoi_dung_id AND d.trang_thai = 'DA_HUY')
    > (SELECT AVG(t.so_huy) FROM (
         SELECT COUNT(*) AS so_huy FROM khach_hang k2
         LEFT JOIN dat_phong d2 ON d2.khach_hang_id = k2.nguoi_dung_id
                               AND d2.trang_thai = 'DA_HUY'
         GROUP BY k2.nguoi_dung_id) t)
ORDER BY so_huy DESC
LIMIT 20;
 
-- Q20 [JOIN 5 bảng + GROUP BY]
-- Câu hỏi: Tổng tiền thu được năm 2026 theo khách sạn và phương thức thanh toán.
SELECT ks.ten AS khach_san, tt.phuong_thuc,
       COUNT(*) AS so_giao_dich, SUM(tt.so_tien) AS tong_tien
FROM thanh_toan tt
JOIN hoa_don hd ON hd.hoa_don_id = tt.hoa_don_id
JOIN luu_tru lt ON lt.luu_tru_id = hd.luu_tru_id
JOIN phong p ON p.phong_id = lt.phong_id
JOIN loai_phong lp ON lp.loai_phong_id = p.loai_phong_id
JOIN khach_san ks ON ks.khach_san_id = lp.khach_san_id
WHERE tt.thoi_diem >= TIMESTAMPTZ '2026-01-01 00:00:00+07'
  AND tt.thoi_diem <  TIMESTAMPTZ '2027-01-01 00:00:00+07'
GROUP BY ks.ten, tt.phuong_thuc
ORDER BY ks.ten, tt.phuong_thuc;
