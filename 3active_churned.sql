WITH customer_activity AS
(
    SELECT
        customerkey,
        cohort_year,
        MAX(orderdate) AS recent_purchase_date,
        CASE WHEN MAX(orderdate) > ((SELECT MAX(orderdate) FROM cohort_analysis) - INTERVAL '6 MONTHS') THEN 'Active'
             ELSE 'Churned'
             END AS active_status
    FROM
        cohort_analysis
    WHERE
        first_purchase < ((SELECT MAX(orderdate) FROM cohort_analysis) - INTERVAL '6 months')
    GROUP BY
        customerkey, cohort_year
)    

SELECT
    cohort_year,
    COUNT(CASE WHEN active_status = 'Churned' THEN 1 END) * 100.0 / COUNT(*) AS churn_rate
FROM
    customer_activity
GROUP BY    
    cohort_year;