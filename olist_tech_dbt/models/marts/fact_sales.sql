WITH base_sales AS (
    SELECT
        oi.order_id,
        oi.order_item_id,
        TO_CHAR(o.order_purchase_timestamp, 'YYYYMMDD')::INT AS date_id,
        (EXTRACT(HOUR FROM o.order_purchase_timestamp)::INT * 100
            + EXTRACT(MINUTE FROM o.order_purchase_timestamp)::INT) AS time_id,
        oi.product_id,
        o.customer_id,
        oi.seller_id,
        oi.order_id AS payment_order_id,
        oi.price,
        oi.freight_value,
        (oi.price + oi.freight_value)::NUMERIC(10, 2) AS total_item_value,
        CASE
            WHEN o.order_delivered_customer_date IS NOT NULL
            THEN GREATEST(0, EXTRACT(DAY FROM (o.order_delivered_customer_date - o.order_purchase_timestamp))::INT)
            ELSE NULL
        END AS delivery_days,
        o.order_purchase_timestamp,
        c.customer_unique_id,
        p.category_name_english
    FROM {{ ref('stg_order_items') }} oi
    INNER JOIN {{ ref('stg_orders') }} o
        ON oi.order_id = o.order_id
    INNER JOIN {{ ref('dim_product') }} p
        ON oi.product_id = p.product_id
    INNER JOIN {{ ref('dim_customer') }} c
        ON o.customer_id = c.customer_id
    INNER JOIN {{ ref('dim_seller') }} s
        ON oi.seller_id = s.seller_id
    LEFT JOIN {{ ref('dim_payment') }} pay
        ON oi.order_id = pay.order_id
)
SELECT
    order_id,
    order_item_id,
    date_id,
    time_id,
    product_id,
    customer_id,
    seller_id,
    payment_order_id,
    price,
    freight_value,
    total_item_value,
    delivery_days,
    ROW_NUMBER() OVER (
        PARTITION BY customer_unique_id
        ORDER BY order_purchase_timestamp ASC, order_id ASC, order_item_id ASC
    )::INT AS customer_order_seq,
    SUM(price) OVER (
        PARTITION BY category_name_english
        ORDER BY order_purchase_timestamp ASC, order_id ASC, order_item_id ASC
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )::NUMERIC(12, 2) AS category_cumulative_revenue
FROM base_sales