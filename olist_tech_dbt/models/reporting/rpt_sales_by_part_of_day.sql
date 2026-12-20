SELECT
    t.part_of_day,
    CASE WHEN d.is_weekend THEN 'Weekend' ELSE 'Weekday' END AS day_type,
    COUNT(DISTINCT f.order_id) AS total_orders,
    SUM(f.price)::NUMERIC(12, 2) AS total_revenue,
    ROUND(AVG(f.total_item_value), 2) AS avg_item_value
FROM {{ ref('fact_sales') }} f
INNER JOIN {{ ref('dim_time') }} t
    ON f.time_id = t.time_id
INNER JOIN {{ ref('dim_date') }} d
    ON f.date_id = d.date_id
GROUP BY
    t.part_of_day,
    CASE WHEN d.is_weekend THEN 'Weekend' ELSE 'Weekday' END
ORDER BY
    CASE t.part_of_day
        WHEN 'Morning' THEN 1
        WHEN 'Afternoon' THEN 2
        WHEN 'Evening' THEN 3
        ELSE 4
    END,
    day_type
