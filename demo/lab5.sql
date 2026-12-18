-- 1. Проверка объёма данных (в главной таблице >= 100 000 строк)
-- expect: rows 1
SELECT count(*) FROM trips HAVING count(*) >= 100000;

-- ============================================================================
-- ЗАПРОС 1: Поиск поездок конкретного клиента за последний месяц (Составной индекс)
-- ============================================================================

-- 2. Запрос 1 ДО индекса (удаляем все индексы, помогающие по client_id)
-- expect: plan seq
BEGIN;
DROP INDEX idx_trips_client_start;
DROP INDEX idx_trips_client_include_cost;
EXPLAIN ANALYZE 
SELECT * FROM trips 
WHERE client_id = 42 AND start_time >= NOW() - interval '30 days';
ROLLBACK;

-- 3. Запрос 1 ПОСЛЕ индекса (используется составной индекс)
-- expect: plan index
EXPLAIN ANALYZE 
SELECT * FROM trips 
WHERE client_id = 42 AND start_time >= NOW() - interval '30 days';

-- ============================================================================
-- ЗАПРОС 2: Поиск поездок по конкретной машине (Индекс по внешнему ключу car_id)
-- ============================================================================

-- 4. Запрос 2 ДО индекса
-- expect: plan seq
BEGIN;
DROP INDEX idx_trips_car_id;
EXPLAIN ANALYZE 
SELECT * FROM trips WHERE car_id = 15;
ROLLBACK;

-- 5. Запрос 2 ПОСЛЕ индекса
-- expect: plan index
EXPLAIN ANALYZE 
SELECT * FROM trips WHERE car_id = 15;

-- ============================================================================
-- ЗАПРОС 3: Поиск поездок с финишем в конкретной зоне (FK end_zone_id)
-- ============================================================================

-- 6. Запрос 3 ДО индекса
-- expect: plan seq
BEGIN;
DROP INDEX idx_trips_end_zone_id;
EXPLAIN ANALYZE 
SELECT * FROM trips WHERE end_zone_id = 10;
ROLLBACK;

-- 7. Запрос 3 ПОСЛЕ индекса
-- expect: plan index
EXPLAIN ANALYZE 
SELECT * FROM trips WHERE end_zone_id = 10;

-- ============================================================================
-- ПУНКТ 5: Случай, когда индекс ЕСТЬ, но база его НЕ ИСПОЛЬЗУЕТ
-- ============================================================================

-- 8. Индекс не помогает: выборка затрагивает почти всю таблицу (стоимость > 100 руб.)
-- Причина: условие подходит для >90% строк таблицы, поэтому планировщику дешевле 
-- прочитать всю таблицу подряд (Seq Scan), чем прыгать по индексу и страницам.
-- expect: plan seq
CREATE INDEX idx_trips_cost_tmp ON trips (cost);
EXPLAIN ANALYZE 
SELECT * FROM trips WHERE cost > 100;
DROP INDEX idx_trips_cost_tmp;

-- ============================================================================
-- ЗАДАНИЕ ★: Функциональный и покрывающий (Index Only Scan) индексы
-- ============================================================================

-- 9. Функциональный индекс (поиск клиента по ФИО в нижнем регистре)
-- expect: plan idx_clients_lower_name
EXPLAIN ANALYZE 
SELECT * FROM clients WHERE lower(full_name) = 'иванов иван иванович';

-- 10. Покрывающий индекс INCLUDE (Index Only Scan — чтение только из индекса)
-- expect: plan only
EXPLAIN ANALYZE 
SELECT sum(cost) FROM trips WHERE client_id = 42;

-- ============================================================================
-- ЗАДАНИЕ ★★: Полнотекстовый поиск (GIN) против обычного LIKE
-- ============================================================================

-- 11. Поиск подстроки через LIKE '%...%' (индекс не работает, полный перебор)
-- expect: plan seq
EXPLAIN ANALYZE 
SELECT * FROM fines WHERE title LIKE '%Превышение%';

-- 12. Полнотекстовый поиск через оператор @@ и GIN-индекс
-- expect: plan idx_fines_title_gin
EXPLAIN ANALYZE 
SELECT * FROM fines WHERE to_tsvector('russian', title) @@ plainto_tsquery('russian', 'Превышение');

-- ============================================================================
-- ПУНКТ 6: Размеры таблицы trips и её индексов (для таблицы в README)
-- ============================================================================

-- 13. Размеры главной таблицы и индексов
SELECT 
    pg_size_pretty(pg_relation_size('trips')) AS table_size,
    pg_size_pretty(pg_indexes_size('trips')) AS indexes_size,
    pg_size_pretty(pg_total_relation_size('trips')) AS total_size;
