DROP VIEW IF EXISTS public.v_cong_suat_phong;

CREATE OR REPLACE VIEW public.thong_ke_luot_phong
WITH (security_invoker = true) AS
SELECT
    p.phong_id,
    p.loai_phong_id,
    p.so_phong,
    p.trang_thai AS trang_thai_phong,
    COALESCE(lt.so_dang_o, 0) AS so_luot_dang_o,
    COALESCE(lt.so_da_tra, 0) AS so_luot_da_tra,
    COALESCE(dp.so_dat_truoc, 0) AS so_dat_truoc,
    COALESCE(dp.so_da_huy, 0) AS so_lan_huy
FROM public.phong p
LEFT JOIN (
    SELECT
        phong_id,
        COUNT(*) FILTER (WHERE trang_thai = 'DANG_O') AS so_dang_o,
        COUNT(*) FILTER (WHERE trang_thai = 'DA_TRA') AS so_da_tra
    FROM public.luu_tru
    GROUP BY phong_id
) lt ON lt.phong_id = p.phong_id
LEFT JOIN (
    SELECT
        phong_id,
        COUNT(*) FILTER (WHERE trang_thai = 'DA_DAT') AS so_dat_truoc,
        COUNT(*) FILTER (WHERE trang_thai = 'DA_HUY') AS so_da_huy
    FROM public.dat_phong
    GROUP BY phong_id
) dp ON dp.phong_id = p.phong_id;

-- KIỂM TRA VIEW
SELECT * FROM public.thong_ke_luot_phong;