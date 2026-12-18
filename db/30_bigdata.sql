SELECT setseed(0.5);

SET session_replication_role = replica;

INSERT INTO trips (client_id, car_id, start_zone_id, end_zone_id, start_time, end_time, duration, cost)
SELECT 
    1 + floor(random() * 1100)::integer AS client_id,
    1 + floor(random() * 1050)::integer AS car_id,
    1 + floor(random() * 1000)::integer AS start_zone_id,
    1 + floor(random() * 1000)::integer AS end_zone_id,
    start_t AS start_time,
    start_t + (dur * interval '1 minute') AS end_time,
    dur AS duration,
    ROUND((dur * (8.5 + random() * 9.5))::numeric, 2) AS cost
FROM (
    SELECT 
        NOW() - (random() * 365 * interval '1 day') AS start_t,
        5 + floor(random() * 115)::integer AS dur
    FROM generate_series(1, 100000)
) AS sub;

SET session_replication_role = DEFAULT;

-- обновляем статистику и карту видимости для Index Only Scan
VACUUM ANALYZE trips;
VACUUM ANALYZE fines;
