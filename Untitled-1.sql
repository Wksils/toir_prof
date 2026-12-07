CREATE TABLE IF NOT EXISTS workshops(
    id serial PRIMARY KEY,
    code VARCHAR(20) not null UNIQUE,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS crew(
    id serial PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    code VARCHAR(20) NOT NULL UNIQUE,
    specialization VARCHAR(50) NOT NULL,
    workshop_id INTEGER REFERENCES workshops(id) ON DELETE RESTRICT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS users(
    id serial PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    middle_name VARCHAR(100),
    last_name VARCHAR(100) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(30) NOT NULL CHECK(role in('администратор', 'инженер', 'мастер', 'член бригады', 'руководитель')),
    email VARCHAR(150) NOT NULL UNIQUE CHECK(email LIKE '%_@_%.__%'),
    phone VARCHAR(20) NOT NULL UNIQUE,
    registered_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    crew_id INTEGER REFERENCES crew(id) ON DELETE RESTRICT,
    workshop_id INTEGER REFERENCES workshops(id) ON DELETE RESTRICT,

    CHECK(role <> 'член бригады' OR crew_id IS NOT NULL),
    CHECK(role <> 'мастер' OR workshop_id IS NOT NULL)
);

CREATE TABLE IF NOT EXISTS suppliers(
    id serial PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS manufacturers(
    id serial PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS equipments(
    id serial PRIMARY KEY,
    inventory_number VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    model VARCHAR(100) NOT NULL,
    serial_number VARCHAR(100) NOT NULL,
    commissioned_at DATE NOT NULL,
    put_into_work_at DATE,
    manufacturer_id INTEGER REFERENCES manufacturers(id) ON DELETE RESTRICT,
    warranty_until DATE,
    passport_url text,
    workshop_id INTEGER NOT NULL REFERENCES workshops(id) ON DELETE RESTRICT,
    status varchar(30) NOT NULL DEFAULT 'в работе'
        CHECK (status IN ('в работе', 'в ремонте', 'в простое', 'выведено из эксплуатации')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by INTEGER NOT NULL REFERENCES users(id),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by INTEGER NOT NULL REFERENCES users(id),

    CHECK (put_into_work_at IS NULL OR commissioned_at <= put_into_work_at)
);

CREATE TABLE IF NOT EXISTS equipment_status_history(
    id serial PRIMARY KEY,
    equipment_id INTEGER NOT NULL REFERENCES equipments(id) ON DELETE RESTRICT,
    status VARCHAR(30) NOT NULL
        CHECK (status IN ('в работе', 'в ремонте', 'в простое', 'выведено из эксплуатации')),
    started_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ended_at TIMESTAMPTZ,
    changed_by INTEGER REFERENCES users(id),

    CHECK(ended_at IS NULL OR ended_at >= started_at)
);

CREATE TABLE IF NOT EXISTS maintenance_types(
    id serial PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,
    name VARCHAR(150) NOT NULL,
    description text,
    period_days INTEGER,
    period_hours INTEGER,
    duration_hours NUMERIC(5, 1) NOT NULL CHECK(duration_hours > 0),
    requires_stop BOOLEAN NOT NULL DEFAULT TRUE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    CHECK(period_days IS NULL OR period_days > 0),
    CHECK(period_hours IS NULL OR period_hours > 0),
    CHECK(period_days IS NOT NULL OR period_hours IS NOT NULL)
);

CREATE TABLE IF NOT EXISTS maintenance_schedule(
    id serial PRIMARY KEY,
    equipment_id INTEGER NOT NULL REFERENCES equipments(id) ON DELETE RESTRICT,
    maintenance_type_id INTEGER NOT NULL REFERENCES maintenance_types(id) ON DELETE RESTRICT,
    planned_date DATE NOT NULL,
    crew_id INTEGER REFERENCES crew(id) ON DELETE RESTRICT,
    status varchar(20) NOT NULL DEFAULT 'запланировано'
        CHECK(status IN('запланировано', 'назначено', 'выполняется', 'выполнено', 'отменено')),
    cancel_reason TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by INTEGER NOT NULL REFERENCES users(id),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by INTEGER NOT NULL REFERENCES users(id),

    CHECK(status <> 'назначено' or crew_id IS NOT NULL),
    CHECK(status <> 'отменено' or cancel_reason IS NOT NULL)
);

CREATE TABLE IF NOT EXISTS work_orders(
    id serial PRIMARY KEY,
    number VARCHAR(20) NOT NULL UNIQUE,
    type VARCHAR(20) NOT NULL
        CHECK(type IN('плановая', 'аварийная', 'текущая')),
    priority VARCHAR(20) NOT NULL
        CHECK(priority IN ('низкий', 'средний', 'высокий', 'критический')),
    status VARCHAR(30) NOT NULL DEFAULT 'создана'
        CHECK(status IN ('создана', 'назначена', 'в работе', 'ожидает материалов', 'выполнена', 'закрыта', 'отменена')),
    description TEXT NOT NULL,
    failure_reason text,
    equipment_id integer not null references equipments(id) ON DELETE RESTRICT,
    master_id INTEGER NOT NULL REFERENCES users(id),
    crew_id INTEGER REFERENCES crew(id) ON DELETE RESTRICT,
    schedule_id INTEGER REFERENCES maintenance_schedule(id) ON DELETE RESTRICT,
    maintenance_type_id INTEGER REFERENCES maintenance_types(id) ON DELETE RESTRICT,
    planned_start TIMESTAMPTZ, 
    planned_end TIMESTAMPTZ,
    actual_start TIMESTAMPTZ,
    actual_end TIMESTAMPTZ,
    completion_report TEXT,
    downtime_hours NUMERIC(8,2) CHECK(downtime_hours >= 0),
    created_by INTEGER NOT NULL REFERENCES users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by INTEGER NOT NULL REFERENCES users(id),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CHECK(type <> 'аварийная' or failure_reason IS NOT NULL),
    CHECK(type <> 'плановая' or maintenance_type_id IS NOT NULL),
    CHECK(crew_id IS NULL OR (planned_start IS NOT NULL AND planned_end IS NOT NULL))
);

CREATE TABLE IF NOT EXISTS materials(
    id serial PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    unit VARCHAR(10) NOT NULL CHECK(unit IN('кг', 'шт', 'м', 'л')),
    stock_qty NUMERIC(12, 3) NOT NULL DEFAULT 0 CHECK(stock_qty >= 0),
    min_stock NUMERIC(12, 3) NOT NULL DEFAULT 0 CHECK(min_stock >= 0),
    storage_location VARCHAR(100),
    unit_price NUMERIC(12, 2) NOT NULL CHECK(unit_price >= 0),
    supplier_id INTEGER REFERENCES suppliers(id) ON DELETE RESTRICT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS work_order_materials(
    id serial PRIMARY KEY,
    work_order_id INTEGER NOT NULL REFERENCES work_orders(id) ON DELETE CASCADE,
    material_id INTEGER NOT NULL REFERENCES materials(id) ON DELETE RESTRICT,
    quantity NUMERIC(12, 3) NOT NULL CHECK(quantity > 0),
    unit_price NUMERIC(12, 2) NOT NULL CHECK(unit_price >= 0),
    written_off_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    written_off_by INTEGER NOT NULL REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS audit_logs(
    id serial PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    entity_type VARCHAR(50) NOT NULL,
    entity_id INTEGER NOT NULL,
    action VARCHAR(30) NOT NULL CHECK(action in('создание', 'обновление', 'удаление', 'изменение статуса')),
    old_value JSONB,
    new_value JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

create index if not exists ix_crew_workshop on crew (workshop_id);
create index if not exists ix_users_workshop on users (workshop_id);
create index if not exists ix_users_crew on users (crew_id);
create index if not exists ix_equipments_workshop on equipments(workshop_id);
create index if not exists ix_equipments_manuf on equipments(manufacturer_id);
create index if not exists ix_materials_supplier on materials (supplier_id);
create index if not exists ix_wom_order on work_order_materials (work_order_id);
create index if not exists ix_wom_material on work_order_materials(material_id);

create index if not exists ix_equipments_status on equipments (status);
create index if not exists ix_schedule_equipment on maintenance_schedule(equipment_id);
create index if not exists ix_schedule_date on maintenance_schedule(planned_date);
create index if not exists ix_schedule_status on maintenance_schedule(status);
create index if not exists ix_wo_equipment on work_orders (equipment_id);
create index if not exists ix_wo_crew on work_orders (crew_id);
create index if not exists ix_wo_status on work_orders (status);

create index if not exists ix_esh_equipment_period on equipment_status_history (equipment_id, started_at);
create index if not exists ix_audit_entity on audit_logs (entity_type, entity_id);
create index if not exists ix_audit_created on audit_logs(created_at);

create unique index if not exists ux_esh_one_open on equipment_status_history (equipment_id) where ended_at is null;
create unique index if not exists ux_schedule_one_active on maintenance_schedule (equipment_id, maintenance_type_id) where status in ('запланировано', 'назначено', 'выполняется');
create unique index if not exists ux_wo_one_per_schedule on work_orders(schedule_id) where schedule_id is not null;

-- два основных триггера. на чемпе писать в первую очередь!
create or replace function trg_equipments_before_update() returns trigger as $$
begin
    if old.status = 'выведено из эксплуатации' and new.status <> old.status then
        raise exception 'Оборудование % выведено из эксплуатации, смена статуса запрещена',
            old.inventory_number;
    end if;

    if new.put_into_work_at > CURRENT_DATE then raise exception 'Дата ввода в работу не может быть в будущем';
    end if;

    new.updated_at := now();
    return new;
end;
$$ language plpgsql;

drop trigger if exists equipments_before_update on equipments;
create trigger equipments_before_update before update on equipments 
    for each row execute function trg_equipments_before_update();


create or replace function trg_wo_check_dates() returns trigger as $$
begin
    if new.created_at > now() then
        raise exception 'Дата создания заявки не может быть в будущем';
    end if;

    if new.planned_start is not null and new.planned_start::date < new.created_at::date then
        raise exception 'Плановая дата начала не может быть раньше даты создания';
    end if;

    if new.planned_start is not null and new.planned_end is not null 
        and new.planned_end <= new.planned_start then
        raise exception 'Плановая дата окончания должна быть позже плановой даты начала';
    end if;

    if new.actual_start is not null and new.actual_start::date < new.created_at::date then
        raise exception 'Фактическая дата начала не может быть раньше даты создания';
    end if;

    if new.actual_start is not null and new.actual_end is not null and new.actual_end <= new.actual_start then
        raise exception 'Фактическая дата окончания должна быть позже фактической даты начала';
    end if;

    new.updated_at := now();
    return new;
end;
$$ language plpgsql;
drop trigger if exists wo_2_check_dates on work_orders;
create trigger wo_2_check_dates before insert or update on work_orders
for each row execute function trg_wo_check_dates();

create or replace function trg_wo_check_transition() returns trigger as $$
begin
    if new.status is not distinct from old.status then
        return new;
    end if;

    if new.status = 'отменена' then 
        if old.status in ('закрыта', 'отменена') then 
        raise exception 'Заявку в статусе "%" отменить нельзя', old.status;
    end if;

    if old.actual_start is not null then 
        raise exception 'Нельзя отменить заявку: работы уже начаты';
    end if;

    elsif not(
        (old.status = 'создана' and new.status='назначена') or
        (old.status = 'назначена' and new.status='в работе') or
        (old.status = 'в работе' and new.status in ('ожидает материалов', 'выполнена')) or
        (old.status = 'ожидает материалов' and new.status='в работе') or
        (old.status = 'выполнена' and new.status in ('закрыта', 'в работе')) 
    ) then 
    raise exception 'Недопустимый переход статуса заявки: % -> %', old.status, new.status;
    end if;

    if new.status = 'назначена' and new.crew_id is null then 
        raise exception 'Нельзя назначить заявку без бригады';
    end if;

    if new.status = 'в работе' and new.actual_start is null then 
        new.actual_start := now();
    end if;

    if new.status = 'выполнена' and new.actual_end is null then 
        new.actual_end := now();
    end if;
    return new;
end;
$$ language plpgsql;

drop trigger if exists wo_1_check_transition on work_orders;
create trigger wo_1_check_transition before update on work_orders
for each row execute function trg_wo_check_transition();

create sequence if not exists work_order_seq;
alter table work_orders
alter column number set default ('Z-' || extract(year from now())::integer || '-' || lpad(nextval('work_order_seq')::text, 4, '0'));

-- функции
 create or replace function get_equipment_downtime_hours(p_equipment_id integer, p_from date, p_to date) returns numeric as $$
 declare 
    v_from timestamptz := p_from::timestamptz;
    v_to timestamptz := (p_to + 1)::timestamptz;
    v_hours numeric;
begin
    if p_from > p_to then 
        raise exception 'Дата начала периода не может быть позже даты окончания';
    end if;

    if not exists (select 1 from equipments where id = p_equipment_id) then 
        raise exception 'Оборудование % не найдено', p_equipment_id;
    end if;

    select coalesce(sum(
        extract(epoch from
         least (coalesce(w.actual_end, now()), v_to) - greatest(w.actual_start, v_from)
         ) / 3600), 0)
    into v_hours from work_orders w where w.equipment_id = p_equipment_id 
    and w.status in ('в работе', 'выполнена')
    and w.actual_start is not NULL
    and w.actual_start < v_to
    and coalesce(w.actual_end, now()) > v_from;

    return round(v_hours, 2);
end;
$$ language plpgsql stable;

create or replace function next_maintenance_date(p_equipment_id integer, p_type_id integer)
returns date as $$
declare
    v_period integer;
    v_last date;
begin
    select period_days into v_period from maintenance_types 
    where id = p_type_id;

    if not found then
        raise exception 'Вид ТО % не найден', p_type_id;
    end if;

    if v_period is null then 
        return null;
    end if;

    select max(actual_end)::date into v_last from work_orders
    where equipment_id = p_equipment_id and maintenance_type_id = p_type_id
    and status in('выполнена', 'закрыта');

    if v_last is null then 
        select commissioned_at into v_last from equipments
        where id = p_equipment_id;

        if not found then 
            raise exception 'Оборудование % не найдено', p_equipment_id;
        end if;
    end if;

    return v_last + v_period;
end;
$$ language plpgsql stable;

create or replace function workshop_report(
    p_workshop_id integer, p_from date, p_to date
) returns table(block_name text, metric text, val numeric) as $$
declare 
    v_from timestamptz := p_from::timestamptz;
    v_to timestamptz := (p_to + 1):: timestamptz;

begin
     if p_from > p_to then
        raise exception 'Дата начала периода не может быть позже даты окончания';
    end if;

    if not exists (select 1 from workshops where id = p_workshop_id) then 
        raise exception 'Цех % не найден', p_workshop_id;
    end if;

    return query
    select t.block_text, t.metric_text, t.value_num
    from (
        select 1 as ord, 0::numeric as sub,
        'Оборудование'::text as block_text,
        'Всего единиц'::text as metric_text,
        count(*)::numeric as value_num
        from equipments e
        where e.workshop_id = p_workshop_id

        union all

        select 2, 0::numeric, 'Статусы оборудования', s.st, count(e.id)::numeric
            from (values ('в работе'), ('в ремонте'), ('в простое'), ('выведено из эксплуатации')) as s(st)
            left join equipments e on e.status = s.st and e.workshop_id = p_workshop_id
            group by s.st

        union all

        select 3, 0::numeric, 'Заявки', 'Создано', count(*)::numeric
            from work_orders w
            join equipments e on e.id = w.equipment_id
            where e.workshop_id = p_workshop_id 
            and w.created_at >= v_from and w.created_at < v_to

        union all 

        select 4, 0::numeric, 'Заявки', 'Выполнено', count(*)::numeric
            from work_orders w join equipments e on e.id = w.equipment_id
            where e.workshop_id = p_workshop_id
            and w.status in ('выполнена', 'закрыта')
            and w.actual_end >= v_from and w.actual_end < v_to

        union all

        select 5, 0::numeric, 'Заявки', 'Просрочено', count(*)::numeric
            from work_orders w join equipments e on e.id = w.equipment_id
            where e.workshop_id = p_workshop_id
            and w.planned_end >= v_from and w.planned_end < v_to
            and(
                (w.actual_start is null
                and w.status not in ('выполнена', 'закрыта', 'отменена')
                and w.planned_end < now())
                or w.actual_end > w.planned_end
            ) 

        union all

        select 6, 0::numeric, 'Простои', 'Общее время простоев, ч',
            coalesce(sum(get_equipment_downtime_hours(e.id, p_from, p_to)), 0)
        from equipments e
        where e.workshop_id = p_workshop_id

        union all

        select 7, 0::numeric, 'Заявки', 'Среднее время выполнения, ч',
            coalesce(round(avg(extract(epoch from (w.actual_end - w.actual_start)) / 3600), 2), 0)
        from work_orders w join equipments e on e.id = w.equipment_id
        where e.workshop_id = p_workshop_id 
        and w.actual_start is not null and w.actual_end is not null
        and w.actual_end >= v_from and w.actual_end < v_to

        union all

        (select 8, -count(*)::numeric, 'Причины отказов',
            w.failure_reason, count(*)::numeric
        from work_orders w join equipments e on e.id = w.equipment_id
        where e.workshop_id = p_workshop_id
        and w.failure_reason is not null
        and w.created_at >= v_from and w.created_at < v_to
        group by w.failure_reason order by count(*) desc limit 5)

        union all

        (select 9, -sum(wm.quantity), 'Топ 5 материалов по расходу',
            m.name || ' (' || m.unit || ')', sum(wm.quantity)
            from work_order_materials wm
            join work_orders w on w.id = wm.work_order_id
            join equipments e on e.id = w.equipment_id
            join materials m on m.id = wm.material_id
            where e.workshop_id = p_workshop_id
            and wm.written_off_at >= v_from and wm.written_off_at < v_to
            group by m.id, m.name, m.unit
            order by sum(wm.quantity) desc limit 5)
    ) as t(ord, sub, block_text, metric_text,value_num) order by t.ord, t.sub, t.metric_text;
end;
$$ language plpgsql stable;