
-- Пароль у ВСЕХ пользователей: Password123!  

BEGIN;

ALTER TABLE equipments           DISABLE TRIGGER USER;
ALTER TABLE work_orders          DISABLE TRIGGER USER;
ALTER TABLE maintenance_schedule DISABLE TRIGGER USER;
ALTER TABLE work_order_materials DISABLE TRIGGER USER;


-- ---------------------------------------------------------------------
-- Цеха и бригады
-- ---------------------------------------------------------------------
INSERT INTO workshops (id, code, name) VALUES
(1, 'CEH-1', 'Механосборочный цех №1'),
(2, 'CEH-2', 'Сварочно-заготовительный цех №2');

INSERT INTO crew (id, name, code, specialization, workshop_id) VALUES
(1, 'Механики цеха №1',         'BR-MEH-1', 'механики',  1),
(2, 'Электрики цеха №1',        'BR-ELE-1', 'электрики', 1),
(3, 'Механики цеха №2',         'BR-MEH-2', 'механики',  2),
(4, 'Мобильная бригада КИПиА',  'BR-MOB-1', 'КИПиА',     NULL);   -- мобильная: цех не задан


-- ---------------------------------------------------------------------
-- Пользователи (пароль всех: Password123!)
-- ---------------------------------------------------------------------
INSERT INTO users (id, first_name, middle_name, last_name, password_hash, role, email, phone, crew_id, workshop_id) VALUES
(1, 'Пётр',    'Сергеевич',   'Иванов',    '$2a$10$T1moH.8Y3pGYbrOGFh190OhQT1JVc8hXIkE2r2lM.4DPiEAoXI..a', 'администратор', 'admin@toir.local',    '+79000000001', NULL, NULL),
(2, 'Анна',    'Викторовна',  'Смирнова',  '$2a$10$T1moH.8Y3pGYbrOGFh190OhQT1JVc8hXIkE2r2lM.4DPiEAoXI..a', 'инженер',       'engineer@toir.local', '+79000000002', NULL, NULL),
(3, 'Дмитрий', 'Олегович',    'Кузнецов',  '$2a$10$T1moH.8Y3pGYbrOGFh190OhQT1JVc8hXIkE2r2lM.4DPiEAoXI..a', 'руководитель',  'chief@toir.local',    '+79000000003', NULL, NULL),
(4, 'Алексей', 'Николаевич',  'Петров',    '$2a$10$T1moH.8Y3pGYbrOGFh190OhQT1JVc8hXIkE2r2lM.4DPiEAoXI..a', 'мастер',        'master1@toir.local',  '+79000000004', NULL, 1),
(5, 'Марина',  'Игоревна',    'Орлова',    '$2a$10$T1moH.8Y3pGYbrOGFh190OhQT1JVc8hXIkE2r2lM.4DPiEAoXI..a', 'мастер',        'master2@toir.local',  '+79000000005', NULL, 2),
(6, 'Сергей',  'Андреевич',   'Соколов',   '$2a$10$T1moH.8Y3pGYbrOGFh190OhQT1JVc8hXIkE2r2lM.4DPiEAoXI..a', 'член бригады',  'worker1@toir.local',  '+79000000006', 1, NULL),
(7, 'Илья',    'Павлович',    'Волков',    '$2a$10$T1moH.8Y3pGYbrOGFh190OhQT1JVc8hXIkE2r2lM.4DPiEAoXI..a', 'член бригады',  'worker2@toir.local',  '+79000000007', 2, NULL),
(8, 'Олег',    'Васильевич',  'Морозов',   '$2a$10$T1moH.8Y3pGYbrOGFh190OhQT1JVc8hXIkE2r2lM.4DPiEAoXI..a', 'член бригады',  'worker3@toir.local',  '+79000000008', 3, NULL),
(9, 'Андрей',  'Романович',   'Лебедев',   '$2a$10$T1moH.8Y3pGYbrOGFh190OhQT1JVc8hXIkE2r2lM.4DPiEAoXI..a', 'член бригады',  'worker4@toir.local',  '+79000000009', 4, NULL);


-- ---------------------------------------------------------------------
-- Справочники: поставщики, производители, материалы, виды ТО
-- ---------------------------------------------------------------------
INSERT INTO suppliers (id, name) VALUES
(1, 'ООО "МеталлСнаб"'),
(2, 'АО "ПромКомплект"'),
(3, 'ИП Сидоров А. В.');

INSERT INTO manufacturers (id, name) VALUES
(1, 'СтанкоПром'),
(2, 'МеталлМаш'),
(3, 'ГидроТех'),
(4, 'ЭлектроМаш');

-- остатки указаны уже ПОСЛЕ списаний из блока work_order_materials ниже;
-- MAT-002 и MAT-007 на минимуме или ниже: для проверки предупреждения о нехватке
INSERT INTO materials (id, code, name, unit, stock_qty, min_stock, storage_location, unit_price, supplier_id) VALUES
(1, 'MAT-001', 'Подшипник 6205',                'шт', 40,   10, 'Стеллаж A-1', 350.00,  1),
(2, 'MAT-002', 'Ремень клиновой А-1400',        'шт', 3,    5,  'Стеллаж A-2', 420.00,  1),
(3, 'MAT-003', 'Масло индустриальное И-20',     'л',  200,  50, 'Стеллаж B-1', 95.50,   2),
(4, 'MAT-004', 'Смазка Литол-24',               'кг', 15,   10, 'Стеллаж B-2', 180.00,  2),
(5, 'MAT-005', 'Фильтр гидравлический',         'шт', 12,   4,  'Стеллаж A-3', 1250.00, 3),
(6, 'MAT-006', 'Электрод сварочный 3 мм',       'кг', 60,   20, 'Стеллаж C-1', 140.00,  1),
(7, 'MAT-007', 'Контактор КМ-25',               'шт', 4,    4,  'Стеллаж D-1', 980.00,  3),
(8, 'MAT-008', 'Датчик температуры ДТС',        'шт', 25,   5,  'Стеллаж D-2', 560.00,  3);

INSERT INTO maintenance_types (id, code, name, description, period_days, period_hours, duration_hours, requires_stop) VALUES
(1, 'TO-1', 'Ежемесячное ТО',     'Осмотр, чистка, смазка узлов',                 30,   NULL, 4.0,   FALSE),
(2, 'TO-2', 'Квартальное ТО',     'Проверка крепежа, регулировка, замена расходников', 90, NULL, 8.0,   TRUE),
(3, 'TP',   'Текущий ремонт',     'Замена изношенных деталей и узлов',            365,  2000, 24.0,  TRUE),
(4, 'KR',   'Капитальный ремонт', 'Полная разборка и восстановление ресурса',     1825, NULL, 120.0, TRUE);


-- ---------------------------------------------------------------------
-- Оборудование (10 единиц, разные цеха и статусы)
-- ---------------------------------------------------------------------
INSERT INTO equipments (id, inventory_number, name, model, serial_number, commissioned_at, put_into_work_at,
                        manufacturer_id, warranty_until, passport_url, workshop_id, status,
                        created_at, created_by, updated_at, updated_by) VALUES
(1,  'INV-001', 'Токарный станок',            '16К20',  'SN-16K20-0001', '2022-03-15', '2022-03-20', 1, '2025-03-15', 'https://example.com/passports/inv-001.pdf', 1, 'в работе',                   now() - interval '200 days', 4, now() - interval '15 days', 4),
(2,  'INV-002', 'Фрезерный станок',           '6Р82',   'SN-6R82-0002',  '2021-09-01', '2021-09-10', 1, '2024-09-01', 'https://example.com/passports/inv-002.pdf', 1, 'в ремонте',                  now() - interval '200 days', 4, now() - interval '2 days',  4),
(3,  'INV-003', 'Сверлильный станок',         '2М112',  'SN-2M112-0003', '2023-01-10', '2023-01-15', 2, '2026-01-10', 'https://example.com/passports/inv-003.pdf', 1, 'в работе',                   now() - interval '200 days', 4, now() - interval '10 days', 4),
(4,  'INV-004', 'Пресс гидравлический',       'П-6330', 'SN-P6330-0004', '2020-06-20', '2020-07-01', 3, '2023-06-20', 'https://example.com/passports/inv-004.pdf', 1, 'в простое',                  now() - interval '200 days', 4, now() - interval '4 days',  4),
(5,  'INV-005', 'Шлифовальный станок',        '3К12',   'SN-3K12-0005',  '2022-11-05', '2022-11-12', 1, '2025-11-05', 'https://example.com/passports/inv-005.pdf', 1, 'в работе',                   now() - interval '200 days', 4, now() - interval '8 days',  4),
(6,  'INV-006', 'Компрессор винтовой',        'ВК-30',  'SN-VK30-0006',  '2018-04-02', '2018-04-10', 4, '2021-04-02', NULL,                                        1, 'выведено из эксплуатации',     now() - interval '200 days', 4, now() - interval '30 days', 4),
(7,  'INV-007', 'Кран-балка',                 'КБ-5',   'SN-KB5-0007',   '2019-08-14', '2019-08-20', 2, '2022-08-14', 'https://example.com/passports/inv-007.pdf', 2, 'в работе',                   now() - interval '200 days', 5, now() - interval '3 days',  5),
(8,  'INV-008', 'Сварочный полуавтомат',      'ПДГ-250','SN-PDG250-0008','2023-05-22', '2023-05-25', 4, '2026-05-22', 'https://example.com/passports/inv-008.pdf', 2, 'в работе',                   now() - interval '200 days', 5, now() - interval '12 days', 5),
(9,  'INV-009', 'Конвейер ленточный',         'ЛК-12',  'SN-LK12-0009',  '2021-02-18', '2021-03-01', 2, '2024-02-18', 'https://example.com/passports/inv-009.pdf', 2, 'в ремонте',                  now() - interval '200 days', 5, now() - interval '1 day',   5),
(10, 'INV-010', 'Вентиляционная установка',   'ВУ-3',   'SN-VU3-0010',   '2024-01-30', '2024-02-05', 4, '2027-01-30', 'https://example.com/passports/inv-010.pdf', 2, 'в работе',                   now() - interval '200 days', 5, now() - interval '200 days', 5);


-- ---------------------------------------------------------------------
-- История статусов оборудования (то, что обычно писал бы триггер)
-- ---------------------------------------------------------------------
INSERT INTO equipment_status_history (equipment_id, status, started_at, ended_at, changed_by) VALUES
-- INV-001: короткий ремонт 15 дней назад
(1, 'в работе',  now() - interval '200 days',                           now() - interval '15 days',                          4),
(1, 'в ремонте', now() - interval '15 days',                            now() - interval '15 days' + interval '6 hours',     4),
(1, 'в работе',  now() - interval '15 days' + interval '6 hours',       NULL,                                                4),
-- INV-002: ремонт 2 дня, потом снова в ремонте (текущая авария)
(2, 'в работе',  now() - interval '200 days',                           now() - interval '21 days',                          4),
(2, 'в ремонте', now() - interval '21 days',                            now() - interval '19 days',                          4),
(2, 'в работе',  now() - interval '19 days',                            now() - interval '2 days',                           4),
(2, 'в ремонте', now() - interval '2 days',                             NULL,                                                4),
-- INV-003
(3, 'в работе',  now() - interval '200 days',                           now() - interval '10 days',                          4),
(3, 'в ремонте', now() - interval '10 days',                            now() - interval '10 days' + interval '9 hours',     4),
(3, 'в работе',  now() - interval '10 days' + interval '9 hours',       NULL,                                                4),
-- INV-004: простой 4 дня
(4, 'в работе',  now() - interval '200 days',                           now() - interval '4 days',                           4),
(4, 'в простое', now() - interval '4 days',                             NULL,                                                4),
-- INV-006: выведено из эксплуатации
(6, 'в работе',  now() - interval '200 days',                           now() - interval '30 days',                          4),
(6, 'выведено из эксплуатации', now() - interval '30 days',             NULL,                                                4),
-- INV-009: ремонт со вчерашнего дня
(9, 'в работе',  now() - interval '200 days',                           now() - interval '1 day',                            5),
(9, 'в ремонте', now() - interval '1 day',                              NULL,                                                5);

-- остальному оборудованию (5, 7, 8, 10) достаточно одной открытой записи
INSERT INTO equipment_status_history (equipment_id, status, started_at, ended_at, changed_by)
SELECT e.id, e.status, e.created_at, NULL, e.created_by
  FROM equipments e
 WHERE NOT EXISTS (SELECT 1 FROM equipment_status_history h WHERE h.equipment_id = e.id);


-- ---------------------------------------------------------------------
-- График планового ТО
-- ---------------------------------------------------------------------
INSERT INTO maintenance_schedule (id, equipment_id, maintenance_type_id, planned_date, crew_id, status, cancel_reason, created_by, updated_by) VALUES
(1, 1,  1, current_date + 3,  NULL, 'запланировано', NULL, 2, 2),   -- ближайшее
(2, 3,  1, current_date + 10, 1,    'назначено',     NULL, 2, 4),
(3, 5,  2, current_date - 5,  NULL, 'запланировано', NULL, 2, 2),   -- просрочено
(4, 7,  1, current_date - 1,  3,    'назначено',     NULL, 2, 5),   -- просрочено (по заявке 9)
(5, 8,  2, current_date + 25, NULL, 'запланировано', NULL, 2, 2),
(6, 2,  3, current_date - 20, 1,    'выполнено',     NULL, 2, 4),   -- закрытая заявка 1
(7, 10, 1, current_date + 6,  NULL, 'запланировано', NULL, 2, 2),   -- ближайшее
(8, 4,  2, current_date + 40, NULL, 'отменено',      'Оборудование в простое, ТО нецелесообразно', 2, 4),
(9, 9,  1, current_date - 1,  4,    'выполняется',   NULL, 2, 5);   -- заявка 6 в работе


-- ---------------------------------------------------------------------
-- Заявки (14 штук, номер Z-ГГГГ-NNNN выдаёт DEFAULT по порядку id)
-- ---------------------------------------------------------------------
INSERT INTO work_orders (id, type, priority, status, description, failure_reason,
                         equipment_id, master_id, crew_id, schedule_id, maintenance_type_id,
                         planned_start, planned_end, actual_start, actual_end,
                         completion_report, downtime_hours,
                         created_by, created_at, updated_by, updated_at) VALUES
-- 1: плановый текущий ремонт, закрыта (график 6)
(1, 'плановая', 'средний', 'закрыта', 'Текущий ремонт фрезерного станка', NULL,
    2, 4, 1, 6, 3,
    now() - interval '21 days', now() - interval '19 days', now() - interval '21 days', now() - interval '19 days',
    'Заменены фильтр и подшипники, станок проверен под нагрузкой', 48.00,
    4, now() - interval '22 days', 4, now() - interval '19 days'),
-- 2: авария, закрыта
(2, 'аварийная', 'критический', 'закрыта', 'Остановка станка из-за обрыва приводного ремня', 'Обрыв приводного ремня',
    1, 4, 1, NULL, NULL,
    now() - interval '15 days', now() - interval '15 days' + interval '8 hours', now() - interval '15 days', now() - interval '15 days' + interval '6 hours',
    'Ремень заменён, натяжение отрегулировано', 6.00,
    4, now() - interval '15 days 1 hour', 4, now() - interval '15 days' + interval '6 hours'),
-- 3: авария, закрыта
(3, 'аварийная', 'высокий', 'закрыта', 'Перегрев электродвигателя главного привода', 'Перегрев электродвигателя',
    3, 4, 2, NULL, NULL,
    now() - interval '10 days', now() - interval '10 days' + interval '10 hours', now() - interval '10 days', now() - interval '10 days' + interval '9 hours',
    'Заменён контактор, проверена изоляция обмоток', 9.00,
    4, now() - interval '10 days 1 hour', 4, now() - interval '10 days' + interval '9 hours'),
-- 4: текущая, закрыта
(4, 'текущая', 'низкий', 'закрыта', 'Замена смазки в узлах шлифовального станка', NULL,
    5, 4, 1, NULL, NULL,
    now() - interval '8 days', now() - interval '8 days' + interval '4 hours', now() - interval '8 days', now() - interval '8 days' + interval '3 hours',
    'Смазка заменена во всех узлах', 3.00,
    4, now() - interval '8 days 1 hour', 4, now() - interval '8 days' + interval '3 hours'),
-- 5: авария, выполнена (ожидает закрытия мастером)
(5, 'аварийная', 'высокий', 'выполнена', 'Заклинивание грузовой тали', 'Заклинивание тали',
    7, 5, 3, NULL, NULL,
    now() - interval '3 days', now() - interval '3 days' + interval '6 hours', now() - interval '3 days', now() - interval '3 days' + interval '5 hours',
    'Таль очищена, заменена смазка', 5.00,
    5, now() - interval '3 days 1 hour', 5, now() - interval '3 days' + interval '5 hours'),
-- 6: плановая, в работе (график 9)
(6, 'плановая', 'средний', 'в работе', 'Ежемесячное ТО конвейера', NULL,
    9, 5, 4, 9, 1,
    now() - interval '1 day', now() + interval '1 day', now() - interval '20 hours', NULL,
    NULL, NULL,
    5, now() - interval '3 days', 5, now() - interval '20 hours'),
-- 7: авария, в работе
(7, 'аварийная', 'критический', 'в работе', 'Утечка гидравлической жидкости на фрезерном станке', 'Утечка гидравлической жидкости',
    2, 4, 1, NULL, NULL,
    now() - interval '2 days', now() + interval '1 day', now() - interval '2 days', NULL,
    NULL, NULL,
    4, now() - interval '2 days 2 hours', 4, now() - interval '2 days'),
-- 8: авария, ожидает материалов (срок плана уже прошёл)
(8, 'аварийная', 'высокий', 'ожидает материалов', 'Отказ датчика температуры пресса', 'Отказ датчика температуры',
    4, 4, 2, NULL, NULL,
    now() - interval '4 days', now() - interval '3 days', now() - interval '4 days', NULL,
    NULL, NULL,
    4, now() - interval '4 days 1 hour', 4, now() - interval '3 days'),
-- 9: плановая, назначена, просрочена (график 4)
(9, 'плановая', 'средний', 'назначена', 'Ежемесячное ТО кран-балки', NULL,
    7, 5, 3, 4, 1,
    now() - interval '26 hours', now() - interval '22 hours', NULL, NULL,
    NULL, NULL,
    5, now() - interval '5 days', 5, now() - interval '1 day'),
-- 10: плановая, назначена на будущее (график 2)
(10, 'плановая', 'средний', 'назначена', 'Ежемесячное ТО сверлильного станка', NULL,
    3, 4, 1, 2, 1,
    now() + interval '10 days', now() + interval '10 days 4 hours', NULL, NULL,
    NULL, NULL,
    4, now() - interval '2 days', 4, now() - interval '1 day'),
-- 11: текущая, создана
(11, 'текущая', 'низкий', 'создана', 'Осмотр сварочного полуавтомата', NULL,
    8, 5, NULL, NULL, NULL,
    NULL, NULL, NULL, NULL,
    NULL, NULL,
    5, now() - interval '1 day', 5, now() - interval '1 day'),
-- 12: авария, создана
(12, 'аварийная', 'критический', 'создана', 'Остановка вентилятора вентиляционной установки', 'Остановка вентилятора',
    10, 5, NULL, NULL, NULL,
    NULL, NULL, NULL, NULL,
    NULL, NULL,
    5, now() - interval '2 hours', 5, now() - interval '2 hours'),
-- 13: текущая, отменена
(13, 'текущая', 'средний', 'отменена', 'Дополнительная регулировка шлифовального станка', NULL,
    5, 4, NULL, NULL, NULL,
    NULL, NULL, NULL, NULL,
    NULL, NULL,
    4, now() - interval '12 days', 4, now() - interval '11 days'),
-- 14: авария, закрыта (повторная причина: обрыв ремня)
(14, 'аварийная', 'высокий', 'закрыта', 'Обрыв приводного ремня сварочного полуавтомата', 'Обрыв приводного ремня',
    8, 5, 3, NULL, NULL,
    now() - interval '12 days', now() - interval '12 days' + interval '8 hours', now() - interval '12 days', now() - interval '12 days' + interval '7 hours',
    'Ремень заменён', 7.00,
    5, now() - interval '12 days 1 hour', 5, now() - interval '12 days' + interval '7 hours');


-- ---------------------------------------------------------------------
-- Списание материалов (unit_price = цена на момент списания)
-- ---------------------------------------------------------------------
INSERT INTO work_order_materials (work_order_id, material_id, quantity, unit_price, written_off_at, written_off_by) VALUES
(1,  5, 2,   1250.00, now() - interval '20 days',                          6),
(1,  1, 4,   350.00,  now() - interval '20 days',                          6),
(1,  3, 10,  95.50,   now() - interval '20 days',                          6),
(2,  2, 1,   420.00,  now() - interval '15 days' + interval '4 hours',     6),
(2,  3, 2,   95.50,   now() - interval '15 days' + interval '4 hours',     6),
(3,  7, 1,   980.00,  now() - interval '10 days' + interval '5 hours',     7),
(3,  4, 0.5, 180.00,  now() - interval '10 days' + interval '5 hours',     7),
(4,  3, 1.5, 95.50,   now() - interval '8 days'  + interval '2 hours',     6),
(4,  4, 1,   180.00,  now() - interval '8 days'  + interval '2 hours',     6),
(5,  1, 2,   350.00,  now() - interval '3 days'  + interval '3 hours',     8),
(7,  5, 1,   1250.00, now() - interval '1 day',                            6),
(14, 2, 1,   420.00,  now() - interval '12 days' + interval '4 hours',     8);


-- ---------------------------------------------------------------------
-- Включаем триггеры обратно и двигаем счётчики serial за явно заданные id
-- ---------------------------------------------------------------------
ALTER TABLE equipments           ENABLE TRIGGER USER;
ALTER TABLE work_orders          ENABLE TRIGGER USER;
ALTER TABLE maintenance_schedule ENABLE TRIGGER USER;
ALTER TABLE work_order_materials ENABLE TRIGGER USER;

SELECT setval(pg_get_serial_sequence('workshops',            'id'), (SELECT max(id) FROM workshops));
SELECT setval(pg_get_serial_sequence('crew',                 'id'), (SELECT max(id) FROM crew));
SELECT setval(pg_get_serial_sequence('users',                'id'), (SELECT max(id) FROM users));
SELECT setval(pg_get_serial_sequence('suppliers',            'id'), (SELECT max(id) FROM suppliers));
SELECT setval(pg_get_serial_sequence('manufacturers',        'id'), (SELECT max(id) FROM manufacturers));
SELECT setval(pg_get_serial_sequence('materials',            'id'), (SELECT max(id) FROM materials));
SELECT setval(pg_get_serial_sequence('maintenance_types',    'id'), (SELECT max(id) FROM maintenance_types));
SELECT setval(pg_get_serial_sequence('equipments',           'id'), (SELECT max(id) FROM equipments));
SELECT setval(pg_get_serial_sequence('maintenance_schedule', 'id'), (SELECT max(id) FROM maintenance_schedule));
SELECT setval(pg_get_serial_sequence('work_orders',          'id'), (SELECT max(id) FROM work_orders));

COMMIT;


-- ---------------------------------------------------------------------
-- ПРОВЕРКИ (раскомментируй по одной)
-- ---------------------------------------------------------------------
-- SELECT number, type, status, equipment_id FROM work_orders ORDER BY id;     -- Z-2026-0001 ... 0014
-- SELECT count(*) FROM equipments;                                            -- 10
-- SELECT * FROM equipment_status_history WHERE equipment_id = 2 ORDER BY started_at;
-- SELECT get_equipment_downtime_hours(2, current_date - 30, current_date);
-- SELECT * FROM workshop_report(1, current_date - 30, current_date);
-- SELECT next_maintenance_date(1, 1);
-- SELECT code, name, stock_qty, min_stock FROM materials WHERE stock_qty <= min_stock;   -- MAT-002, MAT-007
