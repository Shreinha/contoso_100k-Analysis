WITH customer_ltv AS(
    SELECT  
        customerkey,
        MAX(customer_name) as customer_name,
        SUM(net_revenue) AS total_ltv
    FROM 
        cohort_analysis
    GROUP BY
        customerkey
),

percentile AS(
    SELECT  
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY total_ltv) AS percentile25,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY total_ltv) AS percentile75
    FROM 
        customer_ltv
), 

segmentedcustomer AS(
    SELECT  
        *,
        CASE WHEN total_ltv < percentile25 THEN '1-Low Value'
            WHEN total_ltv <= percentile75 THEN '2-Mid Value'
            Else '3-High Value'
            END AS ltv_tier
    FROM    
        customer_ltv CROSS JOIN percentile
)

SELECT
    ltv_tier,
    COUNT(customerkey)  AS customer_per_tier,
    SUM(total_ltv) AS revenue_per_tier,
    ROUND(SUM(total_ltv) / COUNT(customerkey)::NUMERIC, 3) AS avg_ltv,
    ROUND(SUM(total_ltv) * 100.0/ SUM(SUM(total_ltv)) OVER()::NUMERIC, 3) AS tier_contribution_percent
FROM
    segmentedcustomer
GROUP BY
    ltv_tier;