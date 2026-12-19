
WITH brand_summary AS (
    SELECT
        COALESCE(
            NULLIF(TRIM(brand), ''),
            'Unknown / Unspecified'
        ) AS brand_name,

        COUNT(*) AS total_demand,

        COUNT(DISTINCT product_id)
            AS unique_products,

        SUM(valid_price)
            AS estimated_sales_value,

        COUNT(DISTINCT user_id)
            AS unique_customers

    FROM purchase_events

    GROUP BY
        COALESCE(
            NULLIF(TRIM(brand), ''),
            'Unknown / Unspecified'
        )
)

SELECT
    *,

    ROUND(
        total_demand * 100.0 /
        SUM(total_demand) OVER (),
        4
    ) AS demand_share_pct,

    DENSE_RANK() OVER (
        ORDER BY total_demand DESC
    ) AS demand_rank

FROM brand_summary

ORDER BY total_demand DESC, brand_name;
