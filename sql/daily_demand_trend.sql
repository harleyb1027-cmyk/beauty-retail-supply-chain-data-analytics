
WITH daily_summary AS (
    SELECT
        date,
        SUM(purchase_count) AS total_demand,
        COUNT(DISTINCT product_id) AS active_products,
        SUM(estimated_sales_value) AS estimated_sales_value

    FROM daily_product_demand

    GROUP BY date
)

SELECT
    *,

    AVG(total_demand) OVER (
        ORDER BY date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS rolling_7d_average,

    AVG(total_demand) OVER (
        ORDER BY date
        ROWS BETWEEN 13 PRECEDING AND CURRENT ROW
    ) AS rolling_14d_average

FROM daily_summary

ORDER BY date;
