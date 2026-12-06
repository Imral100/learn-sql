-- =====================================================================
-- Aşama 1: en basit hali
-- Her tabloda sadece bir kimlik (id) ve bir zorunlu metin sütunu var.
-- İki tablo arasında henüz hiçbir bağlantı yok.
-- =====================================================================

drop table if exists car;
drop table if exists person;

create table person (
    id bigint generated always as identity,
    first_name varchar(50) not null,

    constraint person_id_pk primary key (id)
);

create table car (
    id bigint generated always as identity,
    make varchar(50) not null,

    constraint car_id_pk primary key (id)
);
