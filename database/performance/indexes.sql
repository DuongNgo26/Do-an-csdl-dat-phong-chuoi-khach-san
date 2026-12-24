-- (1) Composite theo ngay va trang thai: bao cao va tim don theo khoang ngay (Q01, Q02, Q12).
CREATE INDEX IF NOT EXISTS idx_dat_phong_ngay_trang_thai
  ON dat_phong (ngay_nhan, trang_thai);

-- (2) Composite theo khach va ngay: lich su dat phong cua khach (Q07, Q08, Q17, Q19).
CREATE INDEX IF NOT EXISTS idx_dat_phong_khach_ngay
  ON dat_phong (khach_hang_id, ngay_nhan);

-- (3) Partial tren don con hieu luc (khong huy): kiem tra phong trong (Q09, Q10, Q15).
CREATE INDEX IF NOT EXISTS idx_dat_phong_phong_hieu_luc
  ON dat_phong (phong_id, ngay_nhan)
  WHERE trang_thai <> 'DA_HUY';

-- (4) Khoa ngoai phong -> loai phong: moi phep JOIN phong voi loai phong (Q01, Q02, Q15, Q20).
CREATE INDEX IF NOT EXISTS idx_phong_loai_phong
  ON phong (loai_phong_id);

-- (5) Covering cho bang gia: tra gia theo loai phong va ngay, khong can doc bang goc (fn_tinh_gia).
CREATE INDEX IF NOT EXISTS idx_bang_gia_mua_phu
  ON bang_gia_mua (loai_phong_id, ngay_bat_dau, ngay_ket_thuc)
  INCLUDE (gia_moi_dem);

-- (6) Luu tru theo phong va trang thai: kiem tra phong dang co khach (Q14, Q20).
CREATE INDEX IF NOT EXISTS idx_luu_tru_phong_trang_thai
  ON luu_tru (phong_id, trang_thai);
