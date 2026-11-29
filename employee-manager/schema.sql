create schema if not exists employee_manager;
set search_path to employee_manager;

drop table if exists employee;
drop table if exists department;

create table department (
    id bigint generated always as identity,
    name varchar(100) not null,

    constraint department_id_pk primary key (id), -- not null and unique automatically
    constraint department_name_unique unique (name)
);

create table employee (
    id bigint generated always as identity,
    name varchar(50) not null,
    department_id bigint,
    manager_id bigint,
    salary numeric(10, 2) not null,
    hire_date date not null,

    constraint employee_id_pk primary key (id),
    constraint employee_name_check check (trim(name) <> ''),
    constraint employee_department_id_fk foreign key (department_id) references department (id) on delete set null,
    constraint employee_manager_id_fk foreign key (manager_id) references employee (id) on delete set null,
    constraint employee_salary_check check (salary > 0),
    constraint employee_hire_date_check check (hire_date <= current_date),

    -- is kurallari
    constraint employee_manager_id_check check (manager_id <> id)
);

create index employee_department_id_idx on employee (department_id);
create index employee_manager_id_idx on employee (manager_id);
