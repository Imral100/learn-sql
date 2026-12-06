-- =====================================================================
-- Aşama 2: yeni sütunlar ve constraint'ler
--
-- Başlangıç: stage-1 (5 kişi + 5 araba, tablolar DOLU)
--
-- Dolu bir tabloya NOT NULL / UNIQUE sütun doğrudan eklenemez
-- (bkz. tasks.sql 2.1 ve 2.2). Bu yüzden 3 adım:
--   A) sütunları kısıtlamasız ekle
--   B) mevcut satırları GERÇEK değerlerle doldur
--   C) NOT NULL, UNIQUE ve CHECK constraint'lerini ekle
--
-- Tek transaction: bir adım hata verirse hiçbir şey uygulanmaz.
-- =====================================================================

begin;

-- ---------------------------------------------------------------------
-- A) Sütunlar (kısıtlamasız)
-- ---------------------------------------------------------------------
alter table person
    add column last_name varchar(50),
    add column email varchar(150),
    add column fin_code varchar(7);

alter table car
    add column model varchar(30),
    add column price numeric(10, 2),
    add column vin varchar(17);

-- ---------------------------------------------------------------------
-- B) Mevcut 5 kişi ve 5 arabayı doldur
-- ---------------------------------------------------------------------
update person set last_name = 'Aliyev',    email = 'ali@mail.az',   fin_code = '5AB2C3D' where id = 1;
update person set last_name = 'Huseynova', email = 'leyla@mail.az', fin_code = '7KX9M1P' where id = 2;
update person set last_name = 'Mammadov',  email = null,            fin_code = '2ZT4R8Q' where id = 3;
update person set last_name = 'Hasanov',   email = 'ali.h@mail.az', fin_code = '9LM3N7K' where id = 4;
update person set last_name = 'Guliyeva',  email = null,            fin_code = '4HJ6W2E' where id = 5;

update car set model = 'Corolla', price = 18500, vin = '1HGCM82633A004352' where id = 1;
update car set model = '320i',    price = 42000, vin = 'WBA3A5C59DF358671' where id = 2;
update car set model = 'Focus',   price = 16000, vin = '1FTFW1ET5DFA12345' where id = 3;
update car set model = 'Camry',   price = 27500, vin = 'JTDKB20U793456789' where id = 4;
update car set model = 'C200',    price = 45000, vin = 'WDD2050041R123456' where id = 5;

-- ---------------------------------------------------------------------
-- C) Constraint'ler
-- ---------------------------------------------------------------------
alter table person
    alter column last_name set not null,
    alter column fin_code set not null,
    add constraint person_first_name_check check (trim(first_name) <> ''),
    add constraint person_last_name_check check (trim(last_name) <> ''),
    add constraint person_email_unique unique (email),
    add constraint person_fin_code_unique unique (fin_code),
    add constraint person_fin_code_check check (fin_code ~ '^[A-Z0-9]{7}$');

alter table car
    alter column model set not null,
    alter column price set not null,
    alter column vin set not null,
    add constraint car_price_check check (price > 0),
    add constraint car_vin_unique unique (vin),
    add constraint car_vin_check check (vin ~ '^[A-HJ-NPR-Z0-9]{17}$');

commit;
