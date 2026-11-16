-- termék adatainak tárolása
CREATE OR REPLACE TYPE ty_termek_adat AS OBJECT
(
  termek_id         NUMBER,
  termek_nev        VARCHAR2(120),
  kategoria_nev     VARCHAR2(80),
  ar                NUMBER(12, 2),
  keszlet_mennyiseg NUMBER
)
;
/

-- termékek listája
CREATE OR REPLACE TYPE ty_termek_adat_tab AS TABLE OF ty_termek_adat;
/

-- rendelés adatainak tárolása
CREATE OR REPLACE TYPE ty_rendeles_adat AS OBJECT(rendeles_id NUMBER, vasarlo_nev VARCHAR2(80), datum DATE, statusz VARCHAR2(20), vegosszeg NUMBER(12, 2));
/

-- rendelések listája
CREATE OR REPLACE TYPE ty_rendeles_adat_tab AS TABLE OF ty_rendeles_adat;
/
