\timing on

\echo 'Q07 truoc'
EXPLAIN (ANALYZE, BUFFERS)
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

\echo 'Q19 truoc'
EXPLAIN (ANALYZE, BUFFERS)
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

\echo 'Q08 truoc'
EXPLAIN (ANALYZE, BUFFERS)
SELECT kh.nguoi_dung_id, kh.ho_ten,
       (SELECT MAX(d.ngay_nhan) FROM dat_phong d
        WHERE d.khach_hang_id = kh.nguoi_dung_id) AS ngay_nhan_gan_nhat,
       (SELECT COUNT(*) FROM dat_phong d
        WHERE d.khach_hang_id = kh.nguoi_dung_id) AS tong_so_don
FROM khach_hang kh
ORDER BY ngay_nhan_gan_nhat DESC NULLS LAST
LIMIT 20;
