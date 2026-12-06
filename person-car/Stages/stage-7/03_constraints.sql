-- =====================================================================
-- Aşama 7 / adım 3: yeni sütunların constraint'leri
-- 02_load.sql sonrası bütün satırlar dolu olduğu için NOT NULL eklenebilir.
-- =====================================================================

alter table person
    alter column gender set not null,
    alter column country_of_birth set not null,
    add constraint person_gender_check check (gender in ('Male', 'Female', 'Agender', 'Polygender', 'Bigender', 'Genderfluid', 'Non-binary', 'Genderqueer'));
