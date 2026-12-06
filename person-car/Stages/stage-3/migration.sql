-- =====================================================================
-- Aşama 3: ilişki (1:N)
--
-- Bir kişinin birden çok arabası olabilir, bir arabanın en fazla bir sahibi olur.
-- "Many" tarafı car olduğu için FK car tablosuna konur.
--
-- Başlangıç: stage-2 sonrası
-- =====================================================================

begin;

alter table car
    add column owner_id bigint,
    -- Kişi silinince araba sistemde kalır, sadece sahipsiz olur.
    -- (Satılan / el değiştiren araba için kişi silinmez, owner_id güncellenir.)
    add constraint car_owner_id_fk foreign key (owner_id) references person (id) on delete set null;

-- FK, child sütununa otomatik index EKLEMEZ.
-- JOIN'ler ve parent'tan yapılan DELETE'ler için gerekli.
create index car_owner_id_idx on car (owner_id);

commit;
