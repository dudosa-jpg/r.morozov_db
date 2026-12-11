-- =============================================================================
-- База данных компьютерного клуба r.morozov (PostgreSQL 17, UTF-8)
-- Файл: queries/all_queries.sql
-- Описание: полный набор из 10 SQL-запросов курсовой работы.
-- =============================================================================

-- =============================================================================
-- ПРОСТЫЕ ЗАПРОСЫ (1–4)
-- =============================================================================

-- Запрос №1. Вывод всех исправных (активных) игровых компьютеров с сортировкой по классу и коду
SELECT gaming_pc_id, pc_code, pc_class, is_active
FROM gaming_pc
WHERE is_active = true
ORDER BY pc_class, pc_code;

-- Запрос №2. Три самых дорогих бронирования клуба
SELECT booking_id, client_id, gaming_pc_id, status, total_cost
FROM booking
ORDER BY total_cost DESC, booking_id ASC
LIMIT 3;

-- Запрос №3. Уникальные способы оплаты, использованные клиентами
SELECT DISTINCT method
FROM payment
ORDER BY method;

-- Запрос №4. Количество бронирований в разрезе их статусов
SELECT status, COUNT(*) AS bookings_count
FROM booking
GROUP BY status
ORDER BY bookings_count DESC, status;

-- =============================================================================
-- СРЕДНИЕ ЗАПРОСЫ (5–7)
-- =============================================================================

-- Запрос №5. Список платежей с указанием сотрудника, оформившего бронирование
SELECT pay.payment_id,
       pay.amount,
       pay.method,
       s.last_name AS staff_last_name,
       s.role
FROM payment AS pay
JOIN booking AS b ON b.booking_id = pay.booking_id
JOIN staff AS s ON s.staff_id = b.staff_id
ORDER BY pay.amount DESC, pay.payment_id ASC;

-- Запрос №6. Статистика по всем клиентам: количество неотменённых бронирований и общая сумма
SELECT c.client_id,
       c.last_name,
       c.email,
       COUNT(b.booking_id) AS bookings_count,
       COALESCE(SUM(b.total_cost), 0) AS total_spent
FROM client AS c
LEFT JOIN booking AS b
       ON b.client_id = c.client_id
      AND b.status <> 'cancelled'
GROUP BY c.client_id, c.last_name, c.email
ORDER BY total_spent DESC, c.client_id ASC;

-- Запрос №7. Средний чек и суммарная выручка по классам компьютеров (HAVING)
SELECT p.pc_class,
       COUNT(b.booking_id) AS completed_bookings,
       ROUND(AVG(b.total_cost), 2) AS avg_cost,
       SUM(b.total_cost) AS total_revenue
FROM booking AS b
JOIN gaming_pc AS p ON p.gaming_pc_id = b.gaming_pc_id
WHERE b.status = 'completed'
GROUP BY p.pc_class
HAVING COUNT(b.booking_id) >= 2
ORDER BY avg_cost DESC, p.pc_class;

-- =============================================================================
-- СЛОЖНЫЕ ЗАПРОСЫ (8–10)
-- =============================================================================

-- Запрос №8. Рейтинг сотрудников клуба по объёму продаж завершённых бронирований (CTE + RANK)
WITH staff_bookings AS (
    SELECT staff_id,
           COUNT(booking_id) AS completed_count,
           SUM(total_cost) AS total_sales
    FROM booking
    WHERE status = 'completed'
    GROUP BY staff_id
)
SELECT st.staff_id,
       st.last_name,
       st.role,
       COALESCE(sb.completed_count, 0) AS completed_count,
       COALESCE(sb.total_sales, 0) AS total_sales,
       RANK() OVER (ORDER BY COALESCE(sb.total_sales, 0) DESC) AS sales_rank
FROM staff AS st
LEFT JOIN staff_bookings AS sb ON sb.staff_id = st.staff_id
ORDER BY sales_rank ASC, st.staff_id ASC;

-- Запрос №9. Самый прибыльный клиент клуба по фактически поступившим платежам (CTE + подзапрос)
WITH client_payments AS (
    SELECT b.client_id,
           COUNT(p.payment_id) AS payments_count,
           SUM(p.amount) AS total_paid
    FROM payment AS p
    JOIN booking AS b ON b.booking_id = p.booking_id
    GROUP BY b.client_id
)
SELECT c.client_id,
       c.last_name,
       c.email,
       cp.payments_count,
       cp.total_paid
FROM client_payments AS cp
JOIN client AS c ON c.client_id = cp.client_id
WHERE cp.total_paid = (SELECT MAX(total_paid) FROM client_payments)
ORDER BY c.client_id;

-- Запрос №10. Поиск неоплаченных бронирований (LEFT JOIN + IS NULL)
SELECT b.booking_id,
       c.last_name AS client_last_name,
       b.status,
       b.total_cost
FROM booking AS b
JOIN client AS c ON c.client_id = b.client_id
LEFT JOIN payment AS p ON p.booking_id = b.booking_id
WHERE p.payment_id IS NULL
ORDER BY b.booking_id ASC;
