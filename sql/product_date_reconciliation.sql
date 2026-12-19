
WITH reconstructed_demand AS (
    SELECT
        product_id,
        date,
        COUNT(*) AS purchase_count,
        SUM(valid_price) AS estimated_sales_value,
        AVG(valid_price) AS average_price,
        COUNT(DISTINCT user_id) AS unique_customers,
        SUM(
            CASE
                WHEN price_status != 'Valid' THEN 1
                ELSE 0
            END
        ) AS invalid_price_count

    FROM purchase_events

    GROUP BY product_id, date
),

comparison AS (
    SELECT
        COALESCE(r.product_id, d.product_id) AS product_id,
        COALESCE(r.date, d.date) AS date,

        CASE
            WHEN r.product_id IS NULL
              OR d.product_id IS NULL
            THEN 1 ELSE 0
        END AS missing_key,

        CASE
            WHEN r.purchase_count IS NOT d.purchase_count
            THEN 1 ELSE 0
        END AS count_mismatch,

        CASE
            WHEN (r.estimated_sales_value IS NULL)
                 != (d.estimated_sales_value IS NULL)
              OR ABS(
                  r.estimated_sales_value
                  - d.estimated_sales_value
              ) > 0.000001
            THEN 1 ELSE 0
        END AS value_mismatch,

        CASE
            WHEN (r.average_price IS NULL)
                 != (d.average_price IS NULL)
              OR ABS(
                  r.average_price - d.average_price
              ) > 0.000001
            THEN 1 ELSE 0
        END AS price_mismatch,

        CASE
            WHEN r.unique_customers IS NOT d.unique_customers
            THEN 1 ELSE 0
        END AS customer_mismatch,

        CASE
            WHEN r.invalid_price_count IS NOT d.invalid_price_count
            THEN 1 ELSE 0
        END AS invalid_price_mismatch

    FROM reconstructed_demand r

    FULL OUTER JOIN daily_product_demand d
        ON r.product_id = d.product_id
        AND r.date = d.date
)

SELECT
    COUNT(*) AS product_date_records_checked,
    SUM(missing_key) AS missing_keys,
    SUM(count_mismatch) AS purchase_count_mismatches,
    SUM(value_mismatch) AS sales_value_mismatches,
    SUM(price_mismatch) AS average_price_mismatches,
    SUM(customer_mismatch) AS customer_count_mismatches,
    SUM(invalid_price_mismatch) AS invalid_price_mismatches

FROM comparison;
