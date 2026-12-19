
WITH category_summary AS (
    SELECT
        category_id,

        COUNT(*) AS total_demand,

        COUNT(DISTINCT product_id)
            AS unique_products,

        SUM(valid_price)
            AS estimated_sales_value

    FROM purchase_events

    GROUP BY category_id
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

FROM category_summary

ORDER BY total_demand DESC, category_id;
