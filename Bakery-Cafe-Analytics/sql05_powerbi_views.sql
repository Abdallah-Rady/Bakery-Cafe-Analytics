-- ============================================================================
-- File: 05_powerbi_views.sql
-- Project: Bakery & Cafe Analytics (BakeryCafeDB)
-- Purpose: Final reporting views for Power BI semantic modeling.
-- ============================================================================

USE BakeryCafeDB;
GO


-- Q35 (View - sales_detail): Build a line-item sales view joining completed orders, items, products, and branches with time attributes.CREATE OR ALTER VIEW sales_detail AS
CREATE OR ALTER VIEW View - View - sales_detail AS (
  SELECT 
    o.order_id,
    CAST(o.order_date AS DATE) AS order_day,
    DATEPART(HOUR, o.order_date) AS order_hour,
    o.customer_id,
    b.branch_name,
    b.city,
    o.channel,
    o.payment_method,
    p.category,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    (oi.quantity * oi.unit_price) AS line_revenue
FROM orders o
JOIN order_items oi 
    ON o.order_id = oi.order_id
JOIN products p 
    ON oi.product_id = p.product_id
JOIN branches b 
    ON o.branch_id = b.branch_id
WHERE o.order_status = 'Completed';
)


-- Q36 (View - vw_monthly_kpis): Create a monthly KPI view tracking completed orders, unique customers, revenue, and AOV.CREATE OR ALTER VIEW dbo.vw_monthly_kpis AS
CREATE OR ALTER VIEW View - View - vw_monthly_kpis AS(
  SELECT 
    YEAR(order_date) AS order_year,
    MONTH(order_date) AS order_month,
    COUNT(order_id) AS completed_orders,
    COUNT(DISTINCT customer_id) AS unique_customers,
    SUM(total_amount) AS total_revenue,
    ROUND(AVG(total_amount * 1.0), 2) AS avg_order_value
FROM orders
WHERE order_status = 'Completed'
GROUP BY YEAR(order_date), MONTH(order_date);
)

-- Q37 (View - vw_customer_360): Create a customer 360 view with recency (days since last order), frequency, monetary value, and segmentation.CREATE OR ALTER VIEW dbo.vw_customer_360 AS 
CREATE OR ALTER VIEW View - vw_customer_360 AS (SELECT 
c.customer_id,
c.full_name,
c.gender,
c.city,
COUNT(o.order_id) AS completed_orders,
SUM(o.total_amount) AS total_revenue,
MAX(CAST(o.order_date AS DATE)) AS last_order_date,
DATEDIFF(DAY, MAX(CAST(o.order_date AS DATE)), '2026-01-01') AS days_since_last_order,
	CASE 
        WHEN SUM(o.total_amount) >= 2000 OR COUNT(o.order_id) >= 10 THEN 'VIP'
        WHEN SUM(o.total_amount) >= 500  OR COUNT(o.order_id) >= 3  THEN 'Regular'
        ELSE 'Occasional'
    END AS customer_segment
FROM customers c
JOIN orders o 
ON c.customer_id = o.customer_id
WHERE o.order_status = 'Completed'
GROUP BY 
c.customer_id,
c.full_name,
c.gender,
c.city;
(

-- Branch Performance View (vw_branch_performance): Rank branches by annual completed revenue using window functions.

CREATE OR ALTER VIEW dbo.vw_branch_performance AS
SELECT 
    b.branch_id,
    b.branch_name,
    b.city,
    YEAR(o.order_date) AS order_year,
    COUNT(o.order_id) AS completed_orders,
    SUM(o.total_amount) AS total_revenue,
    RANK() OVER (
        PARTITION BY YEAR(o.order_date) 
        ORDER BY SUM(o.total_amount) DESC
    ) AS revenue_rank
FROM branches b
JOIN orders o 
    ON b.branch_id = o.branch_id
WHERE o.order_status = 'Completed'
GROUP BY 
    b.branch_id,
    b.branch_name,
    b.city,
    YEAR(o.order_date);
