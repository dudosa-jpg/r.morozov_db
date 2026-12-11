

-- Расширение для работы ограничения EXCLUDE USING gist по (bigint, tstzrange)
CREATE EXTENSION IF NOT EXISTS btree_gist;

-- Очистка объектов при повторном запуске скрипта на существующей базе
DROP VIEW IF EXISTS v_pc_revenue;
DROP VIEW IF EXISTS v_booking_details;

DROP TABLE IF EXISTS payment;
DROP TABLE IF EXISTS booking;
DROP TABLE IF EXISTS staff;
DROP TABLE IF EXISTS gaming_pc;
DROP TABLE IF EXISTS client;

DROP TYPE IF EXISTS payment_method_enum;
DROP TYPE IF EXISTS booking_status_enum;
DROP TYPE IF EXISTS staff_role_enum;
DROP TYPE IF EXISTS pc_class_enum;


-- 1. Пользовательские перечисления (ENUM)

CREATE TYPE pc_class_enum AS ENUM ('standard', 'pro', 'vip');
CREATE TYPE staff_role_enum AS ENUM ('admin', 'senior_admin', 'manager');
CREATE TYPE booking_status_enum AS ENUM ('booked', 'completed', 'cancelled');
CREATE TYPE payment_method_enum AS ENUM ('cash', 'card', 'sbp');


-- 2. Таблицы и декларативные ограничения (PK, UQ, CHECK, FK, EXCLUDE)
-- 2.1. Клиенты клуба (главная таблица №1)
CREATE TABLE client (
    client_id     bigint      GENERATED ALWAYS AS IDENTITY,
    first_name    text        NOT NULL,
    last_name     text        NOT NULL,
    phone         text        NOT NULL,
    email         text        NOT NULL,
    birth_date    date        NOT NULL,
    registered_at timestamptz NOT NULL DEFAULT now(),

    CONSTRAINT pk_client PRIMARY KEY (client_id),
    CONSTRAINT uq_client_phone UNIQUE (phone),
    CONSTRAINT uq_client_email UNIQUE (email),
    CONSTRAINT ck_client_first_name
        CHECK (char_length(btrim(first_name)) BETWEEN 1 AND 50),
    CONSTRAINT ck_client_last_name
        CHECK (char_length(btrim(last_name)) BETWEEN 1 AND 50),
    CONSTRAINT ck_client_phone
        CHECK (phone ~ '^\+7[0-9]{10}$'),
    CONSTRAINT ck_client_email
        CHECK (email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
    CONSTRAINT ck_client_birth_date
        CHECK (
            birth_date <= (CURRENT_DATE - INTERVAL '12 years')::date
            AND birth_date >= DATE '1920-01-01'
        )
);

-- 2.2. Игровые компьютеры (главная таблица №2)
CREATE TABLE gaming_pc (
    gaming_pc_id bigint        GENERATED ALWAYS AS IDENTITY,
    pc_code      text          NOT NULL,
    pc_class     pc_class_enum NOT NULL,
    gpu_model    text          NOT NULL,
    ram_gb       smallint      NOT NULL,
    hourly_rate  numeric(10,2) NOT NULL,
    is_active    boolean       NOT NULL DEFAULT true,

    CONSTRAINT pk_gaming_pc PRIMARY KEY (gaming_pc_id),
    CONSTRAINT uq_gaming_pc_code UNIQUE (pc_code),
    CONSTRAINT ck_gaming_pc_code
        CHECK (pc_code ~ '^(STD|PRO|VIP)-[0-9]{2}$'),
    CONSTRAINT ck_gaming_pc_gpu_model
        CHECK (char_length(btrim(gpu_model)) BETWEEN 2 AND 60),
    CONSTRAINT ck_gaming_pc_ram_gb
        CHECK (ram_gb IN (16, 32, 64)),
    CONSTRAINT ck_gaming_pc_hourly_rate
        CHECK (hourly_rate > 0)
);

-- 2.3. Персонал / администраторы клуба (объектная таблица №3)
CREATE TABLE staff (
    staff_id   bigint          GENERATED ALWAYS AS IDENTITY,
    first_name text            NOT NULL,
    last_name  text            NOT NULL,
    role       staff_role_enum NOT NULL DEFAULT 'admin',
    phone      text            NOT NULL,
    hired_at   date            NOT NULL,
    is_active  boolean         NOT NULL DEFAULT true,

    CONSTRAINT pk_staff PRIMARY KEY (staff_id),
    CONSTRAINT uq_staff_phone UNIQUE (phone),
    CONSTRAINT ck_staff_first_name
        CHECK (char_length(btrim(first_name)) BETWEEN 1 AND 50),
    CONSTRAINT ck_staff_last_name
        CHECK (char_length(btrim(last_name)) BETWEEN 1 AND 50),
    CONSTRAINT ck_staff_phone
        CHECK (phone ~ '^\+7[0-9]{10}$'),
    CONSTRAINT ck_staff_hired_at
        CHECK (hired_at <= CURRENT_DATE AND hired_at >= DATE '2015-01-01')
);

-- 2.4. Журнал бронирований (таблица-связка M:N между client и gaming_pc + N:1 к staff)
CREATE TABLE booking (
    booking_id   bigint              GENERATED ALWAYS AS IDENTITY,
    client_id    bigint              NOT NULL,
    gaming_pc_id bigint              NOT NULL,
    staff_id     bigint              NOT NULL,
    period       tstzrange           NOT NULL,
    status       booking_status_enum NOT NULL DEFAULT 'booked',
    total_cost   numeric(10,2)       NOT NULL,

    CONSTRAINT pk_booking PRIMARY KEY (booking_id),
    CONSTRAINT fk_booking_client
        FOREIGN KEY (client_id) REFERENCES client (client_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_booking_gaming_pc
        FOREIGN KEY (gaming_pc_id) REFERENCES gaming_pc (gaming_pc_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_booking_staff
        FOREIGN KEY (staff_id) REFERENCES staff (staff_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_booking_period
        CHECK (
            NOT isempty(period)
            AND lower(period) IS NOT NULL
            AND upper(period) IS NOT NULL
            AND lower_inc(period)
            AND NOT upper_inc(period)
        ),
    CONSTRAINT ck_booking_total_cost
        CHECK (total_cost >= 0),
    -- Запрет пересечения активных (неотменённых) броней на одном ПК
    CONSTRAINT ex_booking_no_overlap
        EXCLUDE USING gist (
            gaming_pc_id WITH =,
            period WITH &&
        ) WHERE (status <> 'cancelled')
);

-- 2.5. Журнал оплат (N:1 к booking; допускает частичные и повторные платежи)
CREATE TABLE payment (
    payment_id   bigint              GENERATED ALWAYS AS IDENTITY,
    booking_id   bigint              NOT NULL,
    amount       numeric(10,2)       NOT NULL,
    method       payment_method_enum NOT NULL,
    paid_at      timestamptz         NOT NULL DEFAULT now(),
    receipt_note text,

    CONSTRAINT pk_payment PRIMARY KEY (payment_id),
    CONSTRAINT fk_payment_booking
        FOREIGN KEY (booking_id) REFERENCES booking (booking_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_payment_amount
        CHECK (amount > 0),
    CONSTRAINT ck_payment_receipt_note
        CHECK (
            receipt_note IS NULL
            OR char_length(btrim(receipt_note)) BETWEEN 1 AND 120
        )
);


-- 3. Пользовательские индексы 
-- Внешние ключи таблицы booking (ускорение JOIN в запросах №5–№9)
CREATE INDEX ix_booking_client_id
    ON booking (client_id);

CREATE INDEX ix_booking_gaming_pc_id
    ON booking (gaming_pc_id);

CREATE INDEX ix_booking_staff_id
    ON booking (staff_id);

-- Составной индекс для фильтрации и сортировки активных ПК по классу (запрос №1)
CREATE INDEX ix_gaming_pc_active_class
    ON gaming_pc (is_active, pc_class);

-- Частичный составной индекс для подбора исправных ПК по классу и цене
CREATE INDEX ix_gaming_pc_active_class_rate
    ON gaming_pc (pc_class, hourly_rate)
    WHERE is_active = true;

-- Внешний ключ, способ оплаты и хронологический поиск в таблице payment
CREATE INDEX ix_payment_booking_id
    ON payment (booking_id);

-- Индекс для фильтрации, сортировки и группировки по способу оплаты (запрос №3)
CREATE INDEX ix_payment_method
    ON payment (method);

CREATE INDEX ix_payment_paid_at
    ON payment (paid_at);

-- 4. Представления (VIEW)

-- 4.1. Детализированный журнал бронирований для администраторов
CREATE VIEW v_booking_details AS
SELECT b.booking_id,
       c.first_name || ' ' || c.last_name AS client_name,
       p.pc_code,
       p.pc_class,
       s.first_name || ' ' || s.last_name AS staff_name,
       b.period,
       b.status,
       b.total_cost
FROM booking AS b
JOIN client    AS c ON c.client_id    = b.client_id
JOIN gaming_pc AS p ON p.gaming_pc_id = b.gaming_pc_id
JOIN staff     AS s ON s.staff_id     = b.staff_id;

-- 4.2. Сводная выручка и число завершённых сессий по каждому ПК
CREATE VIEW v_pc_revenue AS
SELECT p.gaming_pc_id,
       p.pc_code,
       p.pc_class,
       COUNT(DISTINCT b.booking_id) FILTER (WHERE b.status = 'completed') AS completed_sessions,
       COALESCE(SUM(pay.amount), 0.00)                                    AS total_revenue
FROM gaming_pc AS p
LEFT JOIN booking AS b   ON b.gaming_pc_id = p.gaming_pc_id
LEFT JOIN payment AS pay ON pay.booking_id = b.booking_id
GROUP BY p.gaming_pc_id, p.pc_code, p.pc_class;
