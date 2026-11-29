/*
employee-manager: görevler

Self-referencing ilişki (employee.manager_id → employee.id), self join,
bağlı alt sorgu, satır ve grup seviyesi.
Başlangıç: schema.sql → data.sql
Veri: 10 departman (Legal, Research boş), 234 çalışan, 6 seviyeli hiyerarşi.
      Yöneticisi olmayan 2 kişi (CEO, danışman), departmansız 5 kişi.
*/

-- =====================================================================
-- GOREVLER
-- =====================================================================

-- 1) Her çalışan ve yöneticisinin adı (yöneticisi olmayanlar dahil)
select e.id   as employee_id,
       e.name as employee_name,
       m.id   as manager_id,
       m.name as manager_name
from employee e
left join employee m on m.id = e.manager_id
order by e.id;
-- Sonuç: 234   (INNER JOIN ile 232: CEO ve danışmanın manager_id'si NULL, eşleşmez)


-- 2) Yöneticisinden fazla kazananlar
select e.id, e.name, e.salary,
       m.name as manager_name, m.salary as manager_salary
from employee e
join employee m on m.id = e.manager_id
where e.salary > m.salary;
-- Sonuç: 5


-- 3) Yöneticisinden önce işe girenler
select e.id   as employee_id,
       e.name as employee_name,
       e.hire_date as employee_hired_at,
       m.hire_date as manager_hired_at
from employee e
join employee m on m.id = e.manager_id
where e.hire_date < m.hire_date;
-- Sonuç: 7


-- 4) Çalışan → yöneticisi → yöneticisinin yöneticisi
select e.id   as employee_id,
       e.name as employee_name,
       m.name as manager_name,
       g.name as grand_manager_name
from employee e
join employee m on m.id = e.manager_id
join employee g on g.id = m.manager_id
order by e.id;
-- Sonuç: 219


-- 5) Yöneticisiyle farklı departmanda olanlar
select e.id, e.name, e.department_id as employee_department,
       m.id as manager_id, m.name as manager_name, m.department_id as manager_department
from employee e
join employee m on m.id = e.manager_id
where e.department_id <> m.department_id;
-- 13


-- 6) Her yöneticinin doğrudan bağlı sayısı ve onların ortalama maaşı
select m.id,
       m.name                  as manager_name,
       count(*)                as employee_count,
       round(avg(e.salary), 2) as average_salary
from employee e
join employee m on m.id = e.manager_id
group by m.id
order by employee_count desc, m.id;
-- 54 yönetici, ilk satır Rashad Aliyev: 12 kişi, 6800.00


-- 7) 2'den fazla doğrudan bağlısı olan yöneticiler
select m.id,
       m.name   as manager_name,
       count(*) as employee_count
from employee e
join employee m on m.id = e.manager_id
group by m.id
having count(*) > 2
order by employee_count desc, m.id;
-- 35


-- 8) Her departmanın çalışan sayısı ve toplam maaşı (boşlar dahil)
select d.name,
       count(e.id)                as employee_count,
       coalesce(sum(e.salary), 0) as total
from department d
left join employee e on d.id = e.department_id
group by d.id
order by employee_count desc, d.id;
-- 10 satır: Engineering 77 / 341853.23 … Legal, Research 0 / 0


-- 9) Her departmanın, şirketin toplam maaşı içindeki payı (%)
select d.id,
       d.name,
       count(e.id)                as employees,
       coalesce(sum(e.salary), 0) as total_salary,
       round(100 * coalesce(sum(e.salary), 0) / (select sum(salary) from employee), 2) as proportion
from department d
left join employee e on e.department_id = d.id
group by d.id
order by proportion desc, d.id;
-- 10 satır, Engineering 32.30 … Legal, Research 0.00. Toplam ≈ 97.9

-- Neden %100 değil? Departmansız 5 kişi (%2.05) hiçbir departman satırına bağlanmıyor.
-- Sadece employee'den, group by e.department_id ile: 9 satır, NULL grubu dahil, toplam 100.

-- ⚠️ Denemelerim:
--   INNER JOIN                       → 8 satır: boş departmanlar yok
--   employee LEFT JOIN department    → 9 satır: NULL grubu var, boş departmanlar yok
--                                      LEFT JOIN SOLDAKİ tablonun satırlarını korur.
--                                      "Her departman" → solda department olmalı.

-- Bir sonucun üzerinde sorgu: derived table (alias zorunlu) ya da CTE
with dept_share as (
    select round(100 * sum(e.salary) / (select sum(salary) from employee), 2) as proportion
    from employee e
    group by e.department_id
)
select sum(proportion) from dept_share;
-- 99.99 (100 değil): her satır ayrı yuvarlandı, hatalar birikti.
-- Yuvarlanmış değerleri toplama. Önce topla, en son yuvarla.


-- =====================================================================
-- E10 Kimseyi yönetmeyenler
-- =====================================================================
select e.*
from employee e
where not exists (select 1 from employee r where r.manager_id = e.id)
order by e.id;
-- 180
-- İç alias r (report): r.manager_id = e.id → r, e'nin ASTI. m demek yanıltıcı.

select count(*) from employee
where id not in (select manager_id from employee);                -- 0 ❌
-- x NOT IN (a, b, NULL) = x <> a AND x <> b AND x <> NULL
--   yönetici (listede var): bir <> FALSE → FALSE        (doğru elenir)
--   yaprak  (listede yok) : TRUE AND … AND NULL → NULL  (WHERE sadece TRUE alır → elenir)
-- Kimse TRUE değil → 0. manager_id'de 2 NULL var (CEO, danışman).
-- EXISTS: "koşulun TRUE olduğu satır var mı?" → hep TRUE/FALSE, NULL'dan etkilenmez.
-- NOT IN şartsa: … (select manager_id from employee where manager_id is not null) → 180


-- =====================================================================
-- E11 Çalışanı olmayan departmanlar
-- =====================================================================
select d.id, d.name
from department d
left join employee e on e.department_id = d.id
where e.id is null
order by d.id;
-- Legal, Research

-- Aynısı NOT EXISTS ile (niyeti doğrudan söylüyor):
--   where not exists (select 1 from employee e where e.department_id = d.id)
-- ⚠️ İlk denememdeki GROUP BY gereksizdi: boş departman LEFT JOIN'den tek satırla
--   çıkar, dolu departmanların satırlarını WHERE atar → tekrar eden satır yok.
-- IS NULL testi hangi sütunda?
--   e.id               ✅ PK, gerçek satırda asla NULL değil
--   e.department_id    ✅ JOIN sütunu, eşleşen satırda = d.id
--   e.manager_id       ❌ gerçek satırda da NULL olabilir → Management de gelir (Rashad)


-- =====================================================================
-- E12 Bütün doğrudan bağlıları 5000'den az kazanan yöneticiler
-- =====================================================================
select m.*
from employee m
where exists     (select 1 from employee r where r.manager_id = m.id)
  and not exists (select 1 from employee r where r.manager_id = m.id and r.salary >= 5000)
order by m.id;
-- 24   (ilk EXISTS olmadan 204: 180 yaprak da "5000+ kazanan astı yok" — boş küme)


-- =====================================================================
-- E13 Her departmanda en yüksek maaşı alan(lar), eşitlik dahil
-- =====================================================================
select d.id, d.name, e.id, e.name, e.salary
from department d
join employee e on e.department_id = d.id
where not exists (
    select 1 from employee e2
    where e2.department_id = e.department_id
      and e2.salary > e.salary
)
order by e.salary desc, e.id;
-- 9 satır (Support: Elvin Rzayev, Konul Safarova, 7500)
-- Cümle: "Bir çalışan sonuçta yer alır, eğer kendi departmanında ondan fazla kazanan kimse yoksa."
-- Eşitlik kendiliğinden çözülüyor: Elvin ve Konul için "daha fazla" kazanan yok.

-- department JOIN'i olmadan:
--   from employee e
--   where e.department_id is not null and not exists (…)
-- Buradaki is not null GEREKLİ (E4'tekinin aksine):
--   departmansız çalışan → içteki eşitlik NULL → hiç eşleşme yok → NOT EXISTS TRUE
--   → 9 yerine 14 (departmansız 5 kişi de girer).
-- EXISTS'in içinde eşitlik NULL'ları eler; NOT EXISTS'te bu eleme ters çalışır.
-- INNER JOIN department ise onları zaten atıyor.

-- ⚠️ Takıldığım yer: satır seviyesi ile grup seviyesini TEK adımda çözmeye çalıştım.
--   1) group by d.id + e.id, e.name → ERROR: column "e.id" must appear in the GROUP BY …
--      GROUP BY satırları birleştirir. max() bir değer hesaplar, hangi satırdan
--      geldiğini hatırlamaz. (MySQL'in bazı modları rastgele bir isim gösterir.)
--   2) alt sorguyu SELECT'e koydum → SELECT sütun EKLER, satır SEÇMEZ. Seçmek WHERE'in işi.
--   3) max(e.salary)'yi iç sorguda dıştaki e üzerinde → tek satırın max'ı olmaz,
--      küme (departmanın çalışanları) bir FROM'da olmalı.
-- Çözüm: satır dış sorguda, grup iç sorguda.
-- Yöntem: görevi TEK bir çalışan hakkında bir koşul cümlesi olarak yaz → WHERE.
-- (max ile yol: not listesinde.)


-- =====================================================================
-- E14 Kendi departmanının ortalamasından fazla kazananlar
-- =====================================================================
select e.*
from employee e
where e.salary > (select avg(e2.salary)
                  from employee e2
                  where e2.department_id = e.department_id)
order by e.id;
-- 91
-- GROUP BY'sız aggregate: WHERE'den geçen bütün satırlar TEK grup.
--   select avg(salary) from employee where department_id = 7;   ← tek departmanın ortalaması
-- Sonra sabit 7 → e.department_id.
-- Departmansızlar kendiliğinden elenir: boş kümenin avg'si NULL → salary > NULL → NULL.
-- Karşılaştırmada round kullanma; yuvarlama sadece gösterim için.
-- İçerde avg(e2.salary): nitelenmemiş sütun önce iç tabloda aranır, ama okuyana belli olsun.

-- Alternatif: derived table + JOIN (ortalama sonuçta görünür, departman başına bir kez hesaplanır)
select e.id, e.name, e.department_id, e.salary,
       round(da.avg_salary, 2) as department_avg
from employee e
join (
    select department_id, avg(salary) as avg_salary
    from employee
    where department_id is not null
    group by department_id
) as da on da.department_id = e.department_id
where e.salary > da.avg_salary
order by e.department_id, e.salary desc;
-- 91


-- =====================================================================
-- E15 İkinci en yüksek maaş (farklı değer olarak)
-- =====================================================================
select distinct e.salary
from employee e
where (select count(distinct e2.salary)
       from employee e2
       where e2.salary > e.salary) = 1;
-- 11000.00
-- Fikir: "ondan fazla kazanan sayısı 1". = N - 1 yazınca N'inci en yüksek maaş.
-- Alt sorgu tek değer → bir değerin yazılabildiği her yere yazılabilir, = 1'in soluna da.

-- ⚠️ Eksiklerim:
--   count(*) (kişi sayar) → en üstte eşitlik varsa bozulur. Saymam gereken FARKLI MAAŞ değerleri.
--   distinct olmadan → ikinci sırada eşitlik varsa aynı değer birden çok satır.
-- Test: en üstte eşitlik → cevap 9500, tek satır (Kamran ve Fuad ikisi de 9500)
begin;
update employee set salary = 15000 where id = 4;   -- Leyla da 15000
select distinct e.salary
from employee e
where (select count(distinct e2.salary) from employee e2 where e2.salary > e.salary) = 1;
rollback;

-- Kenar durum: tek farklı maaş varsa 0 satır. LeetCode 176 bu durumda NULL'lı TEK satır ister.


-- =====================================================================
-- Bonus: aynı yıl işe giren çiftler (her çift bir kez)
-- =====================================================================
select e1.id   as employee_1_id,
       e1.name as employee_1,
       e2.id   as employee_2_id,
       e2.name as employee_2,
       extract(year from e1.hire_date) as hire_year
from employee e1
join employee e2 on extract(year from e1.hire_date) = extract(year from e2.hire_date)
where e1.id < e2.id
order by e1.id, e2.id;
-- 2153

-- ⚠️ İlk denemem (sadece yıl eşitliği): 4540 = 234 + 2 × 2153
--   234 : herkes kendisiyle eşleşti
--   ×2  : (A, B) ve (B, A) ayrı satırlar
-- <   → ÇİFTLER (her çift bir kez)        (person-car 7.13)
-- <>  → SATIRLAR (kendisi dışında bir eş)
-- extract içinde date_trunc gereksiz; ::int eşitlik için gerekmez (numeric = numeric).
-- date_trunc DATE girdisinde timestamptz döndürür → yılı göstermek için extract.
