CREATE OR REPLACE VIEW public.v_hoa_don_tong
WITH (security_invoker = true) AS
SELECT
    hd.hoa_don_id,
    hd.luu_tru_id,
    lt.dat_phong_id,
    lt.phong_id,
    dp.khach_hang_id,
    hd.trang_thai AS trang_thai_hoa_don,
    hd.ngay_lap,
    COALESCE(dp.gia_chot, 0) AS gia_chot_phong,
    COALESCE(dv.tien_dich_vu, 0) AS tien_dich_vu,
    COALESCE(km.gia_tri, 0) AS gia_tri_khuyen_mai,
    GREATEST(
        COALESCE(dp.gia_chot, 0) + COALESCE(dv.tien_dich_vu, 0) - COALESCE(km.gia_tri, 0),
        0
    ) AS tong_thanh_toan
FROM public.hoa_don hd
JOIN public.luu_tru lt ON lt.luu_tru_id = hd.luu_tru_id
JOIN public.dat_phong dp ON dp.dat_phong_id = lt.dat_phong_id
LEFT JOIN public.khuyen_mai km ON km.khuyen_mai_id = dp.khuyen_mai_id
LEFT JOIN (
    SELECT
        luu_tru_id,
        SUM(so_luong * gia_luc_do) AS tien_dich_vu
    FROM public.dich_vu_su_dung
    GROUP BY luu_tru_id
) dv ON dv.luu_tru_id = hd.luu_tru_id;