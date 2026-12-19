CREATE OR REPLACE VIEW public.v_dat_phong_le_tan
WITH (security_invoker = true) AS
SELECT
    dp.dat_phong_id,
    dp.khach_hang_id,
    dp.phong_id,
    p.so_phong,
    dp.ngay_nhan,
    dp.ngay_tra,
    dp.so_khach,
    dp.trang_thai AS trang_thai_dat_phong,
    lt.luu_tru_id,
    lt.gio_check_in,
    lt.gio_check_out,
    lt.trang_thai AS trang_thai_luu_tru
FROM public.dat_phong dp
LEFT JOIN public.phong p ON p.phong_id = dp.phong_id
LEFT JOIN public.luu_tru lt ON lt.dat_phong_id = dp.dat_phong_id;