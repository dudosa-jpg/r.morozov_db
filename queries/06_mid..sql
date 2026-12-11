-- =============================================================================
-- База данных компьютерного клуба r.morozov (PostgreSQL 17, UTF-8)
-- Запрос №6 (Средний запрос)
-- Описание: Статистика по всем клиентам: количество неотменённых бронирований и общая сумма
-- =============================================================================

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
