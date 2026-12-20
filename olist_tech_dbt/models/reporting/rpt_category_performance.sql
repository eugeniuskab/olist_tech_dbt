WITH category_stats AS (
    SELECT
        p.category_name_english,
        COUNT(DISTINCT f.order_id) AS total_orders,
        COUNT(*) AS total_items_sold,
        SUM(f.price)::NUMERIC(12, 2) AS total_revenue,
        ROUND(AVG(f.price), 2) AS avg_price,
        SUM(f.freight_value)::NUMERIC(12, 2) AS total_freight
    FROM {{ ref('fact_sales') }} f
    INNER JOIN {{ ref('dim_product') }} p
        ON f.product_id = p.product_id
    GROUP BY p.category_name_english
)
SELECT
    category_name_english,
    total_orders,
    total_items_sold,
    total_revenue,
    avg_price,
    total_freight,
    ROUND(total_revenue / SUM(total_revenue) OVER () * 100, 2) AS revenue_share_pct
FROM category_stats
ORDER BY total_revenue DESC
