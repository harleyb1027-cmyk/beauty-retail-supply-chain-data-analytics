
WITH daily_summary AS (
    SELECT
        date,
        SUM(purchase_count) AS total_demand

    FROM daily_product_demand
    GROUP BY date
),

weekday_summary AS (
    SELECT
        CAST(
            STRFTIME('%w', date) AS INTEGER
        ) AS weekday_number,

        CASE STRFTIME('%w', date)
            WHEN '0' THEN 'Sunday'
            WHEN '1' THEN 'Monday'
            WHEN '2' THEN 'Tuesday'
            WHEN '3' THEN 'Wednesday'
            WHEN '4' THEN 'Thursday'
            WHEN '5' THEN 'Friday'
            WHEN '6' THEN 'Saturday'
        END AS weekday,

        total_demand

    FROM daily_summary
)

SELECT
    weekday_number,
    weekday,
    COUNT(*) AS observation_days,
    SUM(total_demand) AS total_demand,
    AVG(total_demand) AS average_daily_demand,
    MIN(total_demand) AS minimum_daily_demand,
    MAX(total_demand) AS maximum_daily_demand

FROM weekday_summary

GROUP BY weekday_number, weekday

ORDER BY (weekday_number + 6) % 7;
