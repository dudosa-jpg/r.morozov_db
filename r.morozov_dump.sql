--
-- PostgreSQL database dump
--

\restrict WaQrCT1lX8PO1L54uVf3EiaWOgVL9jexqqFlm6HxHz6pmxWXIkfOYc2aL0SF580

-- Dumped from database version 18.6 (Homebrew)
-- Dumped by pg_dump version 18.6 (Homebrew)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

DROP DATABASE IF EXISTS "r.morozov";
--
-- Name: r.morozov; Type: DATABASE; Schema: -; Owner: -
--

CREATE DATABASE "r.morozov" WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'en_US.UTF-8';


\unrestrict WaQrCT1lX8PO1L54uVf3EiaWOgVL9jexqqFlm6HxHz6pmxWXIkfOYc2aL0SF580
\connect "r.morozov"
\restrict WaQrCT1lX8PO1L54uVf3EiaWOgVL9jexqqFlm6HxHz6pmxWXIkfOYc2aL0SF580

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: btree_gist; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;


--
-- Name: EXTENSION btree_gist; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION btree_gist IS 'support for indexing common datatypes in GiST';


--
-- Name: booking_status_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.booking_status_enum AS ENUM (
    'booked',
    'completed',
    'cancelled'
);


--
-- Name: payment_method_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.payment_method_enum AS ENUM (
    'cash',
    'card',
    'sbp'
);


--
-- Name: pc_class_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.pc_class_enum AS ENUM (
    'standard',
    'pro',
    'vip'
);


--
-- Name: staff_role_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.staff_role_enum AS ENUM (
    'admin',
    'senior_admin',
    'manager'
);


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: booking; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.booking (
    booking_id bigint NOT NULL,
    client_id bigint NOT NULL,
    gaming_pc_id bigint NOT NULL,
    staff_id bigint NOT NULL,
    period tstzrange NOT NULL,
    status public.booking_status_enum DEFAULT 'booked'::public.booking_status_enum NOT NULL,
    total_cost numeric(10,2) NOT NULL,
    CONSTRAINT ck_booking_period CHECK (((NOT isempty(period)) AND (lower(period) IS NOT NULL) AND (upper(period) IS NOT NULL) AND lower_inc(period) AND (NOT upper_inc(period)))),
    CONSTRAINT ck_booking_total_cost CHECK ((total_cost >= (0)::numeric))
);


--
-- Name: booking_booking_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.booking ALTER COLUMN booking_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.booking_booking_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: client; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.client (
    client_id bigint NOT NULL,
    first_name text NOT NULL,
    last_name text NOT NULL,
    phone text NOT NULL,
    email text NOT NULL,
    birth_date date NOT NULL,
    registered_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_client_birth_date CHECK (((birth_date <= ((CURRENT_DATE - '12 years'::interval))::date) AND (birth_date >= '1920-01-01'::date))),
    CONSTRAINT ck_client_email CHECK ((email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'::text)),
    CONSTRAINT ck_client_first_name CHECK (((char_length(btrim(first_name)) >= 1) AND (char_length(btrim(first_name)) <= 50))),
    CONSTRAINT ck_client_last_name CHECK (((char_length(btrim(last_name)) >= 1) AND (char_length(btrim(last_name)) <= 50))),
    CONSTRAINT ck_client_phone CHECK ((phone ~ '^\+7[0-9]{10}$'::text))
);


--
-- Name: client_client_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.client ALTER COLUMN client_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.client_client_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: gaming_pc; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.gaming_pc (
    gaming_pc_id bigint NOT NULL,
    pc_code text NOT NULL,
    pc_class public.pc_class_enum NOT NULL,
    gpu_model text NOT NULL,
    ram_gb smallint NOT NULL,
    hourly_rate numeric(10,2) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_gaming_pc_code CHECK ((pc_code ~ '^(STD|PRO|VIP)-[0-9]{2}$'::text)),
    CONSTRAINT ck_gaming_pc_gpu_model CHECK (((char_length(btrim(gpu_model)) >= 2) AND (char_length(btrim(gpu_model)) <= 60))),
    CONSTRAINT ck_gaming_pc_hourly_rate CHECK ((hourly_rate > (0)::numeric)),
    CONSTRAINT ck_gaming_pc_ram_gb CHECK ((ram_gb = ANY (ARRAY[16, 32, 64])))
);


--
-- Name: gaming_pc_gaming_pc_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.gaming_pc ALTER COLUMN gaming_pc_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.gaming_pc_gaming_pc_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: staff; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.staff (
    staff_id bigint NOT NULL,
    first_name text NOT NULL,
    last_name text NOT NULL,
    role public.staff_role_enum DEFAULT 'admin'::public.staff_role_enum NOT NULL,
    phone text NOT NULL,
    hired_at date NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_staff_first_name CHECK (((char_length(btrim(first_name)) >= 1) AND (char_length(btrim(first_name)) <= 50))),
    CONSTRAINT ck_staff_hired_at CHECK (((hired_at <= CURRENT_DATE) AND (hired_at >= '2015-01-01'::date))),
    CONSTRAINT ck_staff_last_name CHECK (((char_length(btrim(last_name)) >= 1) AND (char_length(btrim(last_name)) <= 50))),
    CONSTRAINT ck_staff_phone CHECK ((phone ~ '^\+7[0-9]{10}$'::text))
);


--
-- Name: mv_booking_details; Type: MATERIALIZED VIEW; Schema: public; Owner: -
--

CREATE MATERIALIZED VIEW public.mv_booking_details AS
 SELECT b.booking_id,
    ((c.first_name || ' '::text) || c.last_name) AS client_name,
    p.pc_code,
    p.pc_class,
    ((s.first_name || ' '::text) || s.last_name) AS staff_name,
    b.period,
    b.status,
    b.total_cost
   FROM (((public.booking b
     JOIN public.client c ON ((c.client_id = b.client_id)))
     JOIN public.gaming_pc p ON ((p.gaming_pc_id = b.gaming_pc_id)))
     JOIN public.staff s ON ((s.staff_id = b.staff_id)))
  WITH NO DATA;


--
-- Name: payment; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payment (
    payment_id bigint NOT NULL,
    booking_id bigint NOT NULL,
    amount numeric(10,2) NOT NULL,
    method public.payment_method_enum NOT NULL,
    paid_at timestamp with time zone DEFAULT now() NOT NULL,
    receipt_note text,
    CONSTRAINT ck_payment_amount CHECK ((amount > (0)::numeric)),
    CONSTRAINT ck_payment_receipt_note CHECK (((receipt_note IS NULL) OR ((char_length(btrim(receipt_note)) >= 1) AND (char_length(btrim(receipt_note)) <= 120))))
);


--
-- Name: mv_pc_revenue; Type: MATERIALIZED VIEW; Schema: public; Owner: -
--

CREATE MATERIALIZED VIEW public.mv_pc_revenue AS
 SELECT p.gaming_pc_id,
    p.pc_code,
    p.pc_class,
    count(DISTINCT b.booking_id) FILTER (WHERE (b.status = 'completed'::public.booking_status_enum)) AS completed_sessions,
    COALESCE(sum(pay.amount), 0.00) AS total_revenue
   FROM ((public.gaming_pc p
     LEFT JOIN public.booking b ON ((b.gaming_pc_id = p.gaming_pc_id)))
     LEFT JOIN public.payment pay ON ((pay.booking_id = b.booking_id)))
  GROUP BY p.gaming_pc_id, p.pc_code, p.pc_class
  WITH NO DATA;


--
-- Name: payment_payment_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.payment ALTER COLUMN payment_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.payment_payment_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: staff_staff_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.staff ALTER COLUMN staff_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.staff_staff_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: v_booking_details; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_booking_details AS
 SELECT b.booking_id,
    ((c.first_name || ' '::text) || c.last_name) AS client_name,
    p.pc_code,
    p.pc_class,
    ((s.first_name || ' '::text) || s.last_name) AS staff_name,
    b.period,
    b.status,
    b.total_cost
   FROM (((public.booking b
     JOIN public.client c ON ((c.client_id = b.client_id)))
     JOIN public.gaming_pc p ON ((p.gaming_pc_id = b.gaming_pc_id)))
     JOIN public.staff s ON ((s.staff_id = b.staff_id)));


--
-- Name: v_pc_revenue; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_pc_revenue AS
 SELECT p.gaming_pc_id,
    p.pc_code,
    p.pc_class,
    count(DISTINCT b.booking_id) FILTER (WHERE (b.status = 'completed'::public.booking_status_enum)) AS completed_sessions,
    COALESCE(sum(pay.amount), 0.00) AS total_revenue
   FROM ((public.gaming_pc p
     LEFT JOIN public.booking b ON ((b.gaming_pc_id = p.gaming_pc_id)))
     LEFT JOIN public.payment pay ON ((pay.booking_id = b.booking_id)))
  GROUP BY p.gaming_pc_id, p.pc_code, p.pc_class;


--
-- Data for Name: booking; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.booking (booking_id, client_id, gaming_pc_id, staff_id, period, status, total_cost) FROM stdin;
1	1	11	2	["2026-10-05 14:00:00+03","2026-10-05 16:00:00+03")	completed	900.00
2	2	11	2	["2026-10-05 16:00:00+03","2026-10-05 18:00:00+03")	completed	900.00
3	1	13	3	["2026-10-06 18:00:00+03","2026-10-06 21:00:00+03")	completed	1500.00
4	3	7	4	["2026-10-06 19:00:00+03","2026-10-06 23:00:00+03")	completed	1120.00
5	3	9	4	["2026-10-07 15:00:00+03","2026-10-07 17:00:00+03")	completed	640.00
6	4	1	5	["2026-10-07 17:00:00+03","2026-10-07 20:00:00+03")	completed	450.00
7	5	14	3	["2026-10-08 20:00:00+03","2026-10-08 23:00:00+03")	completed	1650.00
8	2	6	5	["2026-10-08 14:00:00+03","2026-10-08 16:00:00+03")	completed	500.00
9	6	3	6	["2026-10-09 12:00:00+03","2026-10-09 14:00:00+03")	completed	340.00
10	7	8	6	["2026-10-09 16:00:00+03","2026-10-09 19:00:00+03")	completed	840.00
11	8	11	2	["2026-10-10 14:30:00+03","2026-10-10 16:30:00+03")	booked	900.00
12	9	2	7	["2026-10-10 16:00:00+03","2026-10-10 18:00:00+03")	booked	300.00
13	10	11	4	["2026-10-05 14:30:00+03","2026-10-05 15:30:00+03")	cancelled	0.00
14	11	10	8	["2026-10-10 15:00:00+03","2026-10-10 17:00:00+03")	cancelled	0.00
15	12	12	1	["2026-10-11 18:00:00+03","2026-10-11 20:00:00+03")	completed	900.00
\.


--
-- Data for Name: client; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.client (client_id, first_name, last_name, phone, email, birth_date, registered_at) FROM stdin;
1	Ivan	Petrov	+79160000001	ivan.petrov@example.com	1998-03-14	2026-08-10 12:15:00+03
2	Anna	Smirnova	+79160000002	anna.smirnova@example.com	2001-07-22	2026-08-18 15:40:00+03
3	Dmitry	Volkov	+79160000003	dmitry.volkov@example.com	1995-11-05	2026-09-02 18:05:00+03
4	Elena	Sokolova	+79160000004	elena.sokolova@example.com	2003-01-30	2026-09-12 11:20:00+03
5	Maxim	Morozov	+79160000005	maxim.morozov@example.com	1999-09-19	2026-09-25 19:50:00+03
6	Ivan	Kuznetsov	+79160000006	ivan.kuznetsov@example.com	2000-04-08	2026-10-01 10:05:00+03
7	Olga	Popova	+79160000007	olga.popova@example.com	1997-12-11	2026-10-03 14:30:00+03
8	Artem	Lebedev	+79160000008	artem.lebedev@example.com	2004-06-27	2026-10-05 16:45:00+03
9	Nikita	Kozlov	+79160000009	nikita.kozlov@example.com	2014-05-15	2026-10-07 13:10:00+03
10	Maria	Novikova	+79160000010	maria.novikova@example.com	1996-02-17	2026-10-09 20:00:00+03
11	Sergey	Fedorov	+79160000011	sergey.fedorov@example.com	1992-08-03	2026-10-12 17:25:00+03
12	Daria	Orlova	+79160000012	daria.orlova@example.com	2002-10-29	2026-10-14 12:00:00+03
13	Kirill	Egorov	+79160000013	kirill.egorov@example.com	2005-05-19	2026-10-18 19:15:00+03
14	Alina	Pavlovskaya	+79160000014	alina.pavlova@example.com	1994-09-09	2026-10-21 11:50:00+03
15	Roman	Belov	+79160000015	roman.belov@example.com	1989-01-25	2026-10-25 21:05:00+03
\.


--
-- Data for Name: gaming_pc; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.gaming_pc (gaming_pc_id, pc_code, pc_class, gpu_model, ram_gb, hourly_rate, is_active) FROM stdin;
1	STD-01	standard	NVIDIA GeForce RTX 3060	16	150.00	t
2	STD-02	standard	NVIDIA GeForce RTX 3060	16	150.00	t
3	STD-03	standard	NVIDIA GeForce RTX 3060 Ti	16	170.00	t
4	STD-04	standard	NVIDIA GeForce RTX 4060	16	180.00	t
5	STD-05	standard	NVIDIA GeForce RTX 3060	16	150.00	f
6	PRO-01	pro	NVIDIA GeForce RTX 4060 Ti	32	250.00	t
7	PRO-02	pro	NVIDIA GeForce RTX 4070	32	280.00	t
8	PRO-03	pro	NVIDIA GeForce RTX 4070	32	280.00	t
9	PRO-04	pro	NVIDIA GeForce RTX 4070 Ti	32	320.00	t
10	PRO-05	pro	NVIDIA GeForce RTX 4070 Ti	32	320.00	t
11	VIP-01	vip	NVIDIA GeForce RTX 4080	64	450.00	t
12	VIP-02	vip	NVIDIA GeForce RTX 4080	64	450.00	t
13	VIP-03	vip	NVIDIA GeForce RTX 4090	64	500.00	t
14	VIP-04	vip	NVIDIA GeForce RTX 4090	64	550.00	t
15	VIP-05	vip	NVIDIA GeForce RTX 4080	64	450.00	f
\.


--
-- Data for Name: payment; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.payment (payment_id, booking_id, amount, method, paid_at, receipt_note) FROM stdin;
1	1	900.00	card	2026-10-05 13:55:00+03	Terminal #1
2	2	900.00	sbp	2026-10-05 15:58:00+03	\N
3	3	1500.00	card	2026-10-06 17:52:00+03	VIP booth prepayment
4	4	500.00	cash	2026-10-06 18:55:00+03	Part 1 of 2 (cash)
5	4	620.00	sbp	2026-10-06 18:57:00+03	Part 2 of 2 (QR)
6	5	640.00	card	2026-10-07 14:56:00+03	\N
7	6	450.00	cash	2026-10-07 16:59:00+03	Cash desk #2
8	7	1650.00	sbp	2026-10-08 19:50:00+03	VIP-04 night pass
9	8	500.00	card	2026-10-08 13:57:00+03	\N
10	9	340.00	cash	2026-10-09 11:58:00+03	\N
11	10	840.00	sbp	2026-10-09 15:55:00+03	QR payment
12	15	900.00	card	2026-10-11 17:54:00+03	Terminal #1
\.


--
-- Data for Name: staff; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.staff (staff_id, first_name, last_name, role, phone, hired_at, is_active) FROM stdin;
1	Alexey	Gromov	manager	+79260000101	2022-03-01	t
2	Natalia	Sidorova	senior_admin	+79260000102	2023-05-15	t
3	Pavel	Tarasov	senior_admin	+79260000103	2023-11-10	t
4	Victor	Zaitsev	admin	+79260000104	2024-02-20	t
5	Irina	Karpova	admin	+79260000105	2024-06-05	t
6	Andrey	Melnikov	admin	+79260000106	2025-01-12	t
7	Svetlana	Frolova	admin	+79260000107	2025-04-18	t
8	Denis	Kiselev	admin	+79260000108	2025-09-01	t
9	Oleg	Makarov	admin	+79260000109	2023-01-20	f
10	Yulia	Vlasova	admin	+79260000110	2024-08-14	f
\.


--
-- Name: booking_booking_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.booking_booking_id_seq', 15, true);


--
-- Name: client_client_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.client_client_id_seq', 15, true);


--
-- Name: gaming_pc_gaming_pc_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.gaming_pc_gaming_pc_id_seq', 15, true);


--
-- Name: payment_payment_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.payment_payment_id_seq', 12, true);


--
-- Name: staff_staff_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.staff_staff_id_seq', 10, true);


--
-- Name: booking ex_booking_no_overlap; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking
    ADD CONSTRAINT ex_booking_no_overlap EXCLUDE USING gist (gaming_pc_id WITH =, period WITH &&) WHERE ((status <> 'cancelled'::public.booking_status_enum));


--
-- Name: booking pk_booking; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking
    ADD CONSTRAINT pk_booking PRIMARY KEY (booking_id);


--
-- Name: client pk_client; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.client
    ADD CONSTRAINT pk_client PRIMARY KEY (client_id);


--
-- Name: gaming_pc pk_gaming_pc; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gaming_pc
    ADD CONSTRAINT pk_gaming_pc PRIMARY KEY (gaming_pc_id);


--
-- Name: payment pk_payment; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment
    ADD CONSTRAINT pk_payment PRIMARY KEY (payment_id);


--
-- Name: staff pk_staff; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff
    ADD CONSTRAINT pk_staff PRIMARY KEY (staff_id);


--
-- Name: client uq_client_email; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.client
    ADD CONSTRAINT uq_client_email UNIQUE (email);


--
-- Name: client uq_client_phone; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.client
    ADD CONSTRAINT uq_client_phone UNIQUE (phone);


--
-- Name: gaming_pc uq_gaming_pc_code; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gaming_pc
    ADD CONSTRAINT uq_gaming_pc_code UNIQUE (pc_code);


--
-- Name: staff uq_staff_phone; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff
    ADD CONSTRAINT uq_staff_phone UNIQUE (phone);


--
-- Name: idx_mv_booking_details_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_mv_booking_details_id ON public.mv_booking_details USING btree (booking_id);


--
-- Name: idx_mv_pc_revenue_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_mv_pc_revenue_id ON public.mv_pc_revenue USING btree (gaming_pc_id);


--
-- Name: ix_booking_client_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_booking_client_id ON public.booking USING btree (client_id);


--
-- Name: ix_booking_gaming_pc_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_booking_gaming_pc_id ON public.booking USING btree (gaming_pc_id);


--
-- Name: ix_booking_staff_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_booking_staff_id ON public.booking USING btree (staff_id);


--
-- Name: ix_gaming_pc_active_class; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_gaming_pc_active_class ON public.gaming_pc USING btree (is_active, pc_class);


--
-- Name: ix_gaming_pc_active_class_rate; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_gaming_pc_active_class_rate ON public.gaming_pc USING btree (pc_class, hourly_rate) WHERE (is_active = true);


--
-- Name: ix_payment_booking_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_payment_booking_id ON public.payment USING btree (booking_id);


--
-- Name: ix_payment_method; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_payment_method ON public.payment USING btree (method);


--
-- Name: ix_payment_paid_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_payment_paid_at ON public.payment USING btree (paid_at);


--
-- Name: booking fk_booking_client; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking
    ADD CONSTRAINT fk_booking_client FOREIGN KEY (client_id) REFERENCES public.client(client_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: booking fk_booking_gaming_pc; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking
    ADD CONSTRAINT fk_booking_gaming_pc FOREIGN KEY (gaming_pc_id) REFERENCES public.gaming_pc(gaming_pc_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: booking fk_booking_staff; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking
    ADD CONSTRAINT fk_booking_staff FOREIGN KEY (staff_id) REFERENCES public.staff(staff_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: payment fk_payment_booking; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment
    ADD CONSTRAINT fk_payment_booking FOREIGN KEY (booking_id) REFERENCES public.booking(booking_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: mv_booking_details; Type: MATERIALIZED VIEW DATA; Schema: public; Owner: -
--

REFRESH MATERIALIZED VIEW public.mv_booking_details;


--
-- Name: mv_pc_revenue; Type: MATERIALIZED VIEW DATA; Schema: public; Owner: -
--

REFRESH MATERIALIZED VIEW public.mv_pc_revenue;


--
-- PostgreSQL database dump complete
--

\unrestrict WaQrCT1lX8PO1L54uVf3EiaWOgVL9jexqqFlm6HxHz6pmxWXIkfOYc2aL0SF580

