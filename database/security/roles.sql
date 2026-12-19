
-- MỤC 4.7: VAI TRÒ VÀ QUYỀN TỐI THIỂU


-- ---------- 1. Tạo vai trò (chạy lại an toàn) ----------
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'ung_dung') THEN
    CREATE ROLE ung_dung LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'le_tan') THEN
    CREATE ROLE le_tan NOLOGIN NOSUPERUSER NOBYPASSRLS;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'quan_ly') THEN
    CREATE ROLE quan_ly NOLOGIN NOSUPERUSER NOBYPASSRLS;
  END IF;
  -- Chủ sở hữu view của lễ tân: không phải superuser, không bỏ qua RLS
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'chu_view') THEN
    CREATE ROLE chu_view NOLOGIN NOSUPERUSER NOBYPASSRLS;
  END IF;
END $$;

-- ---------- 2. Thu hồi quyền mặc định của PUBLIC ----------
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM PUBLIC;
REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA public FROM PUBLIC;
REVOKE EXECUTE ON ALL PROCEDURES IN SCHEMA public FROM PUBLIC;

GRANT USAGE ON SCHEMA public TO ung_dung, le_tan, quan_ly, chu_view;

-- ---------- 3. Ứng dụng (ung_dung) ----------
-- Đọc/ghi các bảng giao dịch; thủ tục chạy với quyền người gọi nên cần đủ quyền.
GRANT SELECT, INSERT, UPDATE ON dat_phong, luu_tru, hoa_don, thanh_toan TO ung_dung;
GRANT SELECT, UPDATE ON khuyen_mai TO ung_dung;
GRANT SELECT ON phong, loai_phong, bang_gia_mua, khach_san TO ung_dung;
-- Trigger BR12 ghi nhật ký với quyền của người thao tác
GRANT INSERT ON nhat_ky_audit TO ung_dung;
-- Cần để INSERT vào cột SERIAL và để trigger ghi nhật ký
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO ung_dung;

-- Hàm và thủ tục (chữ ký phải khớp đúng)
GRANT EXECUTE ON FUNCTION fn_tinh_gia(int, date) TO ung_dung;
GRANT EXECUTE ON FUNCTION fn_phi_huy(int, timestamptz) TO ung_dung;
GRANT EXECUTE ON PROCEDURE sp_dat_phong(int, int, date, date, int, int) TO ung_dung;
GRANT EXECUTE ON PROCEDURE sp_check_in(int, int) TO ung_dung;
GRANT EXECUTE ON PROCEDURE sp_gia_han(int, date) TO ung_dung;

-- ---------- 4. Lễ tân (le_tan): chỉ đọc qua view phân quyền ----------
-- v_dat_phong_le_tan không có gia_chot và doanh thu.
-- View này chạy với quyền của chu_view (không phải của lễ tân),
-- nên lễ tân không cần và không được có quyền trên bảng gốc.
ALTER VIEW v_dat_phong_le_tan SET (security_invoker = false);
ALTER VIEW v_dat_phong_le_tan OWNER TO chu_view;
GRANT SELECT ON v_dat_phong_le_tan TO le_tan;

-- chu_view chỉ cần đọc các bảng mà view dùng; RLS vẫn áp dụng vì chu_view không sở hữu bảng
GRANT SELECT ON dat_phong, luu_tru, phong, loai_phong TO chu_view;
-- ---------- 5. Quản lý (quan_ly): đọc báo cáo ----------
-- Hai view báo cáo dùng security_invoker nên quan_ly cần quyền trên bảng gốc
GRANT SELECT ON dat_phong, luu_tru, hoa_don, thanh_toan, dich_vu_su_dung,
               dich_vu, khuyen_mai, phong, loai_phong, khach_san TO quan_ly;
GRANT SELECT ON v_hoa_don_tong, v_thong_ke_luot_phong TO quan_ly;