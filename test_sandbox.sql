SELECT  
    SUM(CASE WHEN orderdate = first_purchase THEN net_revenue ELSE 0 END) * 100.0 / SUM(net_revenue) AS percentage_firstday_spend
FROM    
    cohort_analysis;
