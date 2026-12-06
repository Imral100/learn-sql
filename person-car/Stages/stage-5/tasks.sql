-- =====================================================================
-- Aşama 5: görevler
--
-- Konular: EXISTS / NOT EXISTS, anti-join, NOT IN tuzağı,
--          mantıksal kalıplar (en az bir / hiç / hepsi / hem-hem / sadece),
--          tablonun kendisine bağlı EXISTS, SELECT içinde EXISTS, scalar subquery
--
-- Başlangıç: stage-4 sonrası + stage-5/seed.sql
-- Kural: JOIN yok (5.13 hariç), her sütun alias'lı.
--
-- Hatırlatma:
--   EXISTS (alt sorgu) → alt sorgu en az bir satır döndürürse TRUE, yoksa FALSE.
--   Asla NULL döndürmez. SELECT listesi değerlendirilmez (SELECT 1). İlk eşleşmede durur.
--   Dış satırları çoğaltmaz.
--   Çalışma sırası: dış FROM → her dış satır için alt sorgu (kendi FROM → WHERE)
--                   → TRUE/FALSE → dış WHERE → dış SELECT
--   Fiziksel olarak PostgreSQL çoğunlukla semi join / anti join'e çevirir.
-- =====================================================================


-- 5.1) En az bir arabası olan kişiler          (kalıp: en az bir)
select p.*
from person p
where exists (select 1 from car c where c.owner_id = p.id)
order by p.id;
-- 20


-- 5.2) Hiç arabası olmayan kişiler              (kalıp: hiç)
select p.*
from person p
where not exists (select 1 from car c where c.owner_id = p.id)
order by p.id;
-- 30   (20 + 30 = 50: EXISTS ve NOT EXISTS her zaman birbirini tamamlar)


-- 5.3) NOT IN tuzağı
select p.* from person p
where p.id not in (select c.owner_id from car c);
-- 0 ❌

-- Açıklama: owner_id sütununda 18 NULL var (sahipsiz arabalar).
--   x NOT IN (1, 2, NULL)  →  x <> 1 AND x <> 2 AND x <> NULL
--   Araba sahibi (id 1)    : 1 <> 1 → FALSE var        → FALSE
--   Arabasız (id 21)       : hepsi TRUE, sonda NULL     → NULL
-- Hiç kimse TRUE değil, WHERE sadece TRUE'yu tutar → 0.

-- NOT IN'i düzeltmek (NULL'ları alt sorguda ele):
select p.* from person p
where p.id not in (select c.owner_id from car c where c.owner_id is not null)
order by p.id;
-- 30 ✅
-- İlk denemem: "where owner_id is distinct from null". Çalışır ama
-- sabit bir NULL ile karşılaştırma için IS NOT NULL yazılır.
--
-- Ders: NOT IN'i her seferinde NULL'a karşı korumak gerekiyor; unutursan sessizce 0.
-- Anti-join için her zaman NOT EXISTS.


-- 5.4) En az bir arabası 50.000'den pahalı olanlar   (kalıp: en az bir)
select p.*
from person p
where exists (select 1 from car c where c.owner_id = p.id and c.price > 50000)
order by p.id;
-- 5


-- 5.5) Araba sahipleri arasında, HİÇ 50.000'den pahalı arabası olmayanlar
select p.*
from person p
where exists     (select 1 from car c where c.owner_id = p.id)                        -- (A) araba sahibi
  and not exists (select 1 from car c where c.owner_id = p.id and c.price > 50000)    -- (B) hiç pahalı yok
order by p.id;
-- 15   ((A) olmadan 45: arabası olmayan 30 kişi de "hiç pahalı arabası yok")

-- ⚠️ İlk denemem: not exists (… and c.price <= 50000) → 4 kişi.
--   "Hiç UCUZ arabası yok" = "BÜTÜN arabaları pahalı". Yani 5.5'i değil,
--   "hepsi pahalı" sorusunu yazmışım.
--     "Hiç X yok"  → NOT EXISTS (X)
--     "Hepsi X"    → NOT EXISTS (X olmayan)
--
-- ⚠️ İkinci denemem: (B)'de c.owner_id = p.id bağlantısını unuttum → 0.
--   Bağlantısız alt sorgu tablonun TAMAMI hakkında tek bir soru sorar:
--   "Tabloda 50.000'den pahalı herhangi bir araba var mı?" → evet, her kişi için aynı.
--   Bağlantısız EXISTS: ya hepsi ya hiçbiri.
--
-- Birden çok EXISTS: her biri aynı satır hakkında BAĞIMSIZ bir evet/hayır sorusu.
-- Birbirlerinin sonucunu görmezler. Değerlendirme sırası garanti değil, sonucu da etkilemez.
--
--   Kişi     Fiyatlar                        (A)    (B) içi   NOT (B)   Sonuç
--   Tural    12.680 · 13.382 · 18.691 · 35.176  TRUE   FALSE     TRUE      ✅
--   Lamiya   30.690 · 52.745 · 56.940        TRUE   TRUE      FALSE     ❌
--   Konul    51.214 · 79.356                 TRUE   TRUE      FALSE     ❌
--   Orxan    (arabası yok)                   FALSE  FALSE     TRUE      ❌


-- 5.6) BÜTÜN arabaları 30.000'den ucuz olan araba sahipleri   (kalıp: hepsi)
select p.*
from person p
where exists     (select 1 from car c where c.owner_id = p.id)
  and not exists (select 1 from car c where c.owner_id = p.id and c.price >= 30000)
order by p.id;
-- 5   (ilk EXISTS olmadan 35)

-- "Bütün arabaları 30.000'den ucuz" = "30.000 VE ÜSTÜ hiçbir arabası yok" → >= 30000.
--
--   5.5  hiç pahalı yok   → NOT EXISTS içinde aranan özellik      (> 50000)
--   5.6  hepsi ucuz       → NOT EXISTS içinde özelliğin TERSİ     (>= 30000)


-- 5.7) HEM Ford HEM Mercedes-Benz sahibi olanlar   (kalıp: hem-hem)
select p.*
from person p
where exists (select 1 from car c where c.owner_id = p.id and c.make = 'Mercedes-Benz')
  and exists (select 1 from car c where c.owner_id = p.id and c.make = 'Ford')
order by p.id;
-- Lamiya Ibrahimova, Anar Babayev

-- İki AYRI EXISTS: Ford ve Mercedes farklı arabalar olabilir.
-- Tek EXISTS içinde "c.make = 'Ford' and c.make = 'Mercedes-Benz'" → tek bir
-- arabanın iki marka olmasını ister → her zaman 0.


-- 5.8) SADECE Volkswagen sahibi olanlar   (kalıp: sadece)
select p.*
from person p
where exists     (select 1 from car c where c.owner_id = p.id)
  and not exists (select 1 from car c where c.owner_id = p.id and c.make <> 'Volkswagen')
order by p.id;
-- 4

-- "Sadece X" = "hepsi X" + "en az bir tane var".
-- İlk EXISTS'i "herhangi bir arabası var" ya da "Volkswagen'i var" diye yazmak
-- aynı sonucu verir: arabası olan ve VW olmayan hiçbir arabası bulunmayan biri
-- zaten en az bir VW'ye sahiptir.


-- 5.9) Email'i olmayan ama en az bir arabası olan kişiler
select p.*
from person p
where p.email is null
  and exists (select 1 from car c where c.owner_id = p.id)
order by p.id;
-- 4
-- p.email IS NULL kişinin kendi sütununa bakan sıradan bir filtre;
-- EXISTS başka bir tabloya bakan bir koşul. İkisi AND ile rahatça birleşir.


-- 5.10) HİÇ 50.000'den pahalı arabası olmayan markalar   (tablonun kendisine bağlı)
select distinct c.make
from car c
where not exists (select 1 from car c2 where c2.make = c.make and c2.price > 50000)
order by c.make;
-- 6 marka: Chevrolet, Hyundai, Kia, Lada, Nissan, Volkswagen

-- ⚠️ İlk denemem: … and c.price > 50000   (c2 yerine c) → 10 marka (hepsi).
--   Alt sorgu "bu markanın arabaları arasında pahalı biri var mı?" yerine
--   "BU araba pahalı mı?" diye sordu.
--   c  = incelediğim satır, c2 = karşılaştırdığım diğer satırlar.
--   Bağlantı koşulu ikisini birleştirir (c2.make = c.make),
--   ARANAN ÖZELLİK her zaman alt sorgunun tablosuna aittir (c2.price).
--
-- DISTINCT(c.make) değil, DISTINCT c.make: DISTINCT fonksiyon değil, bütün satıra
-- uygulanır. DISTINCT(c.make), c.model → yine (make, model) çiftleri.
-- Sadece make'e göre tekrar silmek: DISTINCT ON (c.make).


-- 5.11) BÜTÜN arabaları sahipli olan markalar   (kalıp: hepsi)
select distinct c.make
from car c
where not exists (select 1 from car c2 where c2.make = c.make and c2.owner_id is null)
order by c.make;
-- BMW

-- Boş küme tuzağı burada yok: dış sorgu car'dan geldiği için her markanın
-- en az bir arabası olması garanti. Tuzak, dış satırların HİÇ eşi olmayabildiği
-- durumlarda (person → car) ortaya çıkar.
-- İlk denemem DISTINCT ON (c.make) c.make idi: sadece make seçerken DISTINCT yeterli.


-- 5.12) Sahibinin aynı markadan BAŞKA bir arabası da olan arabalar
select c.id, c.make, c.model, c.owner_id
from car c
where exists (
    select 1 from car c2
    where c2.owner_id = c.owner_id     -- aynı sahip
      and c2.make     = c.make         -- aynı marka
      and c2.id      <> c.id           -- ama başka bir araba
)
order by c.id;
-- 2 araba: 5 ve 33 (ikisi de Lada, sahibi 1 numaralı kişi)

-- ⚠️ İlk denemem: c.model <> c2.model → şans eseri doğru. İki araba da aynı model
-- olsaydı (iki Lada Niva) 0 dönerdi. "Bu satır şu satır değil" demek için PK kullanılır.
--
-- Sahiplik kontrolü için person tablosuna gerek yok: sahipsiz arabada
-- NULL = c2.owner_id asla TRUE olmaz, eşitlik NULL'ları kendiliğinden eler.


-- 5.13) Her kişi için has_car ve car_count
-- JOIN ile:
select p.id, p.first_name, p.last_name,
       count(c.id) > 0 as has_car,
       count(c.id)     as car_count
from person p
left join car c on c.owner_id = p.id
group by p.id
order by car_count desc, p.id;

-- JOIN'siz (SELECT içinde EXISTS ve scalar subquery):
select p.id, p.first_name, p.last_name,
       exists (select 1 from car c where c.owner_id = p.id)  as has_car,
       (select count(*) from car c where c.owner_id = p.id)  as car_count
from person p
order by car_count desc, p.id;
-- Tural Babayev t / 4 … Orxan Jafarov f / 0   (50 satır)

-- ⚠️ İlk düşüncem EXISTS'i WHERE'e yazmaktı.
--   WHERE içinde  → satırı tutar ya da atar (Orxan sonuçtan çıkar)
--   SELECT içinde → her satır için bir DEĞER üretir (Orxan kalır, has_car = f)
--
-- Scalar subquery: bir satır, bir sütun.
--   birden çok sütun → "subquery must return only one column"
--   birden çok satır → "more than one row returned by a subquery" (aggregate ile tek değere indir)
--   hiç satır yok    → NULL
--   count(*)         → boş kümede bile 0 (her zaman bir satır döndürür)


-- 5.14) Hata ayıklama: alias'sız alt sorgu
select count(*) from person p
where exists (select 1 from car where owner_id = id);
-- 0 ❌

-- Açıklama: Alias'sız bir sütun önce alt sorgunun KENDİ tablosunda aranır.
-- id → car.id oldu; koşul car.owner_id = car.id ("kendi id'sine eşit sahibi olan araba").
-- Alt sorguda p yok → bağımsız alt sorgu → ya hepsi ya hiçbiri.
-- Böyle tek bir araba bile olsaydı sonuç 1 değil, 50 (herkes) olurdu.

-- Düzeltme:
select count(*) from person p
where exists (select 1 from car c where c.owner_id = p.id);
-- 20 ✅
-- Alt sorgularda her sütunu alias ile yaz: bu bir stil değil, doğruluk meselesi.
