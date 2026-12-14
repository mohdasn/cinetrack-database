-- CS 340 Course Project | Phase 6 - extra work
-- Script : 04_password_security.sql (trigger SR1 only)
-- SR1: member.password_hash must be a PBKDF2 hash made by the website's
-- PasswordHasher.java (pbkdf2_sha256$<rounds>$<salt>$<hash>), never a plain password.
-- Note: the sample data in 02 uses dummy hashes; the full script 04 also replaced
-- them with real PBKDF2 hashes before this trigger was added.

CREATE OR REPLACE FUNCTION fn_member_password_format() RETURNS trigger
LANGUAGE plpgsql SET search_path = public AS $$
BEGIN
     IF NEW.password_hash !~
        '^pbkdf2_sha256\$[0-9]{5,8}\$[A-Za-z0-9+/]{22}==\$[A-Za-z0-9+/]{43}=$'
THEN
         RAISE EXCEPTION 'SR1: password_hash must be a PBKDF2 hash made by PasswordHasher.java, not a plain-text password'
             USING ERRCODE = 'check_violation';
     END IF;
     IF split_part(NEW.password_hash, '$', 2)::INTEGER < 100000 THEN
         RAISE EXCEPTION 'SR1: password_hash uses too few PBKDF2 rounds (minimum 100000)'
             USING ERRCODE = 'check_violation';
     END IF;
     RETURN NEW;
END $$;

CREATE TRIGGER trg_member_password_format
    BEFORE INSERT OR UPDATE OF password_hash ON member
    FOR EACH ROW EXECUTE FUNCTION fn_member_password_format();
