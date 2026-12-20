WITH monthly AS (
    SELECT
        d.year,
        d.month,
        TO_CHAR(d.full_date, 'YYYY-MM') AS year_month,
        COUNT(DISTINCT f.order_id) AS total_orders,
        COUNT(*) AS total_items_sold,
        SUM(f.price)::NUMERIC(12, 2) AS total_revenue,
        ROUND(AVG(f.total_item_value), 2) AS avg_item_value
    FROM {{ ref('fact_sales') }} f
    INNER JOIN {{ ref('dim_date') }} d
        ON f.date_id = d.date_id
    GROUP BY d.year, d.month, TO_CHAR(d.full_date, 'YYYY-MM')
)
SELECT
    year,
    month,
    year_month,
    total_orders,
    total_items_sold,
    total_revenue,
    avg_item_value,
    LAG(total_revenue) OVER (ORDER BY year, month) AS prev_month_revenue,
    ROUND(
        (total_revenue - LAG(total_revenue) OVER (ORDER BY year, month))
        / NULLIF(LAG(total_revenue) OVER (ORDER BY year, month), 0) * 100,
        2
    ) AS mom_revenue_growth_pct
FROM monthly
ORDER BY year, month
