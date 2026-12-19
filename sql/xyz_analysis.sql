
SELECT
    product_id,

    SUM(purchase_count) AS total_demand,

    COUNT(*) AS observed_purchase_days,

    SUM(
        1.0 * purchase_count * purchase_count
    ) AS sum_squared_demand

FROM daily_product_demand

GROUP BY product_id;
