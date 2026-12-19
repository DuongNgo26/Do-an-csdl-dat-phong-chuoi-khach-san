
CREATE OR REPLACE FUNCTION trg_fn_phong_suc_chua()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    sc int;
BEGIN
    SELECT l.suc_chua
    INTO sc
    FROM phong p
    JOIN loai_phong l
        ON l.loai_phong_id = p.loai_phong_id
    WHERE p.phong_id = NEW.phong_id;

    IF NEW.so_khach > sc THEN
        RAISE EXCEPTION
        'So khach (%) vuot suc chua (%) cua loai phong',
        NEW.so_khach, sc
        USING ERRCODE = 'check_violation';
    END IF;

    RETURN NEW;
END;
$$;


CREATE TRIGGER trg_phong_suc_chua
BEFORE INSERT OR UPDATE OF so_khach, phong_id
ON dat_phong
FOR EACH ROW
EXECUTE FUNCTION trg_fn_phong_suc_chua();
