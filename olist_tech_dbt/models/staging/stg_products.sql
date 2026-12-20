SELECT DISTINCT
    TRIM(p.product_id) AS product_id,
    TRIM(ct.product_category_name_english) AS category_name_english,
    COALESCE(p.product_weight_g, 0) AS product_weight_g,
    COALESCE(p.product_length_cm, 0) AS product_length_cm,
    COALESCE(p.product_height_cm, 0) AS product_height_cm,
    COALESCE(p.product_width_cm, 0) AS product_width_cm
FROM {{ source('bronze', 'products') }} p
INNER JOIN {{ source('bronze', 'category_translation') }} ct
    ON TRIM(p.product_category_name) = TRIM(ct.product_category_name)
WHERE TRIM(ct.product_category_name_english) IN (
    'computers_accessories',
    'electronics',
    'telephony',
    'consoles_games',
    'audio',
    'tablets_printing_image'
)
