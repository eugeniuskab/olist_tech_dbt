-- 1. Mesačný vývoj tržieb a sezónnosť
SELECT year_month, total_revenue, total_orders
FROM dbt_reporting.rpt_monthly_sales
ORDER BY year, month;

-- 2. Výkonnosť kategórií elektroniky a IT
SELECT category_name_english, total_revenue
FROM dbt_reporting.rpt_category_performance
ORDER BY total_revenue DESC;

-- 3. Popularita platobných metód
SELECT primary_payment_type, total_orders
FROM dbt_reporting.rpt_payment_methods
ORDER BY total_orders DESC;

-- 4. Geografické rozloženie objednávok a doručenie (Top 10 štátov)
SELECT customer_state, total_orders, avg_delivery_days
FROM dbt_reporting.rpt_state_delivery_performance
ORDER BY total_orders DESC
LIMIT 10;

-- 5. Nákupná aktivita podľa dennej doby
SELECT part_of_day || ' (' || day_type || ')' AS period, total_orders
FROM dbt_reporting.rpt_sales_by_part_of_day
ORDER BY
    CASE part_of_day
        WHEN 'Morning' THEN 1
        WHEN 'Afternoon' THEN 2
        WHEN 'Evening' THEN 3
        ELSE 4
    END,
    day_type;