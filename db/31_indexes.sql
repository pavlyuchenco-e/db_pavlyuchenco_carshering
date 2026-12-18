-- 1. Составной индекс (поиск поездок клиента по дате) + закрывает FK trips(client_id)
CREATE INDEX idx_trips_client_start ON trips (client_id, start_time);

-- 2. Индексы на остальные внешние ключи в больших таблицах (>= 1000 строк)
CREATE INDEX idx_trips_car_id ON trips (car_id);
CREATE INDEX idx_trips_start_zone_id ON trips (start_zone_id);
CREATE INDEX idx_trips_end_zone_id ON trips (end_zone_id);
CREATE INDEX idx_fines_client_id ON fines (client_id);
CREATE INDEX idx_parking_zone_id ON parking (zone_id);


-- 3. Задание ★ (функциональный индекс): поиск клиента без учёта регистра
CREATE INDEX idx_clients_lower_name ON clients (lower(full_name));

-- 4. Задание ★ (Покрывающий индекс INCLUDE): сумма трат клиента без обращения к таблице
CREATE INDEX idx_trips_client_include_cost ON trips (client_id) INCLUDE (cost);

-- 5. Задание ★★ (GIN-индекс): полнотекстовый поиск по тексту штрафов
CREATE INDEX idx_fines_title_gin ON fines USING gin (to_tsvector('russian', title));

-- Обновляем статистику 
VACUUM ANALYZE trips;
VACUUM ANALYZE clients;
VACUUM ANALYZE fines;
