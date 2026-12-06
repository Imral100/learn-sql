# learn-sql

PostgreSQL öğrenme günlüğüm. Her şema, basitten karmaşığa doğru **aşamalar** halinde geliştirildi.
Amaç sadece doğru sorguları değil, **neyi neden öğrendiğimi** de kayıt altına almak.

## İçerik

| Şema | Konular |
|---|---|
| [`person-car/`](person-car/) | PK, FK, 1:N ilişki, constraint'ler, JOIN, GROUP BY, EXISTS, tarih ve zaman |
| `employee-manager/` | Self-referencing ilişki, self join, hiyerarşiler |
| `customer-orders/` | N:M (many-to-many)ilişki, iki 1:N JOIN, ara tablo (junction table), composite primary key.

## Klasör yapısı
#### `person-car/` şeması kavramları öğrendiğim ilk yer olduğu için daha dikkatli ve açıklayıcı biçimde düzenlenmiştir. Diğer şemalar sadece yapılan işi göstermesi amacıyla kısa ve net oluşturulmuştur.

```
<şema>/
├── README.md        şemanın aşamaları ve nasıl çalıştırılacağı
├── schema.sql       tabloların SON hali
├── NOTES.md         bir sayfalık özet: akılda kalacaklar
└── stage-N/
    ├── schema.sql / migration.sql   yapı değişiklikleri
    ├── data.sql / seed.sql          veri
    └── tasks.sql                    görevler, çözümler ve açıklamalar
```


## `tasks.sql` dosyalarını okumak

- Dosyalar baştan sona çalıştırılmak için değil; her görev ayrı çalıştırılır.
- `❌` ile işaretli komutların hata vermesi **beklenir**.
- Veriyi değiştiren denemeler `BEGIN … ROLLBACK` içindedir.
- **⚠️ İlk denemem** notları, yaptığım hataları ve ondan ne öğrendiğimi gösterir. Bilerek silinmedi.

## Ortam

- PostgreSQL 16
- psql (Windows'ta Git Bash ile)

## Not

Bazı veri dosyaları (`seed.sql`, `02_load.sql`) bir veri üretim script'iyle hazırlandı.
Ham veri [Mockaroo](https://www.mockaroo.com/) ile üretildi. Bütün kişiler ve değerler sahtedir.
