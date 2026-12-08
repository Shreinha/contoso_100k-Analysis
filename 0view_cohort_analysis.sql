DROP VIEW IF EXISTS cohort_analysis;
CREATE VIEW cohort_analysis AS

WITH customer_revenue AS (
    SELECT
        s.customerkey,
        s.orderdate,
        CONCAT(TRIM(MAX(c.givenname)), ' ', TRIM(MAX(c.surname))) AS customer_name,
        ROUND(SUM(s.quantity * s.netprice * s.exchangerate)::NUMERIC, 2) AS net_revenue
    FROM 
        sales s JOIN customer c ON s.customerkey = c.customerkey
    GROUP BY 
        s.customerkey,
        s.orderdate
)

SELECT 
    customerkey,
    orderdate,
    customer_name,
    net_revenue,
    MIN(orderdate) OVER(PARTITION BY customerkey) AS first_purchase, 
    EXTRACT (YEAR FROM MIN(orderdate) OVER(PARTITION BY customerkey)) AS cohort_year
FROM 
    customer_revenue;