-- termék értékesítési statisztika
CREATE OR REPLACE VIEW vw_termek_ertekesites_stat AS
SELECT t.termek_id, t.nev as termek_nev, k.nev as kategoria_nev, count(distinct r.rendeles_id) as rendelesek_szama, sum(rt.mennyiseg) as eladott_mennyiseg, sum(rt.mennyiseg * rt.egyseg_ar) as ertekesitesi_ertek
FROM termek t
JOIN kategoria k on k.kategoria_id = t.kategoria_id
JOIN rendeles_tetel rt on rt.termek_id = t.termek_id
JOIN rendeles r on r.rendeles_id = rt.rendeles_id
WHERE r.statusz <> 'TOROLVE'
GROUP BY t.termek_id, t.nev, k.nev;

-- termék készlet
CREATE OR REPLACE VIEW vw_termek_keszlet AS
SELECT t.termek_id, t.nev as termek_nev, kt.nev as kategoria_nev, t.ar, t.aktiv, nvl(ksz.mennyiseg, 0) as keszlet_mennyiseg, nvl(ksz.minimum_keszlet, 0) as minimum_keszlet,
    case
        when nvl(ksz.mennyiseg, 0) <= nvl(ksz.minimum_keszlet, 0)
        then 'ALACSONY'
        else 'MEGFELELO'
    end as keszlet_allapot
FROM termek t
JOIN kategoria kt on kt.kategoria_id = t.kategoria_id
LEFT JOIN keszlet ksz on ksz.termek_id = t.termek_id;

-- vásárló rendelés összefoglaló
CREATE OR REPLACE VIEW vw_vasarlo_rendeles_ossz AS
SELECT v.vasarlo_id, v.nev as vasarlo_nev, v.email, count(r.rendeles_id) as rendelesek_szama, nvl(sum(r.vegosszeg), 0) as osszes_koltes, max(r.datum) as utolso_rendeles_datum
FROM vasarlo v
LEFT JOIN rendeles r on r.vasarlo_id = v.vasarlo_id
GROUP BY v.vasarlo_id, v.nev, v.email;
