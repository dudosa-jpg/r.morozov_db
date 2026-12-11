-- =============================================================================
-- База данных компьютерного клуба r.morozov (PostgreSQL 17, UTF-8)
-- Запрос №7 (Средний запрос)
-- Описание: Средний чек и суммарная выручка по классам компьютеров (HAVING)
-- =============================================================================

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
