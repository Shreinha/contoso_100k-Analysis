WITH rev_retension AS(
    SELECT
        cohort_year, 
        EXTRACT('year' FROM orderdate) AS purchase_year,
        COUNT(DISTINCT customerkey) AS yearly_active_customer_cohort,
        SUM(net_revenue) AS yearly_net_rev_cohort,
        ROUND(SUM(net_revenue) / COUNT(DISTINCT customerkey)::NUMERIC, 3) AS avg_spend_per_customer
FROM    
    cohort_analysis
GROUP BY
    cohort_year, purchase_year
)
SELECT
    *,
    avg_spend_per_customer - LAG(avg_spend_per_customer) OVER(PARTITION BY cohort_year ORDER BY purchase_year) AS yearly_delta,
    yearly_net_rev_cohort * 100.0 / SUM(yearly_net_rev_cohort) OVER(PARTITION BY cohort_year) AS lifetime_percentage_spend
FROM
    rev_retension
ORDER BY
    cohort_year, purchase_year;