-- =====================================================================
-- Aşama 4: görevler
--
-- Konular: GROUP BY, HAVING, aggregate fonksiyonları, LEFT JOIN + sayım,
--          COALESCE, satır çoğalması, count(*) ve count(sütun)
--
-- Başlangıç: stage-3 sonrası + stage-4/data.sql
--
-- Hatırlatma:
--   Mantıksal sıra: FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT
--   GROUP BY satırları kovalara ayırır; aggregate'ler her kovada ayrı çalışır,
--   her kova TEK satıra dönüşür. SELECT'te sadece gruplanan sütun ya da aggregate olabilir
--   (PK ile gruplanırsa o tablonun diğer sütunları da serbest).
--   WHERE satırları (aggregate yok), HAVING grupları (aggregate var) filtreler.
-- =====================================================================


-- 4.1) Markaya göre araba sayısı
select c.make, count(*) as car_count
from car c
group by c.make
order by car_count desc, c.make;
-- Toyota 4, BMW 2, Ford 2, Kia 1, Mercedes-Benz 1


-- 4.2) En az 2 arabası olan markalar
select c.make, count(*) as car_count
from car c
group by c.make
having count(*) >= 2
order by c.make;
-- BMW, Ford, Toyota

-- HAVING'de SELECT alias'ı kullanılamaz (HAVING, SELECT'ten önce çalışır).


-- 4.3) Markaya göre en ucuz, en pahalı ve ortalama fiyat
select c.make,
       min(c.price)            as min_price,
       max(c.price)            as max_price,
       round(avg(c.price), 2)  as avg_price
from car c
group by c.make
order by avg_price desc;
-- İlk sıra: BMW, 51500.00

-- İlk denemem: min(price)::numeric(10, 2), avg(price)::numeric(10, 2)
--   - price zaten NUMERIC(10,2), min/max için dönüşüm gereksiz
--   - ortalama için round(…, 2) niyeti daha açık ifade eder
--   - aggregate sütunlarına alias ver (yoksa başlıkları "min", "max" olur)
--
-- Çalışma sırası:
--   1. FROM car             → 10 satır
--   2. GROUP BY make        → SATIRLAR make değerine göre kovalara ayrılır
--   3. SELECT               → her kova için make ve aggregate değerleri
--   4. ORDER BY avg_price   → SELECT'ten sonra çalıştığı için alias kullanılabilir


-- 4.4) Kişi başına araba sayısı (arabası olmayanlar 0)
select p.id, p.first_name, p.last_name,
       count(*)    as star,         -- ❌ Nigar: 1
       count(c.id) as car_count     -- ✅ Nigar: 0
from person p
left join car c on c.owner_id = p.id
group by p.id
order by car_count desc, p.id;

-- Açıklamam:
--   1. LEFT JOIN sonrası 9 satırlık bir ara tablo oluştu:
--      Ali Aliyev 3 + Leyla 2 + Ali Hasanov 2 + Kamran 1 (satır çoğalması)
--      + Nigar'ın NULL'lu satırı 1 (LEFT JOIN'in eklediği satır)
--   2. Nigar'ın satırında car'a ait sütunlar NULL.
--   3. count(*) satırları sayar → Nigar'ın satırını da sayar (1).
--      count(c.id) NULL olmayan değerleri sayar → Nigar'ın satırını saymaz (0).
--
-- İlk denemem: group by fin_code. fin_code UNIQUE + NOT NULL olsa da PK değil;
-- PostgreSQL "grupta tek değer var" kuralını sadece PK üzerinden tanır.
-- Kişi başına gruplarken PK ile grupla (group by p.id).


-- 4.5) Kişi başına toplam araba değeri (arabası olmayanlar 0)
select p.id, p.first_name, p.last_name,
       coalesce(sum(c.price), 0) as total
from person p
left join car c on c.owner_id = p.id
group by p.id
order by total desc;
-- Ali Aliyev 93500.00 … Nigar 0

-- İlk denemem: sum(c.price) + ORDER BY total DESC NULLS LAST.
-- NULLS LAST sadece SIRALAMAYI değiştirir, değeri değil; Nigar hâlâ NULL'dı.
-- count boş grupta 0 verir; SUM, AVG, MIN, MAX ise NULL → COALESCE(…, 0).


-- 4.6) En az 2 arabası olan kişiler
select p.id, p.first_name, p.last_name, count(*) as car_count
from person p
join car c on c.owner_id = p.id
group by p.id
having count(*) >= 2
order by car_count desc, p.id;
-- Ali Aliyev 3, Leyla 2, Ali Hasanov 2

-- Burada count(*) güvenli: INNER JOIN'de NULL'lu satır oluşmaz.
--   INNER JOIN → count(*) = count(c.id)
--   LEFT JOIN  → count(c.id) kullan


-- 4.7) Arabası olmayan kişiler (LEFT JOIN + HAVING)
select p.id, p.first_name, p.last_name
from person p
left join car c on c.owner_id = p.id
group by p.id
having count(c.id) = 0;
-- Nigar
-- having count(*) = 0 → hiç kimse (LEFT JOIN'de her grupta en az 1 satır olur)

-- "Hiç yok" sorusu için daha basit yollar:
--   left join … where c.id is null
--   where not exists (select 1 from car c where c.owner_id = p.id)
-- HAVING count(…) yöntemi asıl "en fazla 1", "tam 2" gibi sorularda işe yarar.


-- 4.8) Toyota sahibi kaç KİŞİ var?
select count(*)             from person p join car c on c.owner_id = p.id and c.make = 'Toyota';   -- 3 ❌
select count(distinct p.id) from person p join car c on c.owner_id = p.id and c.make = 'Toyota';   -- 2 ✅

select count(*)
from person p
where exists (select 1 from car c where c.owner_id = p.id and c.make = 'Toyota');              -- 2 ✅

-- Ali Aliyev'in iki Toyota'sı var → JOIN sonrası iki satır.
-- JOIN sonrası ONE tarafını sayıyorsan: count(DISTINCT p.id) ya da EXISTS.
-- count(DISTINCT) önce çoğaltıp sonra temizler; EXISTS hiç çoğaltmaz.


-- 4.9) a) 20.000'den pahalı araba sayısı   b) toplam değeri 50.000'i geçenler
-- a) Yorum 1: sadece böyle arabası olanlar (3 satır)
select p.id, p.first_name, p.last_name, count(*) as car_count
from person p
join car c on c.owner_id = p.id and c.price > 20000
group by p.id
order by car_count desc;

-- a) Yorum 2: herkes, olmayanlar 0 ile (5 satır)
select p.id, p.first_name, p.last_name,
       count(c.id) as car_count
from person p
left join car c on c.owner_id = p.id and c.price > 20000
group by p.id
order by car_count desc, p.id;
-- Aynısı: count(c.id) filter (where c.price > 20000) ile de yazılabilir.

-- ⚠️ İlk denemem: LEFT JOIN + WHERE c.price >= 20000 → 3 satır.
-- WHERE eşleşmeyenleri sildiği için LEFT JOIN fiilen INNER oldu. Niyet INNER ise INNER yaz.

-- b) Toplam değeri 50.000'i geçenler
select p.id, p.first_name, p.last_name, sum(c.price) as total
from person p
join car c on c.owner_id = p.id
group by p.id
having sum(c.price) > 50000
order by total desc;
-- Ali Aliyev 93500.00, Leyla 77000.00
-- Satırlara ait filtre WHERE'de, gruba (toplam) ait filtre HAVING'de.

-- Not: "pahalı / geçen / fazla" → >   ,   "en az / ve üstü" → >=
-- İlk denemelerimde >= kullanmıştım; bu veride sonuç değişmedi ama gerçek veride
-- bir satır fark edebilir. Sınır değerlerde gereksinimi kelimesi kelimesine oku.


-- 4.10) Markaya göre toplam, sahipli ve sahipsiz araba (JOIN'siz)
select c.make,
       count(*)                           as car_count,
       count(c.owner_id)                  as owned,
       count(*) - count(c.owner_id)       as unowned
from car c
group by c.make
order by car_count desc, c.make;
-- Toyota 4 / 3 / 1, Mercedes-Benz 1 / 0 / 1

-- Alternatif: count(*) filter (where c.owner_id is null) as unowned
-- count(*) ile count(sütun) farkı sadece LEFT JOIN'de değil, tek tabloda da işe yarar:
-- bir sütunun dolu ve boş değerlerini ayrı ayrı saymanın en kısa yolu.
