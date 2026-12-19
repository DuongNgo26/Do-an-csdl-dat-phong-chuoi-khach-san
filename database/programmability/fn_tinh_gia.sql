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
-- ---------- Thử fn_tinh_gia ----------
SET TIME ZONE 'Asia/Ho_Chi_Minh';

-- T1: ngày ngoài mùa -> phải trả giá cơ bản 1500000
SELECT 'ngoai_mua' AS ca, fn_tinh_gia(1, DATE '2026-11-01') AS ket_qua;   -- MONG ĐỢI: 1500000.00

-- T2: ngày trong mùa Cao điểm Hè (01/06 đến 31/08) -> phải trả 2000000
SELECT 'trong_mua' AS ca, fn_tinh_gia(1, DATE '2026-07-15') AS ket_qua;   -- MONG ĐỢI: 2000000.00

-- T3: ngày đúng biên đầu mùa -> phải trả 2000000 (BETWEEN gồm biên)
SELECT 'bien_dau' AS ca, fn_tinh_gia(1, DATE '2026-06-01') AS ket_qua;    -- MONG ĐỢI: 2000000.00

-- T4: ngày sau biên cuối mùa -> phải trả giá cơ bản 1500000
SELECT 'sau_mua' AS ca, fn_tinh_gia(1, DATE '2026-09-01') AS ket_qua;     -- MONG ĐỢI: 1500000.00
    