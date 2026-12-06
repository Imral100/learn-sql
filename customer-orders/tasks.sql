-- 1) Her musterinin siparis sayisi (iptaller dahil). Siparisi olmayanlar 0.
select
    c.id,
    c.first_name,
    c.last_name,
count(o.id) as order_count
from customer c
left join orders o on o.customer_id = c.id
group by c.id
order by order_count desc, c.id;


-- 2) Her musterinin iptal edilmemis siparis sayisi ve toplam harcamasi, ayni sorguda. Hic olmayanlar 0.
-- 74 numarali musteri
select * from customer where id = 74;

-- 74 numarali musterinin iptal edilmemis siparis sayisi
select * from orders where customer_id = 74 and status <> 'cancelled';

-- HER musterinin iptal edilmemis siparis sayisi
select c.id, c.first_name, c.last_name, count(o.id)
from customer c
left join orders o on o.customer_id = c.id and o.status <> 'cancelled'
group by c.id
order by c.id;

-- Yukaridaki tabloya ek bir sutun eklenecek.
select
    c.id,
    c.first_name,
    c.last_name,
    count(distinct o.id) as order_count,
    coalesce(sum(oi.quantity * oi.unit_price), 0) as total_spending
from customer c
left join orders o on o.customer_id = c.id and o.status <> 'cancelled'
left join order_item oi on oi.order_id = o.id
group by c.id
order by c.id;


-- 3) Hic satilmamis urunler (iptal edilmemis sipariste gecmeyen urunler).
-- iptal edilmemis sipariste geciyor mu?

select
    p.id,
    p.name
from product p
where not exists (
                select 1
                from order_item oi
                join orders o on o.id = oi.order_id

                where p.id = oi.product_id
                    and o.status <> 'cancelled');


-- 4) Daha sonra donulecek...
-- Her urunun satilan toplam adedi ve getirdigi gelir. Satisi olmayanlar 0.

select p.id, p.name,
    coalesce(sum(oi.quantity), 0) as product_count,
    coalesce(sum(oi.quantity * oi.unit_price), 0) as total
from product p
left join order_item oi on oi.product_id = p.id
left join orders o on oi.order_id = o.id
where o.status <> 'cancelled'
group by p.id
order by total desc, p.id;


-- 5) Kategori basina gelir ve toplam gelirdeki payi (%)
select
    p.category,
    sum(oi.quantity * oi.unit_price) as total_category
from product p
join order_item oi on oi.product_id = p.id
join orders o on oi.order_id = o.id
where o.status <> 'cancelled'
group by p.category
order by total_category desc;


-- 6) Mart 2025'te verilen siparislerin sayisi (iptaller dahil)
select count(o.*)
from orders o
where o.ordered_at >= '2025-03-01' and o.ordered_at < '2025-04-01';

-- 7) 2025'in aylik geliri
-- 2025'in mart ayinda "iptal edilmemis" siparisler
select o.*
from orders o
where o.status <> 'cancelled'
and o.ordered_at >= '2025-03-01' and o.ordered_at < '2025-04-01';


select
    date_trunc('month', o.ordered_at)::date as order_date,
    sum (oi.quantity * oi.unit_price) as monthly_total
from orders o
join order_item oi on oi.order_id = o.id
where o.status <> 'cancelled'
and o.ordered_at >= '2025-01-01' and o.ordered_at < '2026-01-01'
group by date_trunc('month', o.ordered_at)
order by order_date;


-- 8) Cozulmedi!!!
-- Books kategorisindeki urunlerin hepsini satin almis musteriler.
--> Bir musteri sonucta yer aliyor, eger books katergorisinde onun "satin almadigi" hicbir urun yoksa.

/*
1) [74 | Aytan | Qurbanova]

2)
 74 | Aytan | Qurbanova |  1  |          74 | 2024-01-10 03:36:00+04 | delivered
 74 | Aytan | Qurbanova | 19  |          74 | 2024-03-27 04:56:00+04 | delivered

 3)
74 | Aytan | Qurbanova |  1  | 74 | delivered |  1  |        1 |         23 |        1 |      24.50
74 | Aytan | Qurbanova |  1  | 74 | delivered |  1  |        1 |         27 |        1 |     117.50
74 | Aytan | Qurbanova | 19  | 74 | delivered | 19  |       19 |          2 |        2 |      77.00
74 | Aytan | Qurbanova | 19  | 74 | delivered | 19  |       19 |          4 |        2 |      34.00
74 | Aytan | Qurbanova | 19  | 74 | delivered | 19  |       19 |         34 |        1 |       5.56
*/

select
    c.id,
    c.first_name,
    c.last_name
from customer c
join orders o on o.customer_id = c.id and o.status <> 'cancelled'
join order_item oi on oi.order_id = o.id

where c.id = 74
and not exists (select 1 from product p where p.category = 'Books' and p.id = oi.product_id)


-- 9) Cozulmedi!!!
-- Hem Electronics hem Furniture kategorisinden urun satin almis musteriler

-- 10) Butun siparisleri iptal edilmis musteriler
-- Eger en az bir tane iptal edilmemis siparisi bulunan musteriler

select c.id, c.first_name, c.last_name
from customer c
where exists (select 1 from orders o where o.customer_id = c.id)
and not exists (select 1 from orders o where o.customer_id = c.id and o.status <> 'cancelled')
order by c.id;


-- 11) Her musterinin en son verdigi siparis (iptaller dahil)

select c.id, c.first_name, c.last_name, o.id, o.ordered_at, o.status
from customer c
join orders o on o.customer_id = c.id
where not exists (select 1 from orders o2 where o2.customer_id = c.id and o2.ordered_at > o.ordered_at)
order by c.id;
-- 118

-- (en son siparisi iptal edilmemis musteriler)
select c.id, c.first_name, c.last_name, o.id, o.ordered_at, o.status
from customer c
join orders o on o.customer_id = c.id and o.status <> 'cancelled'
where not exists (select 1 from orders o2 where o2.customer_id = c.id and o2.ordered_at > o.ordered_at)
order by c.id;
-- 108


-- Aradaki 10 fark nereden kaynaklaniyor? Kodla gosterebilir misiniz?
-- a) ya tek bir iptal edilmis siparisi var ya da b)en son siparisi iptal edilmis
-- Bir baska deyisle, en son siparisi iptal edilmis 10 kisi var.

select c.*
from customer c
join orders o on o.customer_id = c.id
where not exists (select 1 from orders o2 where o2.customer_id = c.id and o2.ordered_at > o.ordered_at)
and o.status = 'cancelled';



-- * En az bir iptal edilmemiş siparişi olan müşteri sayısı 116
select c.id, c.first_name, c.last_name
from customer c
where exists (select 1 from orders o where o.customer_id = c.id and o.status <> 'cancelled')
order by c.id;


-- 12) Kendi kategorisinin ortalama fiyatindan pahali urunler (bugunku fiyat)

select
    p.id,
    p.name,
    p.category,
    p.price
from product p
where p.price > (select avg(p2.price) from product p2 where p2.category = p.category);

-- Derived Table fro average_price

select p.id, p.name, p.category, p.price,
    round(pc.average_category, 2) as average_category_price
from product p
join (
    select
        category,
        avg(price) as average_category
        from product
        group by category
    ) as pc on pc.category = p.category
where p.price > pc.average_category
order by average_category, p.price desc;


-- 13) Bugunku fiyatindan pahaliya satilmis kalemler (iptaller dahil)

select count(*)
from order_item oi
join product p on p.id = oi.product_id
where oi.unit_price > p.price;


--

select
    o.id,
    o.ordered_at,
    o.status,
    p.name,
    oi.product_id,

    p.price as today_price,
    oi.unit_price as sale_price

from orders o
join order_item oi on oi.order_id = o.id
join product p on p.id = oi.product_id
where oi.unit_price > p.price
order by oi.order_id;


-- 14) Ayni urunu birden fazla sipariste "satin almis" musteriler.

select c.id, c.first_name, c.last_name,
    p.name,
    oi.order_id

from customer c
join orders o on o.customer_id = c.id


-- 15) Toplami 500'den fazla olan siparisler (iptal edilmemis)

select
    o.id,
    sum(oi.quantity * oi.unit_price) as total_amount_order
from orders o
join order_item oi on oi.order_id = o.id
group by o.id
having sum(oi.quantity * oi.unit_price) > 500
order by o.id;


-- iptal edilmemis
select
    o.id,
    sum(oi.quantity * oi.unit_price) as total_amount_order
from orders o
join order_item oi on oi.order_id = o.id and o.status <> 'cancelled'
group by o.id
having sum(oi.quantity * oi.unit_price) > 500
order by o.id;

-- Siparis sahiplerinin bilgileri

select
    o.id as id_order,
    c.id as id_customer,
    c.first_name,
    c.last_name,
    sum(oi.quantity * oi.unit_price) as total_amount_order
from customer c
join orders o on o.customer_id = c.id and o.status <> 'cancelled'
join order_item oi on oi.order_id = o.id
group by o.id, c.id
having sum(oi.quantity * oi.unit_price) > 500
order by o.id;


select
    o.id,
    (select id, first_name, last_name from customer where id = o.customer_id),
    sum(oi.quantity * oi.unit_price) as total_amount_order
from customer c
join orders o on o.customer_id = c.id and o.status <> 'cancelled'
join order_item oi on oi.order_id = o.id
group by o.id
having sum(oi.quantity * oi.unit_price) > 500
order by o.id;


-- Bonus) Daha once siparis vermis ama 1 Haziran 2026'dan beri hic siparis vermemis musteriler (iptaller dahil)
select c.id, c.first_name, c.last_name
from customer c
where exists (select 1 from orders o where o.customer_id = c.id)
and not exists (select 1 from orders o where o.customer_id = c.id and o.ordered_at >= '2026-06-01');

------------------------------------------------------------------
------------------------------------------------------------------
------------------------------------------------------------------

-- 4) Her urunun satilan toplam adedi ve getirdigi gelir.

select
    p.id,
    p.name,
    count(*) filter (o.status is not null) as product_count
from product p
left join order_item oi on oi.product_id = p.id
left join orders o on o.id = oi.order_id and o.status <> 'cancelled'
group by p.id
order by product_count desc;


-- 8) Books kategorisindeki urunlerin hepsini satin almis musteriler
select
    c.id,
    c.first_name,
    c.last_name
from customer c
join orders o on o.customer_id = c.id and o.status <> 'cancelled'
join order_item oi on oi.order_id = o.id
join product p on p.id = oi.product_id and p.category = 'Books'
group by c.id
having count(distinct p.id) = (select count(id) from product where category = 'Books');


-- Bir musteri sonucta yer alir, eger 'Books' kategorisinden onun "satin almadigi" bir urun yoksa.

select
    c.id,
    c.first_name,
    c.last_name
from customer c
where not exists (
    select 1 from product p where p.category = 'Books'
    and not exists (
        select 1
        from order_item oi
        join orders o on o.id = oi.order_id
        where p.id = oi.product_id
        and c.id = o.customer_id
        and o.status <> 'cancelled'
    )
);


-- 9) Hem Electronics hem Furniture kategorisinden urun satin almis musteriler

-- 'Furniture' kategorisinden urun almis musteriler
select
    c.id,
    c.first_name,
    c.last_name
from customer c
join orders o on o.customer_id = c.id and o.status <> 'cancelled'
join order_item oi on oi.order_id = o.id

where exists (select 1 from product p where p.category = 'Furniture' and p.id = oi.product_id)
group by c.id;


--
select
    c.id,
    c.first_name,
    c.last_name
from customer c

where exists (
    select 1
    from order_item oi
    join orders o on o.id = oi.order_id
    join product p on p.id = oi.product_id
    where o.status <> 'cancelled'
    and p.category = 'Furniture'
    and c.id = o.customer_id
)

and exists (
    select 1
    from order_item oi
    join orders o on o.id = oi.order_id
    join product p on p.id = oi.product_id
    where o.status <> 'cancelled'
    and p.category = 'Electronics'
    and c.id = o.customer_id
);


-- Ayni sipariste hem 'Electronics' hem de 'Furniture' almis musteriler.
select
    c.id,
    c.first_name,
    c.last_name
from customer c

where exists (select 1 from orders o where o.customer_id = c.id and o.status <> 'cancelled'
    and exists (
        select 1
        from order_item oi
        join product p on p.id = oi.product_id and p.category = 'Electronics'
        where o.id = oi.order_id
    )

    and exists (
        select 1
        from order_item oi
        join product p on p.id = oi.product_id and p.category = 'Furniture'
        where o.id = oi.order_id
    )
);


-- 5) Kategori basina gelir ve toplam gelirdeki payi (%)

select
    p.category as product_category,
    sum(oi.quantity * oi.unit_price) as total,
    round(100 * sum(oi.quantity * oi.unit_price) / (select sum(oi.quantity * oi.unit_price) from order_item oi join orders o on o.id = oi.order_id and o.status <> 'cancelled'), 2) as proportion
from product p
join order_item oi on oi.product_id = p.id
join orders o on o.id = oi.order_id and o.status <> 'cancelled'
group by p.category
order by total desc;


-- 14) Ayni urunu birden fazla sipariste satin almis musteriler.
--  Oyle urun var midir, ayni musteri tarafindan birden fazla sipariste satin alinsin.

select
    c.id,
    c.first_name,
    c.last_name
from customer c
where exists (select 1 from product p
    where (
        select count(*)
        from order_item oi
        join orders o on o.id = oi.order_id and o.status <> 'cancelled'
        where c.id = o.customer_id
        and p.id = oi.product_id
    ) > 1
);

