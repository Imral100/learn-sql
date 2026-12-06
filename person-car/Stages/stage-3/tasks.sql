-- =====================================================================
-- Aşama 3: görevler
--
-- Konular: FOREIGN KEY, 1:N ilişki, ON DELETE, TRUNCATE ve FK,
--          INNER JOIN, LEFT JOIN, ON ile WHERE farkı, anti-join
--
-- Başlangıç: stage-3/migration.sql + stage-3/data.sql
-- ❌ ile işaretli komutların hata vermesi BEKLENİYOR.
-- =====================================================================


-- 3.1) Var olmayan bir sahip
begin;
-- ❌ insert or update on table "car" violates foreign key constraint "car_owner_id_fk"
--    DETAIL: Key (owner_id)=(99) is not present in table "person".
update car set owner_id = 99 where id = 5;
rollback;

-- Cevap: Foreign key, sütununa yazılan NULL OLMAYAN her değerin diğer tabloda
-- bir karşılığı olmasını zorunlu kılar. id = 99 olan bir kişi yok.
-- NULL "bağlantı yok" demektir, FK onu kontrol etmez (5 numaralı araba sahipsiz).
-- FK, PK'ye ya da UNIQUE bir sütuna işaret etmek zorundadır.


-- 3.2) Ali Aliyev'in iki arabası olmasına neden izin verildi?
-- Cevap:
--   - FK car tablosunda → her araba EN FAZLA BİR kişiye işaret eder (bir hücre = bir değer).
--   - owner_id UNIQUE değil → aynı kişi id'si birden çok arabada geçebilir.
--   Sonuç: person 1 ── N car.
-- owner_id UNIQUE olsaydı ikinci araba "duplicate key" hatası verirdi ve ilişki 1:1 olurdu.
--
-- Neden FK customer/person tablosunda değil? Bir kişinin arabalarını tek bir hücreye
-- yazamazsın (kişiyi tekrar etmek, car_id_1, car_id_2… sütunları ya da '1,2,3' gibi
-- bir metin; hepsi sorunlu). Cevabı TEK değer olan taraf "many" tarafıdır:
-- "bu araba kimin?" → tek kişi. FK oraya konur.
--
-- İlişkiyi okumak için FK sütununa bak:
--   FK hangi tabloda?   → "many" tarafı
--   UNIQUE var mı?      → varsa 1:1, yoksa 1:N
--   NOT NULL var mı?    → varsa child için ilişki zorunlu, yoksa opsiyonel


-- 3.3) TRUNCATE person
begin;
-- ❌ cannot truncate a table referenced in a foreign key constraint
--    DETAIL: Table "car" references "person".
--    HINT: Truncate table "car" at the same time, or use TRUNCATE ... CASCADE.
truncate person;
rollback;

-- Cevap: car.owner_id person'a bağlı, yani person bir PARENT tablo.
-- ON DELETE SET NULL satır satır çalışan bir kuraldır ("bu kişinin arabalarını bul,
-- owner_id'yi NULL yap"). TRUNCATE satırlara tek tek bakmadığı için bu kuralı
-- uygulayamaz ve tamamen reddedilir. PostgreSQL gerçekten referans veren satır olup
-- olmadığına bakmaz; bağlı bir FK varsa reddeder.
--
--   delete from person;          ✅ ON DELETE SET NULL uygulanır, arabalar kalır
--   truncate car, person;        ✅ iki tablo birlikte boşaltılır
--   truncate person cascade;     ⚠️ car tablosunun TAMAMI da silinir (SET NULL yok sayılır)
--
-- Aşama 1 (1.10) ile bağlantısı: o zaman FK yoktu, TRUNCATE car çalışmıştı.


-- 3.4) Ali Aliyev'i silmek
begin;
delete from person where id = 1;
select c.id, c.make, c.owner_id from car c order by c.id;   -- arabalar 1 ve 2: owner_id NULL
rollback;

-- Cevap: ON DELETE SET NULL olduğu için Ali'nin arabaları silinmedi, sahipsiz kaldı.
-- Araba, kişiden bağımsız bir varlıktır.
--
--   NO ACTION (varsayılan) / RESTRICT  → silme engellenir
--   CASCADE                             → child satırlar da silinir
--   SET NULL                            → child'daki FK NULL olur
--
-- Seçim sorusu: "Parent silinince child'ın var olmaya devam etmesi anlamlı mı?"
--   sipariş → sipariş kalemleri   : CASCADE
--   kişi → araba                  : SET NULL
--   müşteri → siparişler (geçmiş) : RESTRICT
-- Not: Aşama 6'da bu seçim bir CHECK ile çakışacak (bkz. stage-6, 6.4).


-- 3.5) INNER JOIN: araba sahipleri ve arabaları
select p.first_name, p.last_name, c.make, c.model
from person p
join car c on c.owner_id = p.id;
-- 4 satır: Ali Aliyev × 2, Leyla, Ali Hasanov

-- ⚠️ ON koşulu iki tabloyu BİRBİRİNE bağlamalı. İlk denemelerimden biri:
--   ... join car c on p.car_id is distinct from null
-- Bu koşul sadece person'a bakıyor, hangi arabayla eşleşeceğini belirlemiyor:
-- arabası olan her kişi BÜTÜN arabalarla eşleşti (134 × 1000 = 134.000 satır).
-- Sonuç beklenmedik derecede büyükse ilk şüpheli ON koşulu.


-- 3.6) LEFT JOIN: bütün kişiler
select p.first_name, p.last_name, c.make, c.model
from person p
left join car c on c.owner_id = p.id;
-- 6 satır

-- Cevap: LEFT JOIN = eşleşenler + SADECE SOL tablodaki eşleşmeyenler.
--   eşleşen çiftler        4  (Ali Aliyev 2 kez: iki arabası var → satır çoğalması)
--   eşleşmeyen kişiler     2  (Kamran, Nigar; araba sütunları NULL)
--   toplam                 6
-- Sahipsiz Mercedes de eşleşmedi ama car SAĞ tabloda olduğu için sonuçta yok.


-- 3.7) LEFT JOIN: bütün arabalar
select c.make, c.model, p.first_name, p.last_name
from car c
left join person p on p.id = c.owner_id;
-- 5 satır, Mercedes'in sahip sütunları NULL

-- Korunacak tablo SOLDA olmalı. RIGHT JOIN yerine tabloların yerini değiştirmek
-- daha okunaklı.


-- 3.8) Bütün kişiler, sadece Toyota'ları göster
select p.first_name, p.last_name, c.make, c.model
from person p
left join car c on c.owner_id = p.id and c.make = 'Toyota';
-- 5 satır, 2'sinde araba var (Ali Aliyev'in Corolla'sı, Ali Hasanov'un Camry'si)

-- select * kullanma: sonuçta iki tane "id" sütunu olur, uygulamada biri diğerini ezer.


-- 3.9) Aynı filtre WHERE'de
select p.first_name, p.last_name, c.make, c.model
from person p
left join car c on c.owner_id = p.id
where c.make = 'Toyota';
-- 2 satır

-- Cevap: WHERE, JOIN'den SONRA çalışır. Toyota'sı olmayanların satırında c.make
-- NULL ya da başka bir marka; NULL = 'Toyota' → NULL → satır elenir.
-- LEFT JOIN fiilen INNER JOIN'e dönüşür.
--   ON    → "hangi satırlar EŞLEŞSİN?"  (sol tablonun tamamı korunur)
--   WHERE → "hangi satırlar KALSIN?"    (satırlar elenebilir)
-- Kural: LEFT JOIN'de SAĞ tabloya ait filtre ON içine yazılır.


-- 3.10) Anti-join: arabası olmayan kişiler
select p.*
from person p
left join car c on c.owner_id = p.id
where c.owner_id is null;
-- Kamran, Nigar

-- c.owner_id burada güvenli: eşleşen satırlarda c.owner_id = p.id olduğu için
-- asla NULL değildir. NULL görüyorsan, o satır LEFT JOIN'in eklediği satırdır.
-- Güvenli seçimler: sağ tablonun PK'si (c.id) ya da JOIN koşulundaki sütun.
-- Güvensiz: NULL olabilen başka bir sütun (örneğin c.color).
--
-- ⚠️ Anti-join koşulu ON içine yazılırsa hiçbir şey filtrelemez:
--   left join car c on c.owner_id = p.id and c.id is null   → 5 kişinin hepsi
-- Gerçek arabalarda c.id asla NULL değil, hiçbir araba eşleşmez, LEFT JOIN herkesi korur.
