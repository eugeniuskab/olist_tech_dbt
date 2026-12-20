WITH date_bounds AS (
    SELECT
        MIN(order_purchase_timestamp)::DATE AS min_date,
        MAX(order_purchase_timestamp)::DATE AS max_date
    FROM {{ ref('stg_orders') }}
)
SELECT
    TO_CHAR(d, 'YYYYMMDD')::INT AS date_id,
    d::DATE AS full_date,
    EXTRACT(YEAR FROM d)::INT AS year,
    EXTRACT(QUARTER FROM d)::INT AS quarter,
    EXTRACT(MONTH FROM d)::INT AS month,
    TRIM(TO_CHAR(d, 'Month')) AS month_name,
    EXTRACT(ISODOW FROM d)::INT AS day_of_week,
    TRIM(TO_CHAR(d, 'Day')) AS day_name,
    CASE WHEN EXTRACT(ISODOW FROM d) IN (6, 7) THEN TRUE ELSE FALSE END AS is_weekend
FROM date_bounds,
LATERAL GENERATE_SERIES(min_date, max_date, INTERVAL '1 day') AS gs(d)