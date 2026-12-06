-- =====================================================================
-- Aşama 2: görevler
--
-- Konular: ALTER TABLE, dolu tabloya NOT NULL sütun eklemek, UNIQUE ve NULL,
--          CHECK, regex ile format kontrolü, natural key
--
-- 2.1 ve 2.2 → stage-1 durumunda (migration ÖNCESİ) çalıştır.
-- 2.3 ve sonrası → migration SONRASI çalıştır.
-- ❌ ile işaretli komutların hata vermesi BEKLENİYOR.
-- =====================================================================


-- 2.1) Dolu tabloya NOT NULL sütun eklemek   (migration öncesi)
begin;
-- ❌ column "last_name" of relation "person" contains null values
alter table person add column last_name varchar(50) not null;
rollback;

-- Cevap: Yeni sütun eklendiğinde mevcut 5 satırda değer olmadığı için hepsi NULL olur.
-- NULL satırlar varken NOT NULL kuralı sağlanamaz.
-- Doğru yol 3 adım: ekle → doldur → NOT NULL yap (bkz. migration.sql).
--
-- ⚠️ İlk denemem:
--   alter table person add column last_name varchar(50);
--   update person set last_name = '';            ← boşlukları '' ile doldurmak
--   alter table person alter column last_name set not null;
-- Teknik olarak çalışır ama amacı boşa çıkarır: '' bir değerdir, soyad BİLİNİYOR
-- gibi görünür. Ayrıca sonradan eklenen CHECK (trim(last_name) <> '') bu satırlar
-- yüzünden eklenemez. Boşlukları anlamsız değerlerle ('', '-', 'unknown')
-- doldurmak kötü bir alışkanlıktır: ya gerçek değer, ya da sütun NULL kalır.
--
-- Not: Tablo BOŞKEN NOT NULL sütun eklemek hata vermez (NULL kalacak satır yok).
-- Migration'ları her zaman DOLU bir tabloda test et.


-- 2.2) DEFAULT ile çözmeye çalışmak   (migration öncesi)
begin;
-- ❌ could not create unique index "person_fin_code_unique"
--    DETAIL: Key (fin_code)=(AAAAAAA) is duplicated.
alter table person
    add column fin_code varchar(7) not null default 'AAAAAAA',
    add constraint person_fin_code_unique unique (fin_code);
rollback;

-- Cevap: DEFAULT, NOT NULL sorununu çözer ama 5 satırın hepsine AYNI değeri verir.
-- UNIQUE ise bunu kabul etmez.
--
--                    NOT NULL    UNIQUE
--   DEFAULT yok      ❌ NULL      ✅
--   DEFAULT var      ✅           ❌ hepsi aynı
--
-- DEFAULT, herkes için aynı olabilecek değerler içindir (status, created_at).
-- Satırdan satıra FARKLI olması gereken değerler (FİN, VIN, email) için değil.


-- 2.3) email: UNIQUE ve NULL
begin;
-- ❌ duplicate key value violates unique constraint "person_email_unique"
update person set email = 'ali@mail.az' where id = 2;
rollback;

select p.id, p.first_name, p.email from person p where p.email is null;   -- 3 ve 5: ikisi de NULL ✅

-- Cevap: UNIQUE iki değeri eşitlikle karşılaştırır. NULL = NULL ise TRUE değil, NULL döner.
-- Bu yüzden iki NULL "aynı değer" sayılmaz; istenen kadar NULL olabilir.
-- UNIQUE "dolu değerler tekrar edemez" demektir, "değer zorunlu" demez.
-- Hem zorunlu hem tekrarsız için: NOT NULL + UNIQUE (fin_code gibi).
-- (PostgreSQL 15+: UNIQUE NULLS NOT DISTINCT → en fazla bir NULL.)


-- 2.4) FİN kodu: natural key'in sınırı
begin;
-- ❌ duplicate key value violates unique constraint "person_fin_code_unique"
insert into person (first_name, last_name, fin_code) values ('Ali', 'Aliyev', '5AB2C3D');
rollback;

begin;
-- ✅ eklendi: son harf farklı
insert into person (first_name, last_name, fin_code) values ('Ali', 'Aliyev', '5AB2C3E');
rollback;

-- Cevap: İkinci kayıt, aynı kişinin FİN'i yanlış yazılarak eklenmiş hali olabilir.
-- PostgreSQL bunu bilemez: format doğru, değer benzersiz.
-- Natural key DEĞERİ korur, KİŞİYİ değil.
-- Gerçek sistemlerde: kontrol hanesi, resmi kaynaktan doğrulama, tekrar şüphesi kontrolü.


-- 2.5) Geçersiz formatlar
begin;
-- ❌ violates check constraint "person_fin_code_check"   (küçük harf)
insert into person (first_name, last_name, fin_code) values ('Test', 'Test', '5ab2c3d');
rollback;

begin;
-- ❌ violates check constraint "person_fin_code_check"   (6 karakter)
insert into person (first_name, last_name, fin_code) values ('Test', 'Test', '5AB2C3');
rollback;

begin;
-- ❌ violates check constraint "car_vin_check"   (içinde O harfi var)
insert into car (make, model, price, vin) values ('Test', 'Test', 1000, 'WBAOA5C59DF358671');
rollback;

-- Regex notları:
--   ^ ve $         metnin başı ve sonu. Bunlar olmadan '[A-Z0-9]{7}' metnin
--                  İÇİNDE 7 uygun karakter bulursa eşleşir ('xx5AB2C3Dyy' → true).
--   [A-Z0-9]       büyük harf ya da rakam
--   [A-HJ-NPR-Z]   I, O ve Q hariç büyük harfler (VIN)
--   {7}, {17}      tam olarak bu kadar
-- ⚠️ İlk denemem: '^[A-HJ-NPR-Z0-9]$' ({17} eksik) → sadece TEK karakterlik VIN
--    kabul ediyordu, gerçek VIN'lerin hepsini reddediyordu.
--
-- Format kontrolü katmanları:
--   frontend  → kullanıcıya anında geri bildirim (atlatılabilir)
--   backend   → iş kuralları, normalleştirme (upper, trim), anlaşılır mesajlar
--   veritabanı (CHECK) → son savunma hattı, hiçbir yoldan kötü veri girmez
-- Format doğru olması, değerin GERÇEK olduğu anlamına gelmez.


-- 2.6) Boşluktan ibaret soyad
begin;
-- ❌ violates check constraint "person_last_name_check"
insert into person (first_name, last_name, fin_code) values ('Test', '   ', 'ZZZ9999');
rollback;

-- trim() baştaki ve sondaki boşlukları siler; '' ve '   ' ikisi de reddedilir.


-- 2.7) Fiyat: iki farklı hata
begin;
-- ❌ violates check constraint "car_price_check"      ← iş kuralı (CHECK)
insert into car (make, model, price, vin) values ('Test', 'Test', 0, 'AAAAAAAAAAAAAAAAA');
rollback;

begin;
-- ❌ numeric field overflow                            ← veri tipinin sınırı
--    A field with precision 10, scale 2 must round to an absolute value less than 10^8.
insert into car (make, model, price, vin) values ('Test', 'Test', 12345678901, 'AAAAAAAAAAAAAAAAA');
rollback;

-- Cevap: İlki BİZİM koyduğumuz kural (CHECK), ikincisi tipin kendisinin sınırı.
-- NUMERIC(10,2) → toplam 10 hane, 2'si ondalık → en fazla 99.999.999,99.


-- 2.8) Natural key seçimi: email mi, fin_code mi?
-- Cevap: fin_code.
--   - Kimlik kartında var, gerçek hayatta bir karşılığı var.
--   - NOT NULL + UNIQUE. email NULL olabilir, bu da satırları benzersiz tanımlamayı kısıtlar.
--   - Kararlı: insanlar email değiştirir, FİN genellikle değişmez.
--
-- Sınırları:
--   - Herkeste olmayabilir (yabancılar).
--   - Hassas veridir: PK olursa FK'lere, URL'lere, loglara yayılır.
-- Bu yüzden doğru yeri PK değil, surrogate PK'nin (id) yanındaki UNIQUE sütun.
