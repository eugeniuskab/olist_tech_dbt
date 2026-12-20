SELECT
    (h * 100 + m)::INT AS time_id,
    MAKE_TIME(h, m, 0) AS full_time,
    h::INT AS hour,
    m::INT AS minute,
    CASE
        WHEN h BETWEEN 6 AND 11 THEN 'Morning'
        WHEN h BETWEEN 12 AND 17 THEN 'Afternoon'
        WHEN h BETWEEN 18 AND 22 THEN 'Evening'
        ELSE 'Night'
    END AS part_of_day
FROM GENERATE_SERIES(0, 23) AS h
CROSS JOIN GENERATE_SERIES(0, 59) AS m