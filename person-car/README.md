# person-car

Bir kişinin birden çok arabası olabildiği **1:N** bir ilişki üzerinden, PostgreSQL'in temellerini
7 aşamada öğrendiğim şema.

```
person (1) ──────< (N) car
  id  ◄────────────── owner_id   (FK, NULL olabilir, ON DELETE SET NULL)
```

## Aşamalar

| Aşama | Yapı değişikliği | Konular |
|---|---|---|
| [1](Stages/stage-1/) | `person(id, first_name)`, `car(id, make)` | PRIMARY KEY, NOT NULL, sequence, `count(*)` / `count(DISTINCT)`, DELETE / TRUNCATE |
| [2](Stages/stage-2/) | `last_name`, `email`, `fin_code` · `model`, `price`, `vin` | ALTER TABLE, dolu tabloya NOT NULL, UNIQUE ve NULL, CHECK, regex, natural key |
| [3](Stages/stage-3/) | `car.owner_id` | FOREIGN KEY, 1:N, ON DELETE, INNER / LEFT JOIN, ON ile WHERE, anti-join |
| [4](Stages/stage-4/) | (5 araba daha) | GROUP BY, HAVING, LEFT JOIN + sayım, COALESCE, satır çoğalması |
| [5](Stages/stage-5/) | (50 + 50 veri) | EXISTS / NOT EXISTS, NOT IN tuzağı, "en az bir / hiç / hepsi / hem-hem / sadece" kalıpları |
| [6](Stages/stage-6/) | `date_of_birth`, `registered_at` · `production_year`, `purchased_at` | DATE / TIMESTAMP, AGE, BETWEEN tuzağı, iki sütunlu CHECK, constraint çakışması |
| [7](Stages/stage-7/) | `gender`, `country_of_birth` (1000 + 1000 veri) | Staging ile veri yükleme, bütün konuların gerçek ölçekte tekrarı |

Özet notlar: [NOTES.md](NOTES.md)

## Çalıştırmak

Önce boş bir veritabanı:

```bash
createdb learn_sql
```

### Hızlı yol: tabloların son hali

```bash
psql -d learn_sql -v ON_ERROR_STOP=1 -f person-car/schema.sql
```

### Tarihsel yol: aşama aşama

Her aşamanın görevleri, o aşamanın dosyaları çalıştırıldıktan sonra denenir.

```bash
P="psql -d learn_sql -v ON_ERROR_STOP=1 -f"

$P person-car/stage-1/schema.sql
$P person-car/stage-1/data.sql
$P person-car/stage-2/migration.sql
$P person-car/stage-3/migration.sql
$P person-car/stage-3/data.sql
$P person-car/stage-4/data.sql
$P person-car/stage-5/seed.sql
$P person-car/stage-6/migration.sql
$P person-car/stage-7/01_add_columns.sql
$P person-car/stage-7/02_load.sql
$P person-car/stage-7/03_constraints.sql
```

İki yolun aynı şemayı ürettiği doğrulandı:

```bash
pg_dump --schema-only -d <veritabanı_1> > a.sql
pg_dump --schema-only -d <veritabanı_2> > b.sql
diff a.sql b.sql     # sadece \restrict / \unrestrict satırları farklı
```
