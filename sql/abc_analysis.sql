
WITH product_value AS (
    SELECT
        product_id,
        SUM(purchase_count) AS total_demand,
        SUM(estimated_sales_value) AS estimated_sales_value

    FROM daily_product_demand
    GROUP BY product_id
),

ranked_products AS (
    SELECT
        *,

        ROW_NUMBER() OVER (
            ORDER BY estimated_sales_value DESC, product_id
        ) AS value_rank,

        SUM(estimated_sales_value) OVER ()
            AS total_portfolio_value,

        SUM(estimated_sales_value) OVER (
            ORDER BY estimated_sales_value DESC, product_id
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_sales_value

    FROM product_value
),

contribution AS (
    SELECT
        *,

        estimated_sales_value * 100.0 /
        NULLIF(total_portfolio_value, 0)
            AS sales_value_share_pct,

        cumulative_sales_value * 100.0 /
        NULLIF(total_portfolio_value, 0)
            AS cumulative_value_pct,

        (cumulative_sales_value - estimated_sales_value)
        * 100.0 / NULLIF(total_portfolio_value, 0)
            AS previous_cumulative_pct

    FROM ranked_products
)

SELECT
    *,

    CASE
        WHEN estimated_sales_value IS NULL
            THEN 'Unclassified'
        WHEN previous_cumulative_pct < 80
            THEN 'A'
        WHEN previous_cumulative_pct < 95
            THEN 'B'
        ELSE 'C'
    END AS abc_class

FROM contribution

ORDER BY value_rank;
