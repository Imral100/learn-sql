-- =====================================================================
-- Aşama 7: görevler (1000 kişi + 1000 araba)
--
-- Bütün aşamaların karışımı. Hangi kalıbı kullanacağını görev söylemiyor.
-- Başlangıç: 01_add_columns.sql → 02_load.sql → 03_constraints.sql
-- Veri: 1000 kişi, 1000 araba, 700 sahipli araba, 401 araba sahibi
-- =====================================================================


-- =====================================================================
-- 7.1 Araba sahipleri, arabasızlar ve NOT IN
-- =====================================================================
select count(p.id) from person p join car c on c.owner_id = p.id;             -- 700 ❌ satır çoğalması
select count(distinct p.id) from person p join car c on c.owner_id = p.id;    -- 401 ✅

select count(p.id) from person p
where exists (select 1 from car c where c.owner_id = p.id);                    -- 401

select count(p.id) from person p
where not exists (select 1 from car c where c.owner_id = p.id);                -- 599

select count(p.id) from person p
where p.id not in (select c.owner_id from car c);                              -- 0 ❌

-- NOT IN: owner_id'de 300 NULL (sahipsiz araba).
--   araba sahibi : zincirde p.id <> p.id → FALSE
--   arabasız     : hepsi TRUE, sonda <> NULL → NULL
-- Hiç kimse TRUE değil → 0.


-- =====================================================================
-- 7.2 Ülkeye göre kişi, araba sahibi ve araba sayısı
-- =====================================================================
-- car tablosu tek başına ülkeyi bilemez; owner_id üzerinden person'a gidilmeli.
select p.country_of_birth,
       count(distinct p.id)       as people,
       count(distinct c.owner_id) as owners,
       count(c.id)                as cars
from person p
left join car c on c.owner_id = p.id
group by p.country_of_birth
order by people desc, p.country_of_birth;
-- China 185 / 79 / 134   (125 ülke)

-- ⚠️ İlk denemem: INNER JOIN + count(p.id) as people → China 134 / 79 / 134.
--   1) count(p.id) JOIN sonrası satırları (arabaları) saydı → people = cars
--   2) INNER JOIN arabasız kişileri ve hiç sahibi olmayan 47 ülkeyi attı
-- "Kişi sayısı" bütün kişileri istiyor → LEFT JOIN bir tercih değil, zorunluluk.
-- Her sütun için sor: one tarafında mı (DISTINCT), many tarafında mı?


-- =====================================================================
-- 7.3 En az 20 arabası olan markalar ve ortalama fiyatları
-- =====================================================================
select c.make,
       count(*)               as car_count,
       round(avg(c.price), 2) as average_price
from car c
group by c.make
having count(*) >= 20
order by average_price desc;
-- 20 marka, ilk sıra Audi 64655.40
-- İlk denemem count(c.make) idi: make NOT NULL olduğu için aynı sonuç, ama
-- "kaç satır?" sorusunun doğal karşılığı count(*).


-- =====================================================================
-- 7.4 Cinsiyet dağılımı (yüzde)
-- =====================================================================
select p.gender,
       count(*) as gender_count,
       round(100.0 * count(*) / (select count(*) from person), 1) as gender_distribution
from person p
group by p.gender
order by gender_count desc;
-- Female 45.9, Male 44.5

-- ⚠️ Denemelerim:
--   count(*) * 0.1           → bugün doğru, çünkü toplam tam 1000. Toplam değişirse ya da
--                              WHERE eklenirse sessizce yanlış. Sabit değer yazma.
--   count(*) / 1000 * 100    → hepsi 0: tam sayı / tam sayı ondalığı atar (459/1000 = 0).
-- Kurallar: 100.0 ile başla (işlem numeric olsun), toplamı sorgu hesaplasın.


-- =====================================================================
-- 7.5 Kişi başına araba sayısı ve toplam değer (arabasızlar 0)
-- =====================================================================
select p.id, p.first_name, p.last_name,
       count(c.id)               as cars,
       coalesce(sum(c.price), 0) as total
from person p
left join car c on c.owner_id = p.id
group by p.id
order by total desc, p.id;
-- Delphine Maskew, 5 araba, 368699.90
-- count(c.owner_id) da doğru sonuç verir (JOIN koşulundaki sütun eşleşen satırlarda
-- NULL olamaz), ama count(c.id) niyeti daha net gösterir.


-- =====================================================================
-- 7.6 BÜTÜN arabaları 50.000 veya daha pahalı olan araba sahipleri
-- =====================================================================
select count(*)
from person p
where exists     (select 1 from car c where c.owner_id = p.id)
  and not exists (select 1 from car c where c.owner_id = p.id and c.price < 50000);
-- 162   (ilk EXISTS olmadan 761: arabasız 599 kişi de "ucuz arabası yok")


-- =====================================================================
-- 7.7 HEM Ford HEM Chevrolet sahibi olanlar
-- =====================================================================
select count(*)
from person p
where exists (select 1 from car c where c.owner_id = p.id and c.make = 'Ford')
  and exists (select 1 from car c where c.owner_id = p.id and c.make = 'Chevrolet');
-- 4


-- =====================================================================
-- 7.8 HİÇBİR vatandaşı araba sahibi olmayan ülkeler   (en çok zorlandığım görev)
-- =====================================================================
select distinct p.country_of_birth
from person p
where not exists (
    select 1
    from person p2
    join car c on c.owner_id = p2.id
    where p2.country_of_birth = p.country_of_birth
)
order by p.country_of_birth;
-- 47 ülke (toplam 125)

-- ⚠️ İlk denemem:
--   where not exists (select 1 from car c where c.owner_id = p.id)   → 107 ülke
--   Alt sorgu KİŞİYE bağlıydı: "bu kişinin arabası var mı?" → "en az bir arabasız
--   vatandaşı olan ülkeler". China (79 sahip) bu listeye girdi.
--   Görev ÜLKE hakkında: "bu ülkeden arabası olan biri var mı?" → bağlantı ülke üzerinden.
--   Ülkeden araba sahibine ulaşmak için alt sorguda person (p2) ile car JOIN edilir.
--
-- ⚠️ Mantık çevirilerim:
--   "her vatandaşı araba sahibi" / "arabasız vatandaşı olmayan" → görevin TERSİ
--   "there exists a person with no car"                         → ilk denememin mantığı
--   ✅ "there is NO person WITH a car" → NOT EXISTS (bu ülkeden arabası olan kişi)
-- Her dönüşümü örnekle test et: Albania (7 vatandaş, 0 sahip) sonuçta,
-- China (79 sahip) dışarıda olmalı.
--
-- Zor bir "hiç" sorusunda yöntem:
--   1. Önce TERSİNİ düz sorgu olarak yaz: araba sahibi olan ülkeler (78)
--        select distinct p2.country_of_birth from person p2 join car c on c.owner_id = p2.id;
--   2. Tek bir değer için çalıştır:  … where p2.country_of_birth = 'Albania'  → 0 satır
--   3. Sabit değeri dış sorguya bağla, NOT EXISTS içine koy.
--
-- DISTINCT, WHERE'den SONRA çalışır: alt sorgu mantıksal olarak 1000 kişi için çalışır,
-- sonra 125 ülkeye indirilir. Önce benzersiz ülkeleri alıp onları dolaşmak için
-- derived table (ileride):
--   from (select distinct p.country_of_birth from person p) as countries


-- =====================================================================
-- 7.9 Sahibi doğmadan önce üretilmiş arabalar
-- =====================================================================
select count(*)
from car c
where exists (
    select 1 from person p
    where p.id = c.owner_id
      and extract(year from p.date_of_birth)::int > c.production_year
);
-- 294

-- JOIN ile de aynı (ve çoğaltmaz):
select count(*)
from car c
join person p on p.id = c.owner_id
where c.production_year < extract(year from p.date_of_birth);
-- car → person: many → one. Her arabanın EN FAZLA bir sahibi var, satır çoğalmaz.
-- person → car (one → many) ise çoğaltır.


-- =====================================================================
-- 7.10 Mart 2025'te kayıt olanlar
-- =====================================================================
select count(*) from person p
where p.registered_at between '2025-03-01' and '2025-03-31';                 -- 40 ❌

select count(*) from person p
where p.registered_at >= '2025-03-01' and p.registered_at < '2025-04-01';    -- 42 ✅

-- registered_at TIMESTAMP; '2025-03-31' = 31 Mart 00:00. 31 Mart'taki kayıtlar kaçıyor.
-- Doğrulama:
select p.* from person p where p.registered_at::date = '2025-03-31';          -- 2
-- (::date kontrol için iyi; kalıcı sorgularda sütunu dönüştürmek index'i engeller.)


-- =====================================================================
-- 7.11 Email'i olmayan ama arabası olan kişiler
-- =====================================================================
select count(*)
from person p
where p.email is null
  and exists (select 1 from car c where c.owner_id = p.id);
-- 73


-- =====================================================================
-- 7.12 Şu an 18 yaşından küçük kişiler
-- =====================================================================
select count(*) from person p
where extract(year from age(p.date_of_birth))::int < 18;
-- 433 (20 Kasım 2026'ya göre; tarihe bağlı)

-- Sütunu yalnız bırakan yazım (index kullanılabilir):
select count(*) from person p
where p.date_of_birth > current_date - interval '18 years';
-- age(current_date, x) = age(x)


-- =====================================================================
-- 7.13 Sahibinin aynı markadan başka bir arabası da olan arabalar
-- =====================================================================
select c.id, c.make, c.model, c.owner_id
from car c
where exists (
    select 1 from car c2
    where c2.make     = c.make
      and c2.owner_id = c.owner_id
      and c2.id      <> c.id
)
order by c.owner_id, c.id;
-- 34

-- ⚠️ İlk denemem: c.id < c2.id → 17. Her çiftin sadece küçük id'li arabası sayıldı.
--   <>  → SATIRLARI listelerken: her satır kendisi dışında bir eş arıyor
--   <   → ÇİFTLERİ listelerken (self JOIN): her çift bir kez
-- Hangisi? Sonucun bir satırı neyi temsil ediyor: tek kayıt mı, çift mi?
-- İlk denememdeki exists (… from person p …) gereksizdi: eşitlik NULL'ları zaten eler.


-- =====================================================================
-- 7.14 Doğum on yıllarına göre kişi sayısı
-- =====================================================================
select (extract(year from p.date_of_birth)::int / 10) * 10 as birth_decade,
       count(*)                                           as person_count
from person p
group by birth_decade
order by birth_decade;
-- 1990: 297 | 2000: 303 | 2010: 264 | 2020: 136

-- ::int bölmeden ÖNCE: EXTRACT numeric döndürür, numeric bölme yuvarlamaz.
-- Alternatif: extract(year from date_trunc('decade', p.date_of_birth))::int
--
-- GROUP BY'da alias: SQL standardında yok (GROUP BY, SELECT'ten önce çalışır);
-- PostgreSQL, MySQL, SQLite izin verir; SQL Server izin vermez.
-- ⚠️ Alias bir tablo sütunuyla aynı isimdeyse GROUP BY'da SÜTUN kazanır
-- (… as gender … group by gender → person.gender'a göre gruplar). ORDER BY'da alias kazanır.


-- =====================================================================
-- 7.15 BÜTÜN arabaları sahipli olan markalar
-- =====================================================================
select distinct c.make
from car c
where not exists (select 1 from car c2 where c2.make = c.make and c2.owner_id is null)
order by c.make;
-- 6
-- Dış sorgu car'dan → her markanın en az bir arabası garanti → boş küme tuzağı yok.
