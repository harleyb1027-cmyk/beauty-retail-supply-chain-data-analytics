
WITH monthly_summary AS (
    SELECT
        SUBSTR(date, 1, 7) AS month,
        SUM(purchase_count) AS total_demand,
        COUNT(DISTINCT product_id) AS active_products,
        COUNT(DISTINCT date) AS observation_days,
        SUM(estimated_sales_value) AS estimated_sales_value

    FROM daily_product_demand

    GROUP BY SUBSTR(date, 1, 7)
),

monthly_comparison AS (
    SELECT
        *,
        LAG(total_demand) OVER (
            ORDER BY month
        ) AS previous_month_demand

    FROM monthly_summary
)

SELECT
    month,
    total_demand,
    active_products,
    observation_days,

    ROUND(
        total_demand * 1.0 / observation_days,
        2
    ) AS average_daily_demand,

    estimated_sales_value,
    previous_month_demand,

    ROUND(
        100.0 * (
            total_demand - previous_month_demand
        ) / NULLIF(previous_month_demand, 0),
        2
    ) AS mom_growth_pct

FROM monthly_comparison

ORDER BY month;
