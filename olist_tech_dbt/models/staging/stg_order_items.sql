SELECT
    TRIM(oi.order_id) AS order_id,
    oi.order_item_id::INT AS order_item_id,
    TRIM(oi.product_id) AS product_id,
    TRIM(oi.seller_id) AS seller_id,
    oi.shipping_limit_date::TIMESTAMP AS shipping_limit_date,
    oi.price::NUMERIC(10, 2) AS price,
    oi.freight_value::NUMERIC(10, 2) AS freight_value
FROM {{ source('bronze', 'order_items') }} oi
INNER JOIN {{ ref('stg_products') }} p
    ON TRIM(oi.product_id) = p.product_id
WHERE oi.price > 0
