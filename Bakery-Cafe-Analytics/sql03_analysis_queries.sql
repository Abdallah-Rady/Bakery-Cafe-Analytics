-- ============================================================================
-- File: 03_analysis_queries.sql
-- Project: Bakery & Cafe Analytics (BakeryCafeDB)
-- Purpose: Core business analytics queries (Q1-Q34, deduplicated).
--          Note: Dispersion/IQR and A/B test queries live in 04_ab_testing_and_statistics.sql.
-- ============================================================================

USE BakeryCafeDB;
GO

-- Q1: ...

----- Q1: What are all products listed from highest to lowest price?
Select
product_name ,
category ,
Price
From products 
Order by Price Desc ;


----- Q2: What are the top 10 most expensive products in the menu?
Select TOP 10
product_name ,
Price
From products 
Order by Price Desc ;


-- Q3: Which hot drinks are priced at 90 or above?

Select
product_name ,
Price
From products 
Where category = 'Hot Drinks' and Price >= 90


-- Q4: Which products have "Croissant" or "Iced" in their name?
Select
* From products
Where product_name LIKE '%Croissant%'
	OR product_name LIKE '%Iced%' ;

----Q5 (Incomplete Customer Profiles):5
Select full_name ,
email ,
Year(signup_date) as [Yearly]
From customers
Where  Year(signup_date) = 2025 and email is null ;

-- Q6: What are the top 10 highest-value Delivery App orders placed in 2025?Select Top 10
total_amount ,
channel ,
YEAR(order_date) as [Yearly]
From orders Where channel = 'Delivery App' AND YEAR(order_date) = 2025;
 
-- Q7: How many customers have phone numbers starting with '011', names starting with 'Mohamed', or both?
  SELECT 
    SUM(CASE WHEN phone LIKE '011%' THEN 1 ELSE 0 END) AS Starts_With_011,
    SUM(CASE WHEN full_name LIKE N'محمد%' THEN 1 ELSE 0 END) AS Starts_With_Mohamed,
    SUM(CASE WHEN phone LIKE '011%' AND full_name LIKE N'محمد%' THEN 1 ELSE 0 END) AS Both_Conditions
FROM customers;

-- Q8: How are customers distributed across cities, ordered from highest to lowest count?Q8 


Select 
city ,
Count(*) as [Countper]  
From customers 
Group by city 
order by [Countper] Desc;

-- Q9: How do order count, total sales, and average order value compare across sales channels in 2025?Select 
COUNT(order_id) countly ,
SUM(total_amount) Totalsales ,
AVG(total_amount) Avrage,
channel 
From orders 
Where Year(order_date) = 2025
Group by channel
Order by Totalsales Desc;

---- Q10: Which product categories have at least 7 products, along with their product count and average price?

SELECT 
    category ,
    COUNT(product_id) AS [Product_Count],
    AVG(price) AS [Avg_Price]
FROM products
GROUP BY category
HAVING COUNT(product_id) >= 7 ;



-- Q11: Which customers have at least 100 completed orders, ranked by total revenue?Q11
SELECT 
    customer_id,
    COUNT(order_id) AS [Completed_Orders],
    SUM(total_amount) AS [Total_Revenue]
FROM orders
WHERE order_status = 'Completed'
GROUP BY customer_id
HAVING COUNT(order_id)>= 100
Order by [Total_Revenue] desc;

----Q12 
SELECT 
    o.order_id,
    CAST(o.order_date AS TIME) AS order_time,
    b.branch_name,
    COALESCE(c.full_name, 'Guest') AS customer_name,
    CASE 
        WHEN o.employee_id IS NULL THEN 'Delivery App'
        ELSE o.channel 
    END AS order_channel
FROM orders o
JOIN branches b 
    ON o.branch_id = b.branch_id
LEFT JOIN customers c 
    ON o.customer_id = c.customer_id
WHERE CAST(o.order_date AS DATE) = '2025-12-31'
ORDER BY order_time;

-- Q13: Which product categories generated the highest completed revenue and units sold in 2025?

SELECT 
    p.category AS Category,
    SUM(oi.quantity * oi.unit_price) AS Total_Revenue,
    SUM(oi.quantity) AS Total_Quantity
FROM products p
JOIN order_items oi 
    ON p.product_id = oi.product_id
JOIN orders ord 
    ON oi.order_id = ord.order_id
WHERE YEAR(ord.order_date) = 2025
  AND ord.order_status = 'Completed'
GROUP BY p.category
ORDER BY [Total_Revenue] DESC;

-- Q14: How do branches and areas rank by 2025 completed revenue, unique customers, and completed orders?Select b.city , b.area , 
SUM(ord.total_amount) AS Total_Revenue ,
COUNT (DISTINCT ord.customer_id) as countcustomers  ,
COUNT(ord.order_id) as compeletorder
from branches b
join orders ord
on ord.branch_id = b.branch_id
WHERE YEAR(ord.order_date) = 2025
  AND ord.order_status = 'Completed'
GROUP BY b.city , b.branch_name , b.area 
order by Total_Revenue desc ;


-- Q15: Who are the top 10 employees by completed order count and revenue in 2025?
Select top 10
full_name ,
b.area ,
COUNT(o.order_id) as compeletorde , 
SUM(o.total_amount) AS Total_Revenue
from orders o
join employees e 
on o.employee_id =e.employee_id
join branches b
on b.branch_id = o.branch_id
WHERE YEAR(o.order_date) = 2025
  AND o.order_status = 'Completed'
GROUP BY e.full_name , b.area , e.employee_id
order by Total_Revenue desc;




-- Q16: How many registered customers have never placed an order?Select 
COUNT(c.customer_id) AS Inactive_Customers
from customers c
LEFT JOIN orders o 
ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL



---- Q17: Who is each employee's manager (including employees with no manager assigned)?17
Select 
e.job_title ,
e.full_name ,
ISNULL(ee.full_name, 'No Manager') AS Manager_Name
from employees e 
left join employees ee
on e.manager_id = ee.employee_id ;


---- Q18: Which products are priced above the average price of their own category?
Select 
category , 
product_name , 
price
from products p1
Where price > (Select avg(p2.price) as [avg_pricr] from products p2
WHERE p2.category = p1.category) ;



-- Q19: How many completed orders in 2025 exceeded the 2025 completed average order value?SELECT 
    COUNT(order_id) AS Orders_2025
FROM orders
WHERE YEAR(order_date) = 2025
  AND order_status = 'Completed'
  AND total_amount > (
      SELECT AVG(total_amount)
      FROM orders
      WHERE YEAR(order_date) = 2025
        AND order_status = 'Completed'
  );



 

-- Q20: How many customers bought Breakfast Meals in completed orders without ever ordering Hot Drinks?SELECT 
    COUNT(customer_id) AS Breakfast_Only_Customers
FROM customers
WHERE customer_id IN (
    SELECT o.customer_id
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE p.category = 'Breakfast Meals'
      AND o.order_status = 'Completed'
)
AND customer_id NOT IN (
    SELECT o.customer_id
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE p.category = 'Hot Drinks'
      AND o.order_status = 'Completed'
      AND o.customer_id IS NOT NULL
);



-- Q21: Which products have never appeared in any order item?Select * 
from products
where product_id NOT IN (SELECT product_id FROM order_items	WHERE product_id IS NOT NULL)

---or Q21
SELECT 
    p.*
FROM products p
LEFT JOIN order_items oi 
    ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;




--- Q22: How do completed orders and revenue in 2025 break down across Morning, Afternoon, Evening, and Night?
Select 
Count(*) as [Counly] ,
SUM(total_amount) AS Total_Revenue ,
case
WHEN DATEPART(HOUR, order_date) BETWEEN 7 AND 11 THEN 'Morning'
WHEN DATEPART(HOUR, order_date) BETWEEN 12 AND 16 THEN 'Afternoon'
WHEN DATEPART(HOUR, order_date) BETWEEN 17 AND 20 THEN 'Evening'
else 'Night' 
end as timer
from orders
WHERE YEAR(order_date) = 2025 AND order_status = 'Completed'
Group by (case
WHEN DATEPART(HOUR, order_date) BETWEEN 7 AND 11 THEN 'Morning'
WHEN DATEPART(HOUR, order_date) BETWEEN 12 AND 16 THEN 'Afternoon'
WHEN DATEPART(HOUR, order_date) BETWEEN 17 AND 20 THEN 'Evening'
else 'Night'
end );


----Q23
Select 
COUNT(*) AS Total_Orders,
Sum(case when order_status = 'Completed' then 1 else 0 end) as [Complete] , 
ROUND(SUM(CASE WHEN order_status = 'Completed' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS Completed_Pct,
Sum(case when order_status = 'Refunded' then 1 else 0 end) as [refunded] ,
ROUND(SUM(CASE WHEN order_status = 'Refunded' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS Refunded_Pct,
Sum(case when order_status = 'Cancelled' then 1 else 0 end) as [refunded] ,
ROUND(SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS Cancelled_Pct
From orders Where YEAR(order_date) = 2025 ;

-- Q24: How are completed customers and revenue distributed across VIP, Regular, and Occasional spending tiers?
WITH Customer_Spending AS (
Select
SUM(total_amount) AS Total_Spent ,
customer_id
from orders
Where order_status = 'Completed'  
AND customer_id IS NOT NULL
GROUP BY customer_id ) 
Select
COUNT(customer_id) AS Customer_Count , 
SUM(Total_Spent) AS Total_Segment_Revenue ,
	CASE	
		WHEN Total_Spent >= 10000 THEN 'VIP' 
		WHEN Total_Spent between 2000 and 9999  THEN 'Regular'
		WHEN Total_Spent < 2000  THEN 'Occasional'

	end as ti
from Customer_Spending
GROUP BY (CASE	
		WHEN Total_Spent >= 10000 THEN 'VIP' 
		WHEN Total_Spent between 2000 and 9999 THEN 'Regular'
		WHEN Total_Spent < 2000  THEN 'Occasional'
	end)
;

-- Q25: What is the buyer count and average total spend per buyer by city for completed orders in 2025?WITH CustomerSpending AS (
    SELECT 
        c.customer_id,
        c.city,
        SUM(o.total_amount) AS customer_total_spend
    FROM customers c
    JOIN orders o 
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'Completed'
      AND YEAR(o.order_date) = 2025
    GROUP BY c.customer_id, c.city
)
SELECT 
    city,
    COUNT(customer_id) AS Buyers_Count,
    ROUND(AVG(customer_total_spend * 1.0), 2) AS Avg_Spend_Per_Buyer
FROM CustomerSpending
GROUP BY city
ORDER BY Avg_Spend_Per_Buyer DESC;


------- Q27: Which are the top 3 revenue-generating products in each category for 2025?
WITH rnk_a AS (
    SELECT 
        p.product_name,
        p.category,
        SUM(oi.quantity * oi.unit_price) AS Total_Revenue,
        DENSE_RANK() OVER (PARTITION BY p.category ORDER BY SUM(oi.quantity * oi.unit_price) DESC) AS rnk
    FROM products p
    JOIN order_items oi
        ON oi.product_id = p.product_id
    JOIN orders o
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'Completed' 
      AND YEAR(o.order_date) = 2025
    GROUP BY 
        p.category, 
        p.product_id, 
        p.product_name
)
SELECT 
    category,
    product_name,
    Total_Revenue,
    rnk
FROM rnk_a
WHERE rnk <= 3
ORDER BY category, rnk;
	
	
 --- Q28: What is each branch's revenue share and cumulative percentage of 2025 completed sales ?
 WITH TR AS (
 Select
 b.area , 
 branch_name ,
 b.branch_id ,
 sum(o.total_amount) as totalamount
 from branches b
 join orders o
 on b.branch_id = o.branch_id
where o.order_status = 'Completed' 
AND YEAR(o.order_date) = 2025
Group by b.area , branch_name ,
 b.branch_id  )
SELECT 
area,
branch_name,
branch_id,
totalamount AS Branch_Revenue,
ROUND(totalamount * 100.0 / SUM(totalamount) OVER(), 2) AS Pct_of_Total,
ROUND(SUM(totalamount) OVER(ORDER BY totalamount DESC) * 100.0 / SUM(totalamount) OVER(), 2) AS Cumulative_Pct
FROM TR
ORDER BY totalamount DESC;


------- Q29: Through which channel did customers place their very first completed order?
WITH rn AS (
SELECT    
*,
ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date ASC) AS rn
FROM orders
WHERE 
customer_id IS NOT NULL
AND order_status = 'Completed'
)
SELECT 
    channel,
    COUNT(customer_id) AS Customer_Count
FROM rn
WHERE rn = 1
GROUP BY channel
ORDER BY Customer_Count DESC;


--- Q30: What is the running total of daily completed revenue throughout 2025? 
WITH DailySales AS (
SELECT 
CAST(order_date AS DATE) AS Order_Day,
SUM(total_amount) AS Daily_Revenue
FROM orders
WHERE order_status = 'Completed'
AND YEAR(order_date) = 2025
GROUP BY CAST(order_date AS DATE)
)
SELECT 
Order_Day,
Daily_Revenue,
SUM(Daily_Revenue) OVER (ORDER BY Order_Day
ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS Running_Total
FROM DailySales
ORDER BY Order_Day;




---- Q31: What is the month-over-month revenue and growth rate across 2025?

SELECT 
    YEAR(order_date) AS Order_Year,
    MONTH(order_date) AS Order_Month,
    SUM(total_amount) AS Current_Month_Revenue,
    LAG(SUM(total_amount)) OVER (ORDER BY MONTH(order_date)) AS Last_Month_Revenue,
    ROUND((SUM(total_amount) - LAG(SUM(total_amount)) OVER (ORDER BY MONTH(order_date))) * 100.0 / LAG(SUM(total_amount)) OVER (ORDER BY MONTH(order_date)), 
    2) AS GrowthLast
FROM orders
WHERE order_status = 'Completed'
  AND YEAR(order_date) = 2025
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY Order_Month;


----Q32
With MONTHOVERSALES as(
Select 
Sum(total_amount) as totalsales ,
MONTH(order_date) as monthlast
from orders
where year(order_date) = 2025 and order_status = 'Completed'
Group by MONTH(order_date)
)
 
Select  
totalsales ,
monthlast ,
lag(totalsales ,1,0) over(Order by monthlast) as Last_Month_Revenue
from MONTHOVERSALES 

------Q32
SELECT 
    YEAR(order_date) AS Order_Year,
    MONTH(order_date) AS Order_Month,
    SUM(total_amount) AS Current_Month_Revenue,
    LAG(SUM(total_amount)) OVER (ORDER BY MONTH(order_date)) AS Last_Month_Revenue
FROM orders
WHERE order_status = 'Completed'
AND Year(order_date) = 2025
GROUP BY YEAR(order_date) , MONTH(order_date)
ORDER BY Order_Year, Order_Month;



---- Q33: On average, how many days pass between a customer's consecutive completed orders?
WITH OrderGaps AS (
SELECT 
customer_id,
 order_date,
LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date ASC) AS prev_order_date,
DATEDIFF(DAY, LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date ASC), order_date) AS days_between_orders
FROM orders WHERE order_status = 'Completed' AND customer_id IS NOT NULL)

SELECT 
ROUND(AVG(days_between_orders * 1.0), 2) AS Avg_Days_To_Reorder
FROM OrderGaps
WHERE days_between_orders IS NOT NULL;





--- Q34: How does annual completed revenue and YoY growth compare across years?
SELECT 
YEAR(order_date) AS Order_Year,
SUM(total_amount) AS Current_Year_Revenue,
LAG(SUM(total_amount)) OVER (ORDER BY YEAR(order_date)) AS Last_Year_Revenue,
ROUND( (SUM(total_amount) - LAG(SUM(total_amount)) OVER (ORDER BY YEAR(order_date)) ) * 100.0 / LAG(SUM(total_amount)) OVER (ORDER BY YEAR(order_date)), 
    2) AS YoY_Growth_Pct
FROM orders
WHERE order_status = 'Completed'
GROUP BY YEAR(order_date)
ORDER BY Order_Year;

