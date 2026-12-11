-- =============================================================================
-- База данных компьютерного клуба r.morozov (PostgreSQL 17, UTF-8)
-- Запрос №9 (Сложный запрос)
-- Описание: Самый прибыльный клиент клуба по фактически поступившим платежам (CTE + подзапрос)
-- =============================================================================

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
