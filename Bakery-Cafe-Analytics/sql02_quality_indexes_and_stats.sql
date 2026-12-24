-- ============================================================================
-- File: 02_quality_indexes_and_stats.sql
-- Project: Bakery & Cafe Analytics (BakeryCafeDB)
-- Purpose: Data quality checks, reconciliation, covering indexes, and IO/TIME stats.
-- ============================================================================

-- Create covering non-clustered indexes to optimize filtering, joins, and aggregations, and enable IO/TIME statistics for benchmarking.
CREATE NONCLUSTERED INDEX IX_Orders_Status_Date_Branch
ON orders (order_status, order_date, branch_id)
INCLUDE (customer_id, employee_id, channel, total_amount);

CREATE NONCLUSTERED INDEX IX_Orders_CustomerID
ON orders (customer_id)
INCLUDE (order_date, order_status, total_amount);

CREATE NONCLUSTERED INDEX IX_OrderItems_ProductID
ON order_items (product_id)
INCLUDE (quantity, unit_price);

CREATE NONCLUSTERED INDEX IX_Customers_City
ON customers (city)
INCLUDE (gender, signup_date);

SET STATISTICS IO ON;   
SET STATISTICS TIME ON; 


-- 1 Test count
SELECT 'branches' AS TableName, COUNT(*) AS Row_Count FROM branches
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'employees', COUNT(*) FROM employees
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items;
