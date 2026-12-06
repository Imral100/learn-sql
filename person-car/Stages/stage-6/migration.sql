-- =====================================================================
-- Aşama 6: tarih sütunları ve iki sütunlu CHECK'ler
--
-- Başlangıç: stage-5 sonrası (50 kişi + 50 araba, 32 sahipli araba)
-- 3 adım: A) ekle  B) doldur  C) kısıtla
-- =====================================================================

begin;

-- ---------------------------------------------------------------------
-- A) Sütunlar (kısıtlamasız)
-- ---------------------------------------------------------------------
-- registered_at: DEFAULT now() olan bir sütun dolu tabloya eklenince, mevcut
-- bütün satırlar AYNI değeri alır (now() bir transaction boyunca sabittir).
alter table person
    add column date_of_birth date,
    add column registered_at timestamp default now();

alter table car
    add column production_year int,
    add column purchased_at date;

-- ---------------------------------------------------------------------
-- B) Doldurma
-- ---------------------------------------------------------------------
-- id BIGINT olduğu için ::int gerekli: DATE + BIGINT operatörü yok, sadece DATE + INT.
update person
set date_of_birth = date '1960-01-01' + (id * 397 % 16000)::int,
    registered_at = timestamp '2024-01-01 08:00'
                    + (id * 13 % 700) * interval '1 day'
                    + (id * 37 % 600) * interval '1 minute';

update car set production_year = 1995 + (id * 7 % 30);

-- Sadece sahipli arabalar; sahipsizlerde purchased_at NULL kalır.
update car
set purchased_at = make_date(production_year, 1, 1) + (id * 53 % 900)::int
where owner_id is not null;

-- ---------------------------------------------------------------------
-- C) Constraint'ler
-- ---------------------------------------------------------------------
alter table person
    alter column date_of_birth set not null,
    alter column registered_at set not null,
    -- Alt sınır SABİT, üst sınır current_date: zamanla sadece "daha doğru" olur.
    add constraint person_date_of_birth_check check (date_of_birth >= '1940-01-01' and date_of_birth <= current_date);

alter table car
    alter column production_year set not null,
    -- +1: üreticiler gelecek yılın modelini bu yıldan satar.
    add constraint car_production_year_check check (production_year >= 1886 and production_year <= extract (year from current_date) + 1),

    -- Sahibi olan arabanın satın alma tarihi olmalı, sahipsiz arabanın olmamalı.
    add constraint car_owner_purchase_check check (
        (owner_id is null and purchased_at is null)
        or
        (owner_id is not null and purchased_at is not null)
    ),

    -- Tarih varsa: bugünden sonra olamaz, üretim yılından önce olamaz.
    -- purchased_at NULL ise ifade NULL olur ve CHECK geçer.
    add constraint car_purchased_at_check check (
        (purchased_at <= current_date) and (extract (year from purchased_at) >= production_year)
    );

commit;
