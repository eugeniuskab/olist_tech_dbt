SELECT DISTINCT
    TRIM(seller_id) AS seller_id,
    INITCAP(TRIM(seller_city)) AS seller_city,
    UPPER(TRIM(seller_state)) AS seller_state
FROM {{ source('bronze', 'sellers') }}
WHERE seller_id IS NOT NULL
