-- kategória before insert
CREATE OR REPLACE TRIGGER trg_kategoria_bi
  BEFORE INSERT ON kategoria
  FOR EACH ROW
BEGIN
  IF :new.kategoria_id IS NULL
  THEN
    :new.kategoria_id := kategoria_seq.nextval;
  END IF;
END trg_kategoria_bi;
/

-- rendelés before insert
CREATE OR REPLACE TRIGGER trg_rendeles_bi
  BEFORE INSERT ON rendeles
  FOR EACH ROW
BEGIN
  IF :new.rendeles_id IS NULL
  THEN
    :new.rendeles_id := rendeles_seq.nextval;
  END IF;
END trg_rendeles_bi;
/

-- rendelés-tétel before insert
CREATE OR REPLACE TRIGGER trg_rendeles_tetel_bi
  BEFORE INSERT ON rendeles_tetel
  FOR EACH ROW
BEGIN
  IF :new.tetel_id IS NULL
  THEN
    :new.tetel_id := rendeles_tetel_seq.nextval;
  END IF;
END trg_rendeles_tetel_bi;
/

-- termék before insert
CREATE OR REPLACE TRIGGER trg_termek_bi
  BEFORE INSERT ON termek
  FOR EACH ROW
BEGIN
  IF :new.termek_id IS NULL
  THEN
    :new.termek_id := termek_seq.nextval;
  END IF;
END trg_termek_bi;
/

-- vásárló before insert
CREATE OR REPLACE TRIGGER trg_vasarlo_bi
  BEFORE INSERT ON vasarlo
  FOR EACH ROW
BEGIN
  IF :new.vasarlo_id IS NULL
  THEN
    :new.vasarlo_id := vasarlo_seq.nextval;
  END IF;
END trg_vasarlo_bi;
/

-- termék készlet after insert
CREATE OR REPLACE TRIGGER trg_termek_keszlet_ai
AFTER INSERT ON termek
FOR EACH ROW
BEGIN
    INSERT INTO keszlet (
        termek_id,
        mennyiseg
    )
    VALUES (
        :NEW.termek_id,
        0
    );
END trg_termek_keszlet_ai;
/

-- termék ár történet after update
CREATE OR REPLACE TRIGGER trg_termek_ar_tortenet_au
  AFTER UPDATE OF ar ON termek
  FOR EACH ROW
BEGIN
  IF :old.ar <> :new.ar
  THEN
    INSERT INTO termek_ar_tortenet
      (tortenet_id
      ,termek_id
      ,regi_ar
      ,uj_ar
      ,modositas_datum)
    VALUES
      (termek_ar_tortenet_seq.nextval
      ,:new.termek_id
      ,:old.ar
      ,:new.ar
      ,SYSDATE);
  END IF;
END trg_termek_ar_tortenet_au;
/
