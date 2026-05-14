-- ============================================================
-- queries.sql — 30 SQL-запросов: Аналитика доставки еды
-- Автор: Мухамедов Али
-- ============================================================

-- БЛОК 1: Простые SELECT с WHERE

-- 1. Вывести все рестораны
SELECT * FROM restaurants;

-- 2. Вывести рестораны с рейтингом выше 4.5
SELECT * FROM restaurants
WHERE rating > 4.5
ORDER BY rating DESC;

-- 3. Вывести все заказы со статусом "доставлен"
SELECT * FROM orders
WHERE status = 'доставлен'
ORDER BY order_date DESC;

-- 4. Найти заказы с суммой выше 15000
SELECT * FROM orders
WHERE total_amount > 15000
ORDER BY total_amount DESC;

-- 5. Вывести курьеров на мотоцикле
SELECT * FROM couriers
WHERE vehicle = 'Мотоцикл';

-- ============================================================
-- БЛОК 2: Агрегации GROUP BY с HAVING

-- 6. Количество заказов по статусам
SELECT status, COUNT(*) AS order_count
FROM orders
GROUP BY status
ORDER BY order_count DESC;

-- 7. Средняя сумма заказа по городам
SELECT city, ROUND(AVG(total_amount), 2) AS avg_order
FROM orders
GROUP BY city
ORDER BY avg_order DESC;

-- 8. Среднее время доставки по типу транспорта
SELECT c.vehicle, ROUND(AVG(o.delivery_time_min), 1) AS avg_delivery_min
FROM orders o
JOIN couriers c ON o.courier_id = c.courier_id
GROUP BY c.vehicle
ORDER BY avg_delivery_min;

-- 9. Рестораны с выручкой выше 500 000
SELECT restaurant_id, SUM(total_amount) AS total_revenue
FROM orders
WHERE status = 'доставлен'
GROUP BY restaurant_id
HAVING SUM(total_amount) > 500000
ORDER BY total_revenue DESC;

-- 10. Количество заказов по месяцам
SELECT TO_CHAR(order_date, 'YYYY-MM') AS month, COUNT(*) AS orders_count
FROM orders
GROUP BY month
ORDER BY month;

-- ============================================================
-- БЛОК 3: JOIN

-- 11. Заказы с названием ресторана и именем курьера
SELECT o.order_id, r.name AS restaurant, c.name AS courier,
       o.order_date, o.total_amount, o.status
FROM orders o
JOIN restaurants r ON o.restaurant_id = r.restaurant_id
JOIN couriers c ON o.courier_id = c.courier_id
ORDER BY o.order_date DESC;

-- 12. Выручка по каждому ресторану
SELECT r.name AS restaurant, r.cuisine,
       COUNT(o.order_id) AS orders_count,
       SUM(o.total_amount) AS total_revenue
FROM orders o
JOIN restaurants r ON o.restaurant_id = r.restaurant_id
WHERE o.status = 'доставлен'
GROUP BY r.name, r.cuisine
ORDER BY total_revenue DESC;

-- 13. Топ-5 курьеров по количеству доставок
SELECT c.name AS courier, c.vehicle,
       COUNT(o.order_id) AS deliveries
FROM orders o
JOIN couriers c ON o.courier_id = c.courier_id
WHERE o.status = 'доставлен'
GROUP BY c.name, c.vehicle
ORDER BY deliveries DESC
LIMIT 5;

-- 14. Среднее время доставки по ресторанам
SELECT r.name AS restaurant,
       ROUND(AVG(o.delivery_time_min), 1) AS avg_delivery_min
FROM orders o
JOIN restaurants r ON o.restaurant_id = r.restaurant_id
GROUP BY r.name
ORDER BY avg_delivery_min;

-- 15. Рестораны и количество отменённых заказов
SELECT r.name AS restaurant, COUNT(*) AS cancelled_orders
FROM orders o
JOIN restaurants r ON o.restaurant_id = r.restaurant_id
WHERE o.status = 'отменён'
GROUP BY r.name
ORDER BY cancelled_orders DESC;

-- 16. Выручка по кухням
SELECT r.cuisine, SUM(o.total_amount) AS total_revenue,
       COUNT(o.order_id) AS orders_count
FROM orders o
JOIN restaurants r ON o.restaurant_id = r.restaurant_id
WHERE o.status = 'доставлен'
GROUP BY r.cuisine
ORDER BY total_revenue DESC;

-- 17. Заказы по городам с ресторанами
SELECT o.city, r.name AS restaurant, COUNT(*) AS orders_count
FROM orders o
JOIN restaurants r ON o.restaurant_id = r.restaurant_id
GROUP BY o.city, r.name
ORDER BY o.city, orders_count DESC;

-- 18. Курьеры со средним временем доставки меньше 40 минут
SELECT c.name, c.vehicle,
       ROUND(AVG(o.delivery_time_min), 1) AS avg_time
FROM orders o
JOIN couriers c ON o.courier_id = c.courier_id
GROUP BY c.name, c.vehicle
HAVING AVG(o.delivery_time_min) < 40
ORDER BY avg_time;

-- 19. Рестораны без заказов
SELECT r.restaurant_id, r.name
FROM restaurants r
LEFT JOIN orders o ON r.restaurant_id = o.restaurant_id
WHERE o.order_id IS NULL;

-- 20. Самый дорогой заказ
SELECT o.order_id, r.name AS restaurant, c.name AS courier,
       o.order_date, o.delivery_time_min, o.total_amount, o.status
FROM orders o
JOIN restaurants r ON o.restaurant_id = r.restaurant_id
JOIN couriers c ON o.courier_id = c.courier_id
ORDER BY o.total_amount DESC
LIMIT 1;

-- ============================================================
-- БЛОК 4: Оконные функции

-- 21. Ранг курьеров по доставкам внутри каждого города
SELECT c.name, c.city, COUNT(o.order_id) AS deliveries,
       RANK() OVER (PARTITION BY c.city ORDER BY COUNT(o.order_id) DESC) AS city_rank
FROM orders o
JOIN couriers c ON o.courier_id = c.courier_id
WHERE o.status = 'доставлен'
GROUP BY c.name, c.city;

-- 22. Накопительная выручка по дням
SELECT DATE(order_date) AS day,
       SUM(total_amount) AS daily_revenue,
       SUM(SUM(total_amount)) OVER (ORDER BY DATE(order_date)) AS cumulative_revenue
FROM orders
WHERE status = 'доставлен'
GROUP BY DATE(order_date)
ORDER BY day;

-- 23. Ранг ресторанов по рейтингу внутри кухни
SELECT name, cuisine, rating,
       RANK() OVER (PARTITION BY cuisine ORDER BY rating DESC) AS cuisine_rank
FROM restaurants;

-- 24. Скользящее среднее времени доставки за 7 дней
SELECT DATE(order_date) AS day,
       ROUND(AVG(delivery_time_min), 1) AS avg_delivery,
       ROUND(AVG(AVG(delivery_time_min)) OVER (
           ORDER BY DATE(order_date)
           ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ), 1) AS rolling_7day_avg
FROM orders
GROUP BY DATE(order_date)
ORDER BY day;

-- 25. Доля выручки каждого ресторана от общей
SELECT r.name AS restaurant,
       SUM(o.total_amount) AS revenue,
       ROUND(100.0 * SUM(o.total_amount) / SUM(SUM(o.total_amount)) OVER (), 2) AS revenue_pct
FROM orders o
JOIN restaurants r ON o.restaurant_id = r.restaurant_id
WHERE o.status = 'доставлен'
GROUP BY r.name
ORDER BY revenue DESC;

-- ============================================================
-- БЛОК 5: Подзапросы и CTE

-- 26. Рестораны с рейтингом выше среднего
SELECT * FROM restaurants
WHERE rating > (SELECT AVG(rating) FROM restaurants)
ORDER BY rating DESC;

-- 27. CTE: Топ-3 ресторана по выручке
WITH revenue_cte AS (
    SELECT r.name AS restaurant, r.cuisine,
           SUM(o.total_amount) AS total_revenue
    FROM orders o
    JOIN restaurants r ON o.restaurant_id = r.restaurant_id
    WHERE o.status = 'доставлен'
    GROUP BY r.name, r.cuisine
)
SELECT * FROM revenue_cte
ORDER BY total_revenue DESC
LIMIT 3;

-- 28. CTE: Курьеры с доставками выше среднего
WITH courier_stats AS (
    SELECT courier_id, COUNT(*) AS deliveries
    FROM orders
    WHERE status = 'доставлен'
    GROUP BY courier_id
)
SELECT c.name, c.vehicle, cs.deliveries
FROM courier_stats cs
JOIN couriers c ON cs.courier_id = c.courier_id
WHERE cs.deliveries > (SELECT AVG(deliveries) FROM courier_stats)
ORDER BY cs.deliveries DESC;

-- 29. Месяц с максимальной выручкой
SELECT TO_CHAR(order_date, 'YYYY-MM') AS month,
       SUM(total_amount) AS monthly_revenue
FROM orders
WHERE status = 'доставлен'
GROUP BY month
HAVING SUM(total_amount) = (
    SELECT MAX(monthly_total) FROM (
        SELECT SUM(total_amount) AS monthly_total
        FROM orders
        WHERE status = 'доставлен'
        GROUP BY TO_CHAR(order_date, 'YYYY-MM')
    ) sub
);

-- 30. CTE: Процент отменённых заказов по ресторанам
WITH order_stats AS (
    SELECT restaurant_id,
           COUNT(*) AS total_orders,
           SUM(CASE WHEN status = 'отменён' THEN 1 ELSE 0 END) AS cancelled
    FROM orders
    GROUP BY restaurant_id
)
SELECT r.name AS restaurant,
       os.total_orders,
       os.cancelled,
       ROUND(100.0 * os.cancelled / os.total_orders, 1) AS cancel_rate_pct
FROM order_stats os
JOIN restaurants r ON os.restaurant_id = r.restaurant_id
ORDER BY cancel_rate_pct DESC;