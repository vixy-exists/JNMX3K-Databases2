CREATE OR REPLACE PACKAGE pkg_webshop AS

  -- nincs elegendõ készlet
  insufficient_stock EXCEPTION;
  PRAGMA EXCEPTION_INIT(insufficient_stock, -20001);

  -- visszaadja egy termék készletének pénzbeli értékét
  FUNCTION f_termek_keszlet_erteke(p_termek_id IN NUMBER) RETURN NUMBER;

  -- növeli egy termék készletét
  PROCEDURE p_keszlet_novel(p_termek_id IN NUMBER
                           ,p_mennyiseg IN NUMBER);

  -- csökkenti egy termék készletét, ha van elegendõ mennyiség
  PROCEDURE p_keszlet_csokkent(p_termek_id IN NUMBER
                              ,p_mennyiseg IN NUMBER);

  -- újraszámolja egy rendelés végösszegét a rendelési tételekbõl
  PROCEDURE p_rendeles_vegosszeg_frissit(p_rendeles_id IN NUMBER);

  -- visszaadja egy vásárló nem törölt rendeléseinek összértékét
  FUNCTION f_vasarlo_osszes_koltes(p_vasarlo_id IN NUMBER) RETURN NUMBER;

  -- listázza az alacsony készletû aktív termékeket
  FUNCTION f_alacsony_keszlet RETURN ty_termek_adat_tab
    PIPELINED;

END pkg_webshop;
/

CREATE OR REPLACE PACKAGE BODY pkg_webshop AS

-- termék készletének pénzbeli értéke
FUNCTION f_termek_keszlet_erteke(p_termek_id IN NUMBER) RETURN NUMBER IS
v_ertek NUMBER(14, 2);
BEGIN
SELECT t.ar * nvl(k.mennyiseg, 0) INTO v_ertek FROM termek t LEFT JOIN keszlet k ON k.termek_id = t.termek_id WHERE t.termek_id = p_termek_id;

RETURN nvl(v_ertek, 0);
END f_termek_keszlet_erteke;

-- készlet növelése
PROCEDURE p_keszlet_novel(p_termek_id IN NUMBER, p_mennyiseg IN NUMBER) IS
v_termek_id NUMBER;
BEGIN
IF p_mennyiseg IS
NULL OR p_mennyiseg <= 0 THEN raise_application_error(-20002, 'A bevetelezett mennyisegnek pozitivnak kell lennie.');
END IF;

-- a termék létezik-e
SELECT termek_id INTO v_termek_id FROM termek WHERE termek_id = p_termek_id;

MERGE INTO keszlet k USING (SELECT p_termek_id AS
termek_id FROM dual) x ON (k.termek_id = x.termek_id) WHEN MATCHED THEN UPDATE SET k.mennyiseg = k.mennyiseg + p_mennyiseg, k.utolso_frissites = SYSDATE WHEN NOT MATCHED THEN INSERT(termek_id, mennyiseg, minimum_keszlet, utolso_frissites) VALUES(x.termek_id, p_mennyiseg, 0, SYSDATE);
END p_keszlet_novel;

-- készlet csökkentése
PROCEDURE p_keszlet_csokkent(p_termek_id IN NUMBER, p_mennyiseg IN NUMBER) IS
v_mennyiseg NUMBER;
BEGIN
IF p_mennyiseg IS
NULL OR p_mennyiseg <= 0 THEN raise_application_error(-20003, 'A kiadott mennyisegnek pozitivnak kell lennie.');
END IF;

-- sor zárolás megakadályozása, hogy a párhuzamos módosítás
-- ugyanazt a készletet ellenõrzés nélkül csökkentse
SELECT mennyiseg INTO v_mennyiseg FROM keszlet WHERE termek_id = p_termek_id FOR UPDATE;

IF v_mennyiseg < p_mennyiseg THEN RAISE insufficient_stock;
END IF;

UPDATE keszlet SET mennyiseg = mennyiseg - p_mennyiseg, utolso_frissites = SYSDATE WHERE termek_id = p_termek_id;
END p_keszlet_csokkent;

-- rendelés végösszegének újraszámítása
PROCEDURE p_rendeles_vegosszeg_frissit(p_rendeles_id IN NUMBER) IS
v_vegosszeg NUMBER(12, 2);
BEGIN
SELECT nvl(SUM(mennyiseg * egyseg_ar), 0) INTO v_vegosszeg FROM rendeles_tetel WHERE rendeles_id = p_rendeles_id;

UPDATE rendeles SET vegosszeg = v_vegosszeg WHERE rendeles_id = p_rendeles_id;

IF SQL%ROWCOUNT = 0 THEN raise_application_error(-20004, 'A megadott rendeles nem letezik.');
END IF;
END p_rendeles_vegosszeg_frissit;

-- vásárló összes költése (törölt rendelések nélkül)
FUNCTION f_vasarlo_osszes_koltes(p_vasarlo_id IN NUMBER) RETURN NUMBER IS
v_osszeg NUMBER(14, 2); v_vasarlo_id NUMBER;
BEGIN
SELECT vasarlo_id INTO v_vasarlo_id FROM vasarlo WHERE vasarlo_id = p_vasarlo_id;

SELECT nvl(SUM(vegosszeg), 0) INTO v_osszeg FROM rendeles WHERE vasarlo_id = p_vasarlo_id AND statusz <> 'TOROLVE';

RETURN v_osszeg;
END f_vasarlo_osszes_koltes;

-- alacsony készletû aktív termékek
FUNCTION f_alacsony_keszlet RETURN ty_termek_adat_tab PIPELINED IS
BEGIN
FOR r IN (SELECT t.termek_id, t.nev AS
termek_nev, k.nev AS
kategoria_nev, t.ar, nvl(ke.mennyiseg, 0) AS
keszlet_mennyiseg FROM termek t JOIN kategoria k ON k.kategoria_id = t.kategoria_id LEFT JOIN keszlet ke ON ke.termek_id = t.termek_id WHERE t.aktiv = 'I' AND nvl(ke.mennyiseg, 0) <= nvl(ke.minimum_keszlet, 0) ORDER BY t.nev) LOOP PIPE ROW(ty_termek_adat(r.termek_id, r.termek_nev, r.kategoria_nev, r.ar, r.keszlet_mennyiseg));
END LOOP;

RETURN;
END f_alacsony_keszlet;

END pkg_webshop;
/
