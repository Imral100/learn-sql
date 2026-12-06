-- =====================================================================
-- Aşama 6: görevler
--
-- Konular: DATE ve TIMESTAMP, tarih aritmetiği, AGE, EXTRACT, date_trunc,
--          BETWEEN tuzağı, yarı açık aralıklar, iki sütunlu CHECK,
--          ON DELETE SET NULL ile CHECK'in çakışması
--
-- Başlangıç: stage-6/migration.sql sonrası
-- ❌ ile işaretli komutların hata vermesi BEKLENİYOR.
-- Tarihe bağlı kontrol değerleri 18 Kasım 2026'ya göre.
-- =====================================================================


-- =====================================================================
-- CHECK hakkında
-- =====================================================================
-- CHECK, bir satırın kaydedilmeden önce (INSERT, UPDATE, ADD CONSTRAINT) bir koşulu
-- sağlayıp sağlamadığını kontrol eder. UPDATE'te kontrol edilen satırın YENİ halidir.
--
--   Koşulun sonucu    Satır
--   TRUE              ✅ kaydedilir
--   NULL              ✅ kaydedilir      ← WHERE'in tersi
--   FALSE             ❌ reddedilir
--
--   IS NULL / IS NOT NULL / IS DISTINCT FROM  → asla NULL, hep TRUE ya da FALSE
--   =, <, >, <=, >=, IN, LIKE, ~               → NULL bir değerle NULL → CHECK'ten geçer
--
-- CHECK aynı satırın bir ya da birden çok sütununa bakabilir.
-- Başka satırlara (UNIQUE'in işi), başka tablolara (FK / backend / trigger)
-- ve alt sorgulara bakamaz.
--
-- SQL'de IF yok. "A ise B" → NOT A OR B
--   "sahibi varsa tarihi olmalı" → owner_id is null or purchased_at is not null
-- car_owner_purchase_check bundan güçlü: İKİ yönlü ("ya ikisi de dolu, ya ikisi de boş").
-- Kısa yazımı: (owner_id is null) = (purchased_at is null)


-- =====================================================================
-- 6.1 Sahipli bir arabanın owner_id'sini NULL yapmak
-- =====================================================================
begin;
-- ❌ violates check constraint "car_owner_purchase_check"
update car c set owner_id = null where c.id = 1;
rollback;

-- Yeni satır: owner_id = NULL, purchased_at = dolu
--   (TRUE AND FALSE) OR (FALSE AND TRUE) → FALSE
-- Doğrusu: iki sütunu birlikte değiştirmek
begin;
update car c set owner_id = null, purchased_at = null where c.id = 1;   -- ✅
rollback;

-- ⚠️ İlk denemem: update car c set c.owner_id = null …
--   → column "c" of relation "car" does not exist
--   SET kısmında sütun adı alias ile yazılmaz; WHERE'de alias kullanılabilir.


-- =====================================================================
-- 6.2 Sahipsiz bir arabaya purchased_at vermek
-- =====================================================================
begin;
-- ❌ violates check constraint "car_owner_purchase_check"
update car set purchased_at = date '2000-01-19' where id = 3;
rollback;

-- Bu satır CHECK 2'yi de bozuyor (üretim yılı 2016, satın alma 2000), ama hata
-- mesajında sadece car_owner_purchase_check görünüyor: PostgreSQL CHECK'leri
-- İSİMLERİNİN ALFABETİK sırasıyla kontrol eder ve ilk ihlalde durur.
-- Hata mesajı sadece İLK ihlali gösterir.


-- =====================================================================
-- 6.3 Satın alma tarihini üretim yılından önceye almak
-- =====================================================================
begin;
-- ❌ violates check constraint "car_purchased_at_check"
-- (sahipli bir araba seçildi, böylece CHECK 1 sorun çıkarmaz)
update car set purchased_at = make_date(production_year - 1, 6, 1)
where id = (select min(c.id) from car c where c.owner_id is not null);
rollback;


-- =====================================================================
-- 6.4 Bir araba sahibini silmek
-- =====================================================================
begin;
-- ❌ new row for relation "car" violates check constraint "car_owner_purchase_check"
--    CONTEXT: SQL statement "UPDATE ONLY "public"."car" SET "owner_id" = NULL WHERE …"
delete from person where id = 1;
rollback;

-- Ne oldu?
--   1. DELETE FROM person çalışır.
--   2. ON DELETE SET NULL arka planda UPDATE car SET owner_id = NULL çalıştırır.
--   3. Bu bir UPDATE → car'daki CHECK'ler çalışır.
--   4. owner_id NULL ama purchased_at hâlâ dolu → CHECK 1 FALSE.
--   5. UPDATE reddedilir → DELETE de geri alınır.
-- "DELETE için CHECK çalışmaz" kuralı SİLİNEN tablo için doğru; ama ON DELETE SET NULL
-- BAŞKA bir tabloda UPDATE başlatıyor.
--
-- ⚠️ İlk denememde 1 numaralı ARABAYI sildim: hiçbir şey olmadı (child silmek parent'ı
-- etkilemez, silinen tablo için CHECK çalışmaz). Görev KİŞİYİ silmekti.
--
-- Aşama 3'teki kararım (ON DELETE SET NULL) ile aşama 6'daki kural (CHECK 1) çakışıyor.
-- Çözüm seçenekleri ve değerlendirmem:
--   A) ON DELETE CASCADE → kişi silinince arabaları da SİLİNİR. Tercih etmem:
--      araba, sahibinden bağımsız bir varlık.
--   B) ON DELETE RESTRICT + uygulamada iki adım (tek transaction):
--      önce update car set owner_id = null, purchased_at = null, sonra kişiyi sil.
--      Açık ve tahmin edilebilir. ← şimdilik seçimim
--   C) CHECK'i tek yönlü yapmak → sahipsiz arabada eski satın alma tarihi kalır;
--      okuyanı yanıltır, tutarsızlıktır. Bu bilgi ayrı bir tabloya aittir:
--      purchased_at arabanın değil, SAHİPLİĞİN özelliği.
--        person ──< ownership (person_id, car_id, purchased_at, sold_at) >── car
--      ← doğru uzun vadeli tasarım (aşama 8)
--   D) Trigger → işe yarar ama gizli davranış; hata ayıklamak ve bakım zor.
--
-- Bir CHECK'le zorla tutarlı tuttuğun sütun, çoğu zaman yanlış tablodadır.
-- Yeni bir kural eklerken, mevcut ON DELETE / ON UPDATE davranışlarını da kontrol et.


-- =====================================================================
-- 6.5 Her kişinin yaşı, en yaşlı en üstte
-- =====================================================================
select p.id, p.first_name, p.last_name,
       extract(year from age(p.date_of_birth))::int as age
from person p
order by p.date_of_birth;
-- Elnur Abbasov, 66

-- AGE kullan, yıl farkı değil (doğum günü henüz gelmemiş olabilir).
-- EXTRACT numeric döndürür → ::int.
-- En yaşlı için ham veriye göre sırala (date_of_birth): aynı yaştakiler arasında
-- da doğru sıra, ve index kullanılabilir.


-- =====================================================================
-- 6.6 1990'larda doğanlar
-- =====================================================================
select p.id, p.first_name, p.last_name, p.date_of_birth
from person p
where p.date_of_birth >= '1990-01-01' and p.date_of_birth < '2000-01-01'
order by p.date_of_birth;
-- 9
-- DATE sütununda BETWEEN de doğru olurdu; yarı açık aralık her yerde doğru.


-- =====================================================================
-- 6.7 Mart 2025'te kayıt olanlar: BETWEEN tuzağı
-- =====================================================================
select count(*) from person p
where p.registered_at between '2025-03-01' and '2025-03-31';                 -- 2 ❌

select count(*) from person p
where p.registered_at >= '2025-03-01' and p.registered_at < '2025-04-01';    -- 3 ✅

-- Cevap: registered_at bir TIMESTAMP. '2025-03-31' → '2025-03-31 00:00:00' (gece yarısı).
-- BETWEEN = >= AND <=, yani 31 Mart'ın sadece ilk anı dahil.
-- Kaçan kayıt: 2025-03-31 09:35.
-- ⚠️ İlk denemem: between('2025-03-01' and '2025-03-31') → syntax error.
--   BETWEEN bir operatör, fonksiyon değil; parantez almaz.


-- =====================================================================
-- 6.8 Aylara göre kayıt sayısı
-- =====================================================================
select date_trunc('month', p.registered_at)::date as registered_month,
       count(*) as registration_count
from person p
group by registered_month
order by registration_count desc, registered_month;
-- 22 farklı ay, en çok 3
-- Fonksiyon adlarını (count) sütun adı olarak kullanma.


-- =====================================================================
-- 6.9 Hafta sonu kayıt olanlar
-- =====================================================================
select p.*
from person p
where extract(isodow from p.registered_at) in (6, 7);
-- 15
-- ISODOW: Pazartesi 1 … Pazar 7.   DOW: Pazar 0 … Cumartesi 6.


-- =====================================================================
-- 6.10 Bu ay doğum günü olanlar
-- =====================================================================
select p.*
from person p
where extract(month from p.date_of_birth) = extract(month from current_date)
order by p.id;
-- Kasım'da 4

-- ⚠️ İlk denemem: … extract(month from current_date) = 11 and …
--   Bu koşul kişiyle değil BUGÜNLE ilgili; Aralık'ta her satırda FALSE olur ve sorgu 0 döner.
--   "Bu ay", "bugün", "toplam" gibi değerleri asla sabit sayıyla yazma.


-- =====================================================================
-- 6.11 20 yaşından büyük arabalar
-- =====================================================================
select c.*
from car c
where c.production_year < extract(year from current_date) - 20
order by c.id;
-- 18

-- Arabalar için yıl farkı doğru: sadece üretim yılını biliyoruz.
-- Sütunu yalnız bırak (sütun < hesaplanmış_değer): sütun bir işlemin içindeyse
-- normal bir index kullanılamaz. İlk yazımım:
--   where (extract(year from current_date) - c.production_year) > 20


-- =====================================================================
-- 6.12 Arabayı en genç yaşta satın alan(lar)
-- =====================================================================
select p.first_name, p.last_name, c.make,
       extract(year from age(c.purchased_at, p.date_of_birth))::int as age_of_owner
from person p
join car c on c.owner_id = p.id
where extract(year from age(c.purchased_at, p.date_of_birth))
    = (select min(extract(year from age(c2.purchased_at, p2.date_of_birth)))
       from person p2 join car c2 on c2.owner_id = p2.id)
order by p.id;
-- 21 yaş: Togrul Mammadov, Gunel Mustafayeva

-- Alternatif (PostgreSQL 13+):
--   … order by age_of_owner fetch first 1 rows with ties;
-- LIMIT 1 eşitlikleri KAÇIRIR. "En yüksek / en düşük olan(lar)" → WITH TIES ya da = (select max/min …).
-- Aynı uzun ifade 3 kez geçiyor → CTE (WITH) ile tek yerde hesaplanabilir (ileride).


-- =====================================================================
-- 6.13 En uzun süredir sahip olunan araba
-- =====================================================================
-- Algoritma: 1) JOIN  2) her araba için current_date - purchased_at  3) en büyüğü
select p.first_name, p.last_name, c.make,
       (current_date - c.purchased_at) as owned_period
from person p
join car c on c.owner_id = p.id
where (current_date - c.purchased_at) =
      (select max(current_date - c2.purchased_at) from car c2);
-- Nargiz Mustafayeva, Lada, ~10435 gün (sunucunun "bugün"üne bağlı)

-- ⚠️ İlk denemem: p.registered_at::date - c.purchased_at
--   Algoritmada doğru formülü yazıp sorguda başka bir formül kullanmışım:
--   "satın almadan KAYDA kadar" geçen süre (9487) ≠ "satın almadan BUGÜNE kadar" (10435).
--   Sorguyu yazdıktan sonra formülü algoritmayla karşılaştır.
--
-- DATE - DATE → INT (gün). Alt sorguda JOIN gereksiz: max, sahipsizlerin NULL'larını yok sayar.
-- current_date sunucunun saat dilimine göre "bugün"dür.
