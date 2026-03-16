-- 1. Total Revenue and Profit by Year
SELECT 
    t.year,
    SUM(f.total_amount) AS total_revenue,
    SUM(f.profit) AS total_profit,
    ROUND(SUM(f.profit)/SUM(f.total_amount)*100, 2) AS profit_margin_pct
FROM fact_orders f
JOIN dim_time t ON f.time_id = t.time_id
GROUP BY t.year
ORDER BY t.year;

-- 2. Top 10 Best Selling Product Categories
SELECT 
    p.category,
    COUNT(f.order_id) AS total_orders,
    SUM(f.quantity) AS total_units_sold,
    ROUND(SUM(f.total_amount)::numeric, 2) AS total_revenue
FROM fact_orders f
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.category
ORDER BY total_revenue DESC
LIMIT 10;

-- 3. Revenue by Region
SELECT 
    l.region,
    COUNT(f.order_id) AS total_orders,
    ROUND(SUM(f.total_amount)::numeric, 2) AS total_revenue
FROM fact_orders f
JOIN dim_location l ON f.location_id = l.location_id
GROUP BY l.region
ORDER BY total_revenue DESC;

-- 4. Monthly Revenue Trend (2023)
SELECT 
    t.month,
    TO_CHAR(MIN(t.order_date), 'Month') AS month_name,
    ROUND(SUM(f.total_amount)::numeric, 2) AS monthly_revenue
FROM fact_orders f
JOIN dim_time t ON f.time_id = t.time_id
WHERE t.year = 2023
GROUP BY t.month
ORDER BY t.month;

-- 5. Customer Segmentation by Total Spend
SELECT 
    c.customer_id,
    c.customer_name,
    ROUND(SUM(f.total_amount)::numeric, 2) AS lifetime_value,
    COUNT(f.order_id) AS total_orders,
    CASE 
        WHEN SUM(f.total_amount) >= 50000 THEN 'VIP'
        WHEN SUM(f.total_amount) >= 20000 THEN 'High Value'
        WHEN SUM(f.total_amount) >= 5000  THEN 'Mid Value'
        ELSE 'Low Value'
    END AS customer_segment
FROM fact_orders f
JOIN dim_customer c ON f.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY lifetime_value DESC
LIMIT 20;

-- 6. Discount Impact on Profit Margin
SELECT 
    discount,
    COUNT(*) AS total_orders,
    ROUND(AVG(total_amount)::numeric, 2) AS avg_order_value,
    ROUND(AVG(profit)::numeric, 2) AS avg_profit
FROM fact_orders
GROUP BY discount
ORDER BY discount;

-- 7. Top 5 Revenue Generating States
SELECT 
    l.state,
    ROUND(SUM(f.total_amount)::numeric, 2) AS total_revenue,
    COUNT(f.order_id) AS total_orders
FROM fact_orders f
JOIN dim_location l ON f.location_id = l.location_id
GROUP BY l.state
ORDER BY total_revenue DESC
LIMIT 5;

-- 8. Quarter over Quarter Revenue Growth
SELECT 
    t.year,
    t.quarter,
    ROUND(SUM(f.total_amount)::numeric, 2) AS quarterly_revenue,
    ROUND(SUM(f.total_amount)::numeric - LAG(SUM(f.total_amount)) 
        OVER (ORDER BY t.year, t.quarter), 2) AS qoq_growth
FROM fact_orders f
JOIN dim_time t ON f.time_id = t.time_id
GROUP BY t.year, t.quarter
ORDER BY t.year, t.quarter;