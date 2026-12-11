-- =============================================================================
-- База данных компьютерного клуба r.morozov (PostgreSQL 17, UTF-8)
-- Запрос №8 (Сложный запрос)
-- Описание: Рейтинг сотрудников клуба по объёму продаж завершённых бронирований (CTE + RANK)
-- =============================================================================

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
