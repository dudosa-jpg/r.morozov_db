-- =============================================================================
-- База данных компьютерного клуба r.morozov (PostgreSQL 17, UTF-8)
-- Запрос №10 (Сложный запрос)
-- Описание: Поиск неоплаченных бронирований (LEFT JOIN + IS NULL)
-- =============================================================================

SELECT b.booking_id,
       c.last_name AS client_last_name,
       b.status,
       b.total_cost
FROM booking AS b
JOIN client AS c ON c.client_id = b.client_id
LEFT JOIN payment AS p ON p.booking_id = b.booking_id
WHERE p.payment_id IS NULL
ORDER BY b.booking_id ASC;
