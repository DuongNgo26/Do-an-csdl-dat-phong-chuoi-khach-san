CREATE OR REPLACE FUNCTION trg_fn_audit()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    khoa text;
    cu jsonb;
    moi jsonb;
BEGIN
    IF TG_OP = 'DELETE' THEN
        khoa := to_jsonb(OLD) ->> TG_ARGV[0];
        cu := to_jsonb(OLD);
        moi := NULL;

    ELSIF TG_OP = 'UPDATE' THEN
        khoa := to_jsonb(NEW) ->> TG_ARGV[0];
        cu := to_jsonb(OLD);
        moi := to_jsonb(NEW);

    ELSE
        khoa := to_jsonb(NEW) ->> TG_ARGV[0];
        cu := NULL;
        moi := to_jsonb(NEW);
    END IF;

    INSERT INTO nhat_ky_audit
    (nguoi_thuc_hien, ten_bang, khoa_ban_ghi,
     hanh_dong, du_lieu_cu, du_lieu_moi)
    VALUES
    (current_user, TG_TABLE_NAME, khoa,
     TG_OP, cu, moi);

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;

    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER trg_audit_dat_phong
AFTER INSERT OR UPDATE OR DELETE ON dat_phong
FOR EACH ROW
EXECUTE FUNCTION trg_fn_audit('dat_phong_id');

CREATE OR REPLACE TRIGGER trg_audit_luu_tru
AFTER INSERT OR UPDATE OR DELETE ON luu_tru
FOR EACH ROW
EXECUTE FUNCTION trg_fn_audit('luu_tru_id');

CREATE OR REPLACE TRIGGER trg_audit_hoa_don
AFTER INSERT OR UPDATE OR DELETE ON hoa_don
FOR EACH ROW
EXECUTE FUNCTION trg_fn_audit('hoa_don_id');

CREATE OR REPLACE TRIGGER trg_audit_thanh_toan
AFTER INSERT OR UPDATE OR DELETE ON thanh_toan
FOR EACH ROW
EXECUTE FUNCTION trg_fn_audit('thanh_toan_id');