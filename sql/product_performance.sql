
WITH product_summary AS (
    SELECT
        product_id,

        SUM(purchase_count) AS total_demand,

        SUM(estimated_sales_value)
            AS estimated_sales_value,

        COUNT(*) AS observed_purchase_days,

        MIN(date) AS first_purchase_date,

        MAX(date) AS last_purchase_date,

        MAX(purchase_count) AS peak_daily_demand,

        SUM(invalid_price_count)
            AS invalid_price_records

    FROM daily_product_demand

    GROUP BY product_id
)

SELECT
    *,

    ROUND(
        total_demand * 1.0 / 152,
        4
    ) AS average_calendar_daily_demand,

    ROUND(
        total_demand * 1.0 / observed_purchase_days,
        4
    ) AS average_purchase_day_demand,

    ROUND(
        observed_purchase_days * 100.0 / 152,
        2
    ) AS purchase_day_frequency_pct,

    ROUND(
        total_demand * 100.0 /
        SUM(total_demand) OVER (),
        6
    ) AS demand_share_pct,

    RANK() OVER (
        ORDER BY total_demand DESC
    ) AS demand_rank,

    RANK() OVER (
        ORDER BY estimated_sales_value DESC
    ) AS sales_value_rank

FROM product_summary

ORDER BY total_demand DESC, product_id;
