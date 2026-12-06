-- =====================================================================
-- Aşama 3 verisi: sahip ataması
--
--   car 1  Toyota Corolla   → 1 Ali Aliyev
--   car 2  BMW 320i         → 1 Ali Aliyev
--   car 3  Ford Focus       → 2 Leyla Huseynova
--   car 4  Toyota Camry     → 4 Ali Hasanov
--   car 5  Mercedes C200    → sahipsiz
--
-- Kamran (3) ve Nigar (5) arabasız.
-- =====================================================================

update car set owner_id = 1 where id in (1, 2);
update car set owner_id = 2 where id = 3;
update car set owner_id = 4 where id = 4;
