-- =====================================================================
-- Aşama 4 verisi: gruplamanın anlamlı olması için 5 araba daha
--
-- Son durum: 10 araba
--   Ali Aliyev 3, Leyla 2, Ali Hasanov 2, Kamran 1, Nigar 0
--   Sahipsiz: Mercedes C200, Toyota Prius
-- =====================================================================

insert into car (make, model, price, vin, owner_id) values
  ('Toyota', 'RAV4',   33000, 'JTMBF4DV6A5012345', 1),
  ('BMW',    'X5',     61000, 'WBAKS4C51BC123456', 2),
  ('Ford',   'Fiesta', 14000, '3FADP4BJ5BM123456', 3),
  ('Toyota', 'Prius',  24000, 'JTDKN3DU5A0123456', null),
  ('Kia',    'Rio',    13500, 'KNADM4A39B6123456', 4);
