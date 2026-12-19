ALTER TABLE phong ENABLE ROW LEVEL SECURITY;
ALTER TABLE phong FORCE ROW LEVEL SECURITY;
ALTER TABLE dat_phong ENABLE ROW LEVEL SECURITY;
ALTER TABLE dat_phong FORCE ROW LEVEL SECURITY;
 
CREATE POLICY phong_theo_khach_san ON phong
  FOR ALL
  USING (EXISTS (SELECT 1 FROM loai_phong l
    WHERE l.loai_phong_id = phong.loai_phong_id
      AND l.khach_san_id = NULLIF(current_setting('app.khach_san_id', true), '')::int))
  WITH CHECK (EXISTS (SELECT 1 FROM loai_phong l
    WHERE l.loai_phong_id = phong.loai_phong_id
      AND l.khach_san_id = NULLIF(current_setting('app.khach_san_id', true), '')::int));
 
CREATE POLICY dat_phong_theo_khach_san ON dat_phong
  FOR ALL
  USING (EXISTS (SELECT 1 FROM phong p
    JOIN loai_phong l ON l.loai_phong_id = p.loai_phong_id
    WHERE p.phong_id = dat_phong.phong_id
      AND l.khach_san_id = NULLIF(current_setting('app.khach_san_id', true), '')::int))
  WITH CHECK (EXISTS (SELECT 1 FROM phong p
    JOIN loai_phong l ON l.loai_phong_id = p.loai_phong_id
    WHERE p.phong_id = dat_phong.phong_id
      AND l.khach_san_id = NULLIF(current_setting('app.khach_san_id', true), '')::int));
