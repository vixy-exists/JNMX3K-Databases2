----------------------------------------
-- Adatbázisok 2 - JNMX3K - webáruház --
----------------------------------------


--------------------------
-- Create user + grants --
--------------------------

DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*)
    INTO v_count
    FROM dba_users t
   WHERE t.username = 'WEB_ADMIN';
  IF v_count = 1
  THEN
    EXECUTE IMMEDIATE 'DROP USER WEB_ADMIN CASCADE';
  END IF;
END;

/


create user WEB_ADMIN identified by admin123 default tablespace users
quota unlimited on users;

grant create table to WEB_ADMIN;
grant create type to WEB_ADMIN;
grant create job to WEB_ADMIN;
grant create session to WEB_ADMIN;
grant create sequence to WEB_ADMIN;
grant create trigger to WEB_ADMIN;
grant create procedure to WEB_ADMIN;
grant create view to WEB_ADMIN;

alter session set current_schema = WEB_ADMIN;


--------------------
-- Main Sequences --
--------------------

CREATE SEQUENCE vasarlo_seq START WITH 100 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE kategoria_seq START WITH 200 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE termek_seq START WITH 300 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE rendeles_seq START WITH 400 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE rendeles_tetel_seq START WITH 500 INCREMENT BY 1 NOCACHE NOCYCLE;

CREATE SEQUENCE termek_ar_tortenet_seq START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;

------------
-- Tables --
------------

-- Vásárló
create table vasarlo(
vasarlo_id number not null primary key,
nev varchar2(80) not null,
email varchar2(100) unique not null,
telefonszam varchar2(20),
cim varchar2(100) not null,
regisztracio_datum date default sysdate not null
) tablespace users;

-- Kategória
create table kategoria(
kategoria_id number not null primary key,
nev varchar2(80) unique not null,
leiras varchar2(500),
szulo_kategoria_id number,

constraint szulo_kategoria_fk foreign key(szulo_kategoria_id) references kategoria(kategoria_id),
constraint kategoria_sajat_chk check (szulo_kategoria_id is null or szulo_kategoria_id <> kategoria_id)
) tablespace users;

-- Termék
create table termek(
termek_id number not null primary key,
kategoria_id number not null,
nev varchar2(120) not null,
leiras varchar2(1000),
ar number(12,2) not null,
aktiv char(1) default 'I' not null,
letrehozas_datum date default sysdate not null,

constraint termek_kategoria_fk foreign key(kategoria_id) references kategoria(kategoria_id),
constraint termek_ar_chk check (ar >= 0),
constraint termek_aktiv check (aktiv in ('I', 'N'))
) tablespace users;

-- Készlet
create table keszlet(
termek_id number not null primary key,
mennyiseg number default 0 not null,
minimum_keszlet number default 5 not null,
utolso_frissites date default sysdate,

constraint keszlet_termek_fk foreign key(termek_id) references termek(termek_id),
constraint chk_keszlet_mennyiseg check (mennyiseg >= 0),
constraint chk_keszlet_minimum check (minimum_keszlet >= 0)
) tablespace users;

-- Rendelés
create table rendeles(
rendeles_id number not null primary key,
vasarlo_id number not null,
datum date default sysdate not null,
statusz varchar2(20) default 'UJ' not null,
vegosszeg number(12,2) default 0 not null,

constraint rendeles_vasarlo_fk foreign key(vasarlo_id) references vasarlo(vasarlo_id),
constraint rendeles_statusz_chk check (statusz in ('UJ', 'FELDOLGOZAS', 'TELJESITVE', 'TOROLVE')),
constraint rendeles_vegosszeg_chk check (vegosszeg >= 0)
) tablespace users;

-- Rendelés tétel
create table rendeles_tetel(
tetel_id number not null primary key,
rendeles_id number not null,
termek_id number not null,
mennyiseg number not null,
egyseg_ar number(12,2) not null,

constraint tetel_rendeles_fk foreign key(rendeles_id) references rendeles(rendeles_id),
constraint tetel_termek_fk foreign key(termek_id) references termek(termek_id),
constraint tetel_mennyiseg_chk check (mennyiseg > 0),
constraint tetel_egysegar_chk check (egyseg_ar >= 0)
) tablespace users;

-- Termék ár történet
create table termek_ar_tortenet (
tortenet_id number not null primary key,
termek_id number not null,
regi_ar number(12,2) not null,
uj_ar number(12,2) not null,
modositas_datum date default sysdate not null,

constraint termek_ar_tortenet_fk foreign key (termek_id) references termek(termek_id),
constraint termek_ar_tortenet_regi_ar_chk check (regi_ar >= 0),
constraint termek_ar_tortenet_uj_ar_chk check (uj_ar >= 0)
);
