CREATE OR REPLACE FUNCTION fn_tinh_gia(p_loai_phong_id int, p_ngay date)
RETURNS numeric LANGUAGE sql STABLE AS $$
  SELECT COALESCE(
    (SELECT b.gia_moi_dem FROM bang_gia_mua b
      WHERE b.loai_phong_id = p_loai_phong_id
        AND p_ngay BETWEEN b.ngay_bat_dau AND b.ngay_ket_thuc
      LIMIT 1),
    (SELECT l.gia_co_ban FROM loai_phong l
      WHERE l.loai_phong_id = p_loai_phong_id)
  );
$$;