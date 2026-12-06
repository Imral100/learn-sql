-- =====================================================================
-- Aşama 1: görevler
--
-- Konular: PRIMARY KEY, NOT NULL, INSERT / UPDATE / DELETE,
--          sequence davranışı, count(*) ve count(DISTINCT), DELETE ve TRUNCATE
--
-- Bu dosya baştan sona çalıştırılmak için değil. Her görevi ayrı çalıştır.
-- ❌ ile işaretli komutların hata vermesi BEKLENİYOR.
-- Veriyi değiştiren denemeler BEGIN … ROLLBACK içinde.
--
-- Başlangıç: stage-1/schema.sql + stage-1/data.sql
-- =====================================================================


-- 1.1) Sıralama ve eşitlikler
select p.* from person p order by p.first_name;
select p.* from person p order by p.first_name desc;

-- Gözlem: iki "Ali" hem ASC hem DESC sıralamada id'si küçük olan önce geliyor.
-- Cevap: ORDER BY first_name, sadece first_name'e göre sıra garanti eder.
-- Aynı first_name'e sahip satırların kendi aralarındaki sırası garanti DEĞİL.
-- Şu anki sıra, satırların diskteki fiziksel sırasından geliyor.
-- Bir UPDATE (aynı değerle bile) satırı tablonun sonuna taşır ve sıra değişir.

-- Sırayı garanti etmek için sona benzersiz bir sütun ekle:
select p.* from person p order by p.first_name, p.id;


-- 1.2) Aynı adlı iki kişi
-- Cevap: Primary key first_name'de değil, id'de. PK sadece kendi sütununu
-- benzersiz yapar. İki "Ali"nin id'leri farklı (1 ve 4), bu yüzden izin verildi.
--
-- Not: PK "aynı veri iki kez eklenemez" demek değildir. PK'nin garanti ettiği şey
-- "anahtar değeri tekrar edemez"dir. Kimliği surrogate key'e (id),
-- tekrar etmeme kuralını UNIQUE bir natural key'e (FİN kodu gibi) vermek gerekir.


-- 1.3) first_name vermeden kişi eklemek
-- ❌ syntax error at or near ")"   ← boş parantez yazılamaz, komut hiç çalışmaz
-- insert into person (first_name) values ();

-- ❌ null value in column "first_name" violates not-null constraint
insert into person default values;

-- ❌ aynı hata
insert into person (first_name) values (null);

-- Not: Hataları iki türe ayır:
--   syntax error          → yazım hatası, veritabanı hiçbir şey kontrol etmedi
--   constraint violation  → komut çalıştı, bir kural satırı reddetti


-- 1.4) Boş metin ('')
begin;
insert into person (first_name) values ('');      -- ✅ kabul edildi
insert into person (first_name) values ('   ');   -- ✅ kabul edildi
rollback;

-- Cevap: NULL "değer bilinmiyor", '' ise "değer biliniyor ve boş" demek.
-- NOT NULL sadece "değer yok" durumunu engeller, '' bir değerdir.
-- Boş metni engellemek için: CHECK (trim(first_name) <> '')
--   NOT NULL        → değerin VAR olmasını sağlar
--   CHECK (trim…)   → değerin ANLAMLI olmasını sağlar


-- 1.5) id'yi elle vermek
-- ❌ cannot insert a non-DEFAULT value into column "id"
--    HINT: Use OVERRIDING SYSTEM VALUE to override.
insert into person (id, first_name) values (100, 'Elvin');

-- Zorlamak mümkün:
begin;
insert into person (id, first_name) overriding system value values (100, 'Elvin');
rollback;

-- Not: OVERRIDING SYSTEM VALUE değeri yazar ama sequence'a HABER VERMEZ.
-- Sequence ileride aynı değere ulaştığında duplicate key hatası çıkar.
-- Kullandıktan sonra sequence'ı hizala (sadece İLERİ almak için):
--   select setval(pg_get_serial_sequence('person', 'id'), (select max(id) from person));


-- 1.6) UPDATE ve WHERE
begin;
update person set first_name = 'Test';     -- UPDATE 5  ← WHERE yok: BÜTÜN satırlar
select p.* from person p;                  -- herkes "Test"
rollback;
select p.* from person p;                  -- isimler geri geldi

-- Doğrusu:
begin;
update person set first_name = 'Aysel' where id = 2;   -- UPDATE 1
rollback;

-- Alışkanlıklar:
--   1. Önce aynı WHERE ile SELECT çalıştır, sonra UPDATE yaz.
--   2. Etkilenen satır sayısına bak (UPDATE 1 mi, UPDATE 5 mi?).
--   3. Önemli verilerde BEGIN … COMMIT / ROLLBACK kullan.
-- Aynı kural DELETE için de geçerli.


-- 1.7) Silinen id yeniden kullanılır mı?
begin;
delete from person where id = (select max(id) from person);   -- Nigar (5) silindi
insert into person (first_name) values ('Beril') returning id; -- 6 (5 değil!)
rollback;
-- Not: 6, temiz bir başlangıçta (schema + data) geçerli. 1.3–1.5'i önce çalıştırdıysan
-- daha büyük bir sayı görürsün (bu dosyayı sırayla çalıştırınca 10). Sebebi 1.8'de.

-- Cevap: Sequence tablodan bağımsız bir sayaçtır ve sadece ileri gider.
-- DELETE sequence'ı etkilemez, silinen id'ler boşluk olarak kalır.
--
-- ⚠️ setval ile sequence'ı geri almak (silinen id'yi yeniden kullanmak) yanlış:
--   - silinen id loglarda, URL'lerde, başka sistemlerde yaşamaya devam edebilir
--   - FK'siz referanslar sessizce yanlış kişiyi gösterir
--   - eşzamanlı eklemelerle çakışma olur
-- ID bir etikettir, sıra numarası değil. Boşluklar normaldir.


-- 1.8) Başarısız denemeler id harcar mı?
-- Cevap: Hatanın NEREDE oluştuğuna bağlı. PostgreSQL bir INSERT'i adım adım işler:
--   1. Komutu okur          → syntax hatası burada. Sequence'a dokunulmaz.
--   2. Kuralları kontrol    → GENERATED ALWAYS hatası burada. Dokunulmaz.
--   3. Satırı oluşturur     → id için sequence'tan değer BURADA alınır.
--   4. Constraint kontrolü  → NOT NULL, CHECK, UNIQUE, FK. İhlal olursa satır
--                             reddedilir, ama id 3. adımda zaten harcanmıştı.
--
--   Syntax hatası                       → id harcamaz
--   GENERATED ALWAYS hatası             → id harcamaz
--   NOT NULL / CHECK / UNIQUE / FK      → id HARCAR
--   ROLLBACK                            → id HARCAR
--   Tek INSERT'te 3 satır, biri hatalı  → 3 id birden harcanır, hiçbiri eklenmez

-- Kontrol:
select last_value from person_id_seq;   -- sequence'ın en son verdiği değer
select max(p.id) from person p;         -- tablodaki en büyük id


-- 1.9) count(*) ve count(DISTINCT)
select count(*) from person;                        -- 5 → satırları sayar
select count(distinct p.first_name) from person p;  -- 4 → farklı, NULL olmayan değerleri sayar

-- Cevap: İki "Ali" iki satırdır ama tek bir değerdir.
--   count(*)               → satırlar
--   count(sütun)           → NULL olmayan değerler
--   count(DISTINCT sütun)  → farklı, NULL olmayan değerler
-- Dikkat: '' bir değerdir ve sayılır. 'Ali', 'ali' ve 'Ali ' üç farklı değerdir.


-- 1.10) DELETE, TRUNCATE ve RESTART IDENTITY
begin;
delete from car;                                      -- satırları siler, sequence devam eder
insert into car (make) values ('Toyota') returning id;   -- 6
truncate car;                                         -- tabloyu boşaltır, sequence YİNE devam eder
insert into car (make) values ('Toyota') returning id;   -- 7
truncate car restart identity;                        -- tabloyu boşaltır, sequence sıfırlanır
insert into car (make) values ('Toyota') returning id;   -- 1
rollback;

-- Cevap: Düz TRUNCATE sequence'a dokunmaz (varsayılanı CONTINUE IDENTITY).
--
--                         DELETE                 TRUNCATE
--   WHERE                 ✅                     ❌ her zaman tablonun tamamı
--   Nasıl                 satır satır            veri dosyalarını bir seferde atar
--   Büyük tablolarda      yavaş                  çok hızlı
--   Geri alınabilir mi    ✅ transaction içinde   ✅ PostgreSQL'de evet
--   Başka tablo FK ile    sadece ilgili satırlar  ❌ hata verir (CASCADE gerekir)
--   bağlıysa              engellenir
--
-- Sayacı sıfırlamak sadece test ve geliştirme tabloları içindir.
