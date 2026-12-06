create schema if not exists customer_orders;
set search_path to customer_orders;

drop table if exists order_item;
drop table if exists orders;
drop table if exists product;
drop table if exists customer;

create table customer (
    id bigint generated always as identity,
    first_name varchar(50) not null,
    last_name varchar(50) not null,
    email varchar(100),
    city varchar(50) not null,
    registered_at timestamptz not null default now(),

    -- constraints
    constraint customer_id_pk primary key (id),
    constraint customer_first_name_check check (trim(first_name) <> ''),
    constraint customer_last_name_check check (trim(last_name) <> ''),
    constraint customer_email_unique unique (email)
);


create table product (
    id bigint generated always as identity,
    name varchar(100) not null,
    category varchar(50) not null,
    price numeric(10, 2) not null, -- today's price
    is_active boolean  not null default true,

    -- constraints
    constraint product_id_pk primary key (id),
    constraint product_name_unique unique (name),
    constraint product_price_check check (price > 0)
);


create table orders (
    id bigint generated always as identity,
    customer_id bigint not null,
    ordered_at timestamptz not null,
    status varchar(20) not null default 'pending',
    shipped_at timestamptz,

    constraint orders_id_pk primary key (id),
    constraint orders_customer_id_fk foreign key (customer_id) references customer (id) on delete restrict, -- (sahipsiz siparis olmaz, siparisi olan musteri silinmez - finansal kayit kaybolmaz)
    constraint orders_status_check check (status in ('pending', 'paid', 'shipped', 'delivered', 'cancelled')),
    constraint orders_shipped_at_check check (shipped_at >= ordered_at),

    constraint orders_shipped_status_check check ((status in ('shipped', 'delivered') and shipped_at is not null) or (status not in ('shipped', 'delivered') and shipped_at is null))
    -- check ((status in ('shipped', 'delivered')) = (shipped_at is not null))
);

create table order_item (
    order_id bigint not null,
    product_id bigint not null,
    quantity int not null,
    unit_price numeric(10, 2) not null,

    constraint order_item_order_id_fk foreign key (order_id) references orders (id) on delete cascade, -- kalem, siparisin parcasi. Siparis yoksa kalemin bir anlami yok.
    constraint order_item_product_id_fk foreign key (product_id) references product (id) on delete restrict,
    constraint order_item_quantity_check check (quantity > 0),
    constraint order_item_unit_price_check check (unit_price >= 0),

    constraint order_item_pk primary key (order_id, product_id)
);

create index orders_customer_id_idx on orders (customer_id);
create index order_item_product_id_idx on order_item (product_id);