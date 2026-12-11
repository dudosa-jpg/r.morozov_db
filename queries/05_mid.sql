-- =============================================================================
-- База данных компьютерного клуба r.morozov (PostgreSQL 17, UTF-8)
-- Запрос №5 (Средний запрос)
-- Описание: Список платежей с указанием сотрудника, оформившего бронирование
-- =============================================================================

SELECT pay.payment_id,
       pay.amount,
       pay.method,
       s.last_name AS staff_last_name,
       s.role
FROM payment AS pay
JOIN booking AS b ON b.booking_id = pay.booking_id
JOIN staff AS s ON s.staff_id = b.staff_id
ORDER BY pay.amount DESC, pay.payment_id ASC;
