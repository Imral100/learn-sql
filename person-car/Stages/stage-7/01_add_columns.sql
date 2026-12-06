-- =====================================================================
-- Aşama 7 / adım 1: Mockaroo verisindeki iki sütunu şemaya eklemek
--
-- Tabloda 50 kişi var → NOT NULL doğrudan eklenemez.
-- Sütunlar önce kısıtlamasız eklenir; 02_load.sql doldurur; 03_constraints.sql kısıtlar.
-- =====================================================================

alter table person
    add column gender varchar(20),
    add column country_of_birth varchar(50);
