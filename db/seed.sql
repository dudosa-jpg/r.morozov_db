

BEGIN;

-- 1. Клиенты (client) — 15 записей

INSERT INTO client (first_name, last_name, phone, email, birth_date, registered_at) VALUES
    ('Ivan',    'Petrov',    '+79160000001', 'ivan.petrov@example.com',    '1998-03-14', '2026-08-10 12:15:00+03'), -- 1
    ('Anna',    'Smirnova',  '+79160000002', 'anna.smirnova@example.com',  '2001-07-22', '2026-08-18 15:40:00+03'), -- 2
    ('Dmitry',  'Volkov',    '+79160000003', 'dmitry.volkov@example.com',  '1995-11-05', '2026-09-02 18:05:00+03'), -- 3
    ('Elena',   'Sokolova',  '+79160000004', 'elena.sokolova@example.com', '2003-01-30', '2026-09-12 11:20:00+03'), -- 4
    ('Maxim',   'Morozov',   '+79160000005', 'maxim.morozov@example.com',  '1999-09-19', '2026-09-25 19:50:00+03'), -- 5
    ('Ivan',    'Kuznetsov', '+79160000006', 'ivan.kuznetsov@example.com', '2000-04-08', '2026-10-01 10:05:00+03'), -- 6 (повтор имени)
    ('Olga',    'Popova',    '+79160000007', 'olga.popova@example.com',    '1997-12-11', '2026-10-03 14:30:00+03'), -- 7
    ('Artem',   'Lebedev',   '+79160000008', 'artem.lebedev@example.com',  '2004-06-27', '2026-10-05 16:45:00+03'), -- 8
    ('Nikita',  'Kozlov',    '+79160000009', 'nikita.kozlov@example.com',  '2014-05-15', '2026-10-07 13:10:00+03'), -- 9 (граница 12 лет)
    ('Maria',   'Novikova',  '+79160000010', 'maria.novikova@example.com', '1996-02-17', '2026-10-09 20:00:00+03'), -- 10
    ('Sergey',  'Fedorov',   '+79160000011', 'sergey.fedorov@example.com', '1992-08-03', '2026-10-12 17:25:00+03'), -- 11
    ('Daria',   'Orlova',    '+79160000012', 'daria.orlova@example.com',   '2002-10-29', '2026-10-14 12:00:00+03'), -- 12
    ('Kirill',  'Egorov',    '+79160000013', 'kirill.egorov@example.com',  '2005-05-19', '2026-10-18 19:15:00+03'), -- 13 (без броней)
    ('Alina',   'Pavlovskaya','+79160000014','alina.pavlova@example.com',  '1994-09-09', '2026-10-21 11:50:00+03'), -- 14 (без броней)
    ('Roman',   'Belov',     '+79160000015', 'roman.belov@example.com',    '1989-01-25', '2026-10-25 21:05:00+03'); -- 15 (без броней)


-- 2. Игровые компьютеры (gaming_pc) — 15 записей

INSERT INTO gaming_pc (pc_code, pc_class, gpu_model, ram_gb, hourly_rate, is_active) VALUES
    ('STD-01', 'standard', 'NVIDIA GeForce RTX 3060',    16, 150.00, true),  -- 1
    ('STD-02', 'standard', 'NVIDIA GeForce RTX 3060',    16, 150.00, true),  -- 2
    ('STD-03', 'standard', 'NVIDIA GeForce RTX 3060 Ti', 16, 170.00, true),  -- 3
    ('STD-04', 'standard', 'NVIDIA GeForce RTX 4060',    16, 180.00, true),  -- 4
    ('STD-05', 'standard', 'NVIDIA GeForce RTX 3060',    16, 150.00, false), -- 5 (в ремонте)
    ('PRO-01', 'pro',      'NVIDIA GeForce RTX 4060 Ti', 32, 250.00, true),  -- 6
    ('PRO-02', 'pro',      'NVIDIA GeForce RTX 4070',    32, 280.00, true),  -- 7
    ('PRO-03', 'pro',      'NVIDIA GeForce RTX 4070',    32, 280.00, true),  -- 8
    ('PRO-04', 'pro',      'NVIDIA GeForce RTX 4070 Ti', 32, 320.00, true),  -- 9
    ('PRO-05', 'pro',      'NVIDIA GeForce RTX 4070 Ti', 32, 320.00, true),  -- 10
    ('VIP-01', 'vip',      'NVIDIA GeForce RTX 4080',    64, 450.00, true),  -- 11
    ('VIP-02', 'vip',      'NVIDIA GeForce RTX 4080',    64, 450.00, true),  -- 12
    ('VIP-03', 'vip',      'NVIDIA GeForce RTX 4090',    64, 500.00, true),  -- 13
    ('VIP-04', 'vip',      'NVIDIA GeForce RTX 4090',    64, 550.00, true),  -- 14 (макс. тариф и RAM)
    ('VIP-05', 'vip',      'NVIDIA GeForce RTX 4080',    64, 450.00, false); -- 15 (в ремонте)


-- 3. Персонал (staff) — 10 записей

INSERT INTO staff (first_name, last_name, role, phone, hired_at, is_active) VALUES
    ('Alexey',  'Gromov',    'manager',      '+79260000101', '2022-03-01', true),  -- 1
    ('Natalia', 'Sidorova',  'senior_admin', '+79260000102', '2023-05-15', true),  -- 2
    ('Pavel',   'Tarasov',   'senior_admin', '+79260000103', '2023-11-10', true),  -- 3
    ('Victor',  'Zaitsev',   'admin',        '+79260000104', '2024-02-20', true),  -- 4
    ('Irina',   'Karpova',   'admin',        '+79260000105', '2024-06-05', true),  -- 5
    ('Andrey',  'Melnikov',  'admin',        '+79260000106', '2025-01-12', true),  -- 6
    ('Svetlana','Frolova',   'admin',        '+79260000107', '2025-04-18', true),  -- 7
    ('Denis',   'Kiselev',   'admin',        '+79260000108', '2025-09-01', true),  -- 8
    ('Oleg',    'Makarov',   'admin',        '+79260000109', '2023-01-20', false), -- 9 (неактивен)
    ('Yulia',   'Vlasova',   'admin',        '+79260000110', '2024-08-14', false); -- 10 (неактивен)


-- 4. Журнал бронирований (booking) — 15 записей


INSERT INTO booking (client_id, gaming_pc_id, staff_id, period, status, total_cost) VALUES
    -- 1: Ivan Petrov, VIP-01, 2ч (450*2 = 900) — стыкуется с бронью 2
    (1,  11, 2, tstzrange('2026-10-05 14:00:00+03', '2026-10-05 16:00:00+03', '[)'), 'completed', 900.00),
    -- 2: Anna Smirnova, VIP-01, 2ч (450*2 = 900) — сразу после брони 1
    (2,  11, 2, tstzrange('2026-10-05 16:00:00+03', '2026-10-05 18:00:00+03', '[)'), 'completed', 900.00),
    -- 3: Ivan Petrov, VIP-03, 3ч (500*3 = 1500) — постоянный клиент (2-й визит, >1000)
    (1,  13, 3, tstzrange('2026-10-06 18:00:00+03', '2026-10-06 21:00:00+03', '[)'), 'completed', 1500.00),
    -- 4: Dmitry Volkov, PRO-02, 4ч (280*4 = 1120) — оплачена 2 частями (сплит-платёж)
    (3,   7, 4, tstzrange('2026-10-06 19:00:00+03', '2026-10-06 23:00:00+03', '[)'), 'completed', 1120.00),
    -- 5: Dmitry Volkov, PRO-04, 2ч (320*2 = 640) — постоянный клиент (2-й визит, >1000)
    (3,   9, 4, tstzrange('2026-10-07 15:00:00+03', '2026-10-07 17:00:00+03', '[)'), 'completed', 640.00),
    -- 6: Elena Sokolova, STD-01, 3ч (150*3 = 450)
    (4,   1, 5, tstzrange('2026-10-07 17:00:00+03', '2026-10-07 20:00:00+03', '[)'), 'completed', 450.00),
    -- 7: Maxim Morozov, VIP-04, 3ч (550*3 = 1650)
    (5,  14, 3, tstzrange('2026-10-08 20:00:00+03', '2026-10-08 23:00:00+03', '[)'), 'completed', 1650.00),
    -- 8: Anna Smirnova, PRO-01, 2ч (250*2 = 500) — постоянный клиент (2-й визит, >1000)
    (2,   6, 5, tstzrange('2026-10-08 14:00:00+03', '2026-10-08 16:00:00+03', '[)'), 'completed', 500.00),
    -- 9: Ivan Kuznetsov, STD-03, 2ч (170*2 = 340)
    (6,   3, 6, tstzrange('2026-10-09 12:00:00+03', '2026-10-09 14:00:00+03', '[)'), 'completed', 340.00),
    -- 10: Olga Popova, PRO-03, 3ч (280*3 = 840)
    (7,   8, 6, tstzrange('2026-10-09 16:00:00+03', '2026-10-09 19:00:00+03', '[)'), 'completed', 840.00),
    -- 11: Artem Lebedev, VIP-01, 2ч — пересекается с тестовым окном 2026-10-10 15:00..17:00
    (8,  11, 2, tstzrange('2026-10-10 14:30:00+03', '2026-10-10 16:30:00+03', '[)'), 'booked',    900.00),
    -- 12: Nikita Kozlov (12 лет), STD-02, 2ч — пересекается с окном 2026-10-10 15:00..17:00
    (9,   2, 7, tstzrange('2026-10-10 16:00:00+03', '2026-10-10 18:00:00+03', '[)'), 'booked',    300.00),
    -- 13: Maria Novikova, VIP-01 — ОТМЕНЕНА на то же время, что и бронь 1 (total_cost = 0.00)
    (10, 11, 4, tstzrange('2026-10-05 14:30:00+03', '2026-10-05 15:30:00+03', '[)'), 'cancelled', 0.00),
    -- 14: Sergey Fedorov, PRO-05 — ОТМЕНЕНА (total_cost = 0.00)
    (11, 10, 8, tstzrange('2026-10-10 15:00:00+03', '2026-10-10 17:00:00+03', '[)'), 'cancelled', 0.00),
    -- 15: Daria Orlova, VIP-02, 2ч (450*2 = 900) — завершена и оплачена
    (12, 12, 1, tstzrange('2026-10-11 18:00:00+03', '2026-10-11 20:00:00+03', '[)'), 'completed', 900.00);


-- 5. Журнал оплат (payment) — 12 записей

INSERT INTO payment (booking_id, amount, method, paid_at, receipt_note) VALUES
    (1,  900.00, 'card', '2026-10-05 13:55:00+03', 'Terminal #1'),
    (2,  900.00, 'sbp',  '2026-10-05 15:58:00+03', NULL),
    (3, 1500.00, 'card', '2026-10-06 17:52:00+03', 'VIP booth prepayment'),
    (4,  500.00, 'cash', '2026-10-06 18:55:00+03', 'Part 1 of 2 (cash)'),
    (4,  620.00, 'sbp',  '2026-10-06 18:57:00+03', 'Part 2 of 2 (QR)'),
    (5,  640.00, 'card', '2026-10-07 14:56:00+03', NULL),
    (6,  450.00, 'cash', '2026-10-07 16:59:00+03', 'Cash desk #2'),
    (7, 1650.00, 'sbp',  '2026-10-08 19:50:00+03', 'VIP-04 night pass'),
    (8,  500.00, 'card', '2026-10-08 13:57:00+03', NULL),
    (9,  340.00, 'cash', '2026-10-09 11:58:00+03', NULL),
    (10, 840.00, 'sbp',  '2026-10-09 15:55:00+03', 'QR payment'),
    (15, 900.00, 'card', '2026-10-11 17:54:00+03', 'Terminal #1');

COMMIT;

-- Обновление статистики планировщика PostgreSQL по таблицам и индексам из schema.sql
ANALYZE client;
ANALYZE gaming_pc;
ANALYZE staff;
ANALYZE booking;
ANALYZE payment;


