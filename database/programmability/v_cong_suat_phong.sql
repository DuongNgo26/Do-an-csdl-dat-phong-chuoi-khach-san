CREATE OR REPLACE VIEW public.v_cong_suat_phong
WITH (security_invoker = true) AS
SELECT
    p.phong_id,
    p.loai_phong_id,
    p.so_phong,
    p.trang_thai AS trang_thai_phong,
    COUNT(lt.luu_tru_id) FILTER (WHERE lt.trang_thai = 'DANG_O') AS so_luot_dang_o,
    COUNT(lt.luu_tru_id) FILTER (WHERE lt.trang_thai = 'DA_TRA') AS so_luot_da_tra,
    COUNT(dp.dat_phong_id) FILTER (WHERE dp.trang_thai = 'DA_DAT') AS so_dat_truoc,
    COUNT(dp.dat_phong_id) FILTER (WHERE dp.trang_thai = 'DA_HUY') AS so_lan_huy
FROM public.phong p
LEFT JOIN public.luu_tru lt ON lt.phong_id = p.phong_id
LEFT JOIN public.dat_phong dp ON dp.phong_id = p.phong_id
GROUP BY
    p.phong_id,
    p.loai_phong_id,
    p.so_phong,
    p.trang_thai;