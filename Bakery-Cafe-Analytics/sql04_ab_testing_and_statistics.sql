-- ============================================================================
-- File: 04_ab_testing_and_statistics.sql
-- Project: Bakery & Cafe Analytics (BakeryCafeDB)
-- Purpose: Statistical dispersion (Range, IQR, STDEV, NTILE) and A/B tests.
--          Note: Sample A/B queries using 2023-01 windows are explicitly marked.
-- ============================================================================

USE BakeryCafeDB;
GO


-- What are the overall mean and median order amounts across all orders, both raw and with NULLs treated as zero?

Select DISTINCT
cast(AVG(total_amount) over() as decimal(18,2)) as [AVGG] ,
PERCENTILE_CONT(0.5) WITHIN GROUP  (Order by total_amount) Over() as [Median] ,
Round(AVG(Coalesce(total_amount ,0)) over() ,2) as [AVGG] ,
PERCENTILE_CONT(0.5) WITHIN GROUP  (Order by Coalesce(total_amount ,0)) Over() as [Median]
From orders ;


-- How do the average order amount, median order amount, and mean-median gap compare across sales channels?

WITH Stats AS (
SELECT 
channel ,
CAST(AVG(total_amount) OVER(Partition by channel) AS DECIMAL(18,2)) AS Avg_Raw,
PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY total_amount) OVER(Partition by channel) AS Median_Raw 
FROM orders)

SELECT channel , Avg_Raw, Median_Raw ,
(Avg_Raw - Median_Raw) as [Mean-Median Gap] 
FROM Stats
Group by channel , Avg_Raw, Median_Raw 
;



WITH Stats AS (
 SELECT 
 channel,
  COUNT(*) OVER (PARTITION BY channel) AS Order_Count,
  MIN(total_amount) OVER (PARTITION BY channel) AS Min_Amount,
  MAX(total_amount) OVER (PARTITION BY channel) AS Max_Amount,
  CAST(AVG(total_amount) OVER (PARTITION BY channel) AS DECIMAL(18,2)) AS Avg_Amount,
 PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY total_amount) OVER (PARTITION BY channel) AS Median_Amount
FROM orders
)
SELECT DISTINCT
 channel,
 Order_Count,
 Min_Amount,
 Max_Amount,
 Avg_Amount,
 Median_Amount,
    CAST(Avg_Amount - Median_Amount AS DECIMAL(18,2)) AS Mean_Median_Gap
FROM Stats
ORDER BY Order_Count DESC;


	
	-- How are orders distributed across Low, Mid, and High amount tiers (NTILE 3) within each sales channel, including order/revenue shares, min-max ranges, and the average-to-low-tier ratio?
WITH TieredOrders AS (
SELECT channel, total_amount ,
NTILE(3) OVER (PARTITION BY channel ORDER BY total_amount) AS Amount_Tier
FROM orders
WHERE total_amount IS NOT NULL 
),
TierStats AS (SELECT
channel, Amount_Tier,
  COUNT(*) AS Tier_Order_Count,
  CAST(AVG(total_amount) AS DECIMAL(18,2)) AS Tier_Avg_Amount,
  CAST(SUM(total_amount) AS DECIMAL(18,2)) AS Tier_Revenue,
  MIN(total_amount) AS Tier_Min,
  MAX(total_amount) AS Tier_Max
FROM TieredOrders
GROUP BY channel, Amount_Tier
),
ChannelTotals AS (SELECT
channel,
  SUM(Tier_Order_Count) AS Channel_Orders,
  SUM(Tier_Revenue) AS Channel_Revenue FROM TierStats GROUP BY channel
)
SELECT
    t.channel,
	CAST(
    t.Tier_Avg_Amount / NULLIF(FIRST_VALUE(t.Tier_Avg_Amount) OVER (PARTITION BY t.channel ORDER BY t.Amount_Tier), 0)
    AS DECIMAL(6,2)
) AS Avg_Vs_Low_Ratio,
    CASE t.Amount_Tier
        WHEN 1 THEN 'Low (Bottom Third)'
        WHEN 2 THEN 'Mid (Middle Third)'
        WHEN 3 THEN 'High (Top Third)'
    END AS Price_Tier,
    t.Tier_Order_Count,
  CAST(100.0 * t.Tier_Order_Count / NULLIF(c.Channel_Orders, 0) AS DECIMAL(5,2)) AS Share_Of_Orders_Pct,
    t.Tier_Avg_Amount,
  CAST(100.0 * t.Tier_Revenue / NULLIF(c.Channel_Revenue, 0) AS DECIMAL(5,2)) AS Share_Of_Revenue_Pct,
    t.Tier_Min,
	t.Tier_Max
FROM TierStats t
JOIN ChannelTotals c 
ON t.channel = c.channel
ORDER BY t.channel, t.Amount_Tier;





--------

Select DISTINCT
channel,
avg(total_amount) over (partition by channel) as Avgchannal ,
STDEVP(total_amount) over (partition by channel) as Std ,
max(total_amount) over (partition by channel)  - min(total_amount) over (partition by channel) as Rangedeal ,
PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY total_amount) OVER (PARTITION BY channel) - PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY total_amount) OVER (PARTITION BY channel) AS IQRDEAL 
From orders 
Where total_amount is not null
Group by channel ,total_amount  ;


WITH ChannelSpread AS (
    SELECT DISTINCT
        channel,
        CAST(AVG(total_amount) OVER (PARTITION BY channel) AS DECIMAL(18,2)) AS Avg_Channel,
        CAST(STDEV(total_amount) OVER (PARTITION BY channel) AS DECIMAL(18,2)) AS Std_Sample,
        MAX(total_amount) OVER (PARTITION BY channel)
            - MIN(total_amount) OVER (PARTITION BY channel) AS Range_Deal,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY total_amount) OVER (PARTITION BY channel)
            - PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY total_amount) OVER (PARTITION BY channel) AS IQR_Deal
    FROM orders
    WHERE total_amount IS NOT NULL
)
SELECT *
FROM ChannelSpread
ORDER BY channel;



 -- How do average order amount, population standard deviation, range, and IQR compare across sales channels?
SELECT DISTINCT
    channel,
 AVG(total_amount) OVER (PARTITION BY channel) AS Avg_Channel,
 STDEV(total_amount) OVER (PARTITION BY channel) AS Std_Sample,
 MAX(total_amount) OVER (PARTITION BY channel) - MIN(total_amount) OVER (PARTITION BY channel) AS Range_Deal,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY total_amount) OVER (PARTITION BY channel) 
	 - PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY total_amount) OVER (PARTITION BY channel) AS IQR_Deal
FROM orders
WHERE total_amount IS NOT NULL
ORDER BY channel;

 (ChannelSpread): -- Using a CTE, compute each sales channel's average, sample standard deviation, range, and IQR for non-null order amounts.

SELECT
    SUM(CASE WHEN channel = 'In-Store' THEN 1 ELSE 0 END) AS In_Store_N,
    SUM(CASE WHEN channel = 'Delivery App' THEN 1 ELSE 0 END) AS Delivery_App_N,
    SUM(CASE WHEN channel = 'Takeaway' THEN 1 ELSE 0 END) AS Takeaway_N,
    SUM(CASE WHEN channel = 'In-Store' THEN 1 ELSE 0 END) - SUM(CASE WHEN channel = 'Delivery App' THEN 1 ELSE 0 END) AS Diff_InStore_Vs_Delivery
FROM orders
WHERE total_amount IS NOT NULL;

-- Split January 2023 completed orders by even/odd customer_id (A vs. B) and test whether the difference in mean order value is statistically significant (z-score, 95% CI).

WITH ChannelCounts AS (
    SELECT
        channel,
        COUNT(*) AS Sample_Size,
        CAST(AVG(total_amount) AS DECIMAL(18,2)) AS Avg_Amount
    FROM orders
    WHERE total_amount IS NOT NULL
    GROUP BY channel
),
Ranked AS (
    SELECT
        channel,
        Sample_Size,
        Avg_Amount,
        SUM(Sample_Size) OVER () AS Total_Sample,
        LAG(Sample_Size) OVER (ORDER BY Sample_Size DESC, channel) AS Prev_Channel_Size,
        FIRST_VALUE(Sample_Size) OVER (ORDER BY Sample_Size DESC, channel) AS Largest_Channel_Size
    FROM ChannelCounts
)
SELECT
    channel,
    Sample_Size,
    CAST(100.0 * Sample_Size / NULLIF(Total_Sample, 0) AS DECIMAL(5,2)) AS Share_Pct,
    Sample_Size - Largest_Channel_Size AS Diff_Vs_Largest,
    Sample_Size - Prev_Channel_Size AS Diff_Vs_Prev,
    CAST(Sample_Size - AVG(CAST(Sample_Size AS FLOAT)) OVER () AS DECIMAL(10,1)) AS Diff_Vs_Channel_Avg,
    Avg_Amount
FROM Ranked
ORDER BY Sample_Size DESC, channel;


-- Randomly split Delivery App orders into Control and Treatment groups using NEWID() and compare sample size, AOV, and standard deviation.
WITH SplitGroups AS (
    SELECT
        customer_id,
        total_amount,
        CASE
            WHEN ABS(CHECKSUM(NEWID())) % 2 = 0 THEN 'A - Control'
            ELSE 'B - Treatment'
        END AS Test_Group
    FROM orders
    WHERE channel = 'Delivery App'
      AND total_amount IS NOT NULL
)
SELECT
    Test_Group,
    COUNT(*) AS Sample_Size,
    CAST(AVG(total_amount) AS DECIMAL(18,2)) AS Avg_Order_Value,
    CAST(STDEV(total_amount) AS DECIMAL(18,2)) AS Std_Dev
FROM SplitGroups
GROUP BY Test_Group;


: -----------A/B TESTING 
WITH assigned AS (
    SELECT
        customer_id,
        total_amount,
        CASE WHEN customer_id % 2 = 0 THEN 'A' ELSE 'B' END AS variant
    FROM orders
    WHERE order_status = 'Completed'
      AND order_date >= '2023-01-01'
      AND order_date <  '2023-02-01'
),
stats AS (
    SELECT
        variant,
        COUNT(*)                            AS n,
        AVG(CAST(total_amount AS FLOAT))    AS mean_amt,
        STDEV(CAST(total_amount AS FLOAT))  AS sd_amt
    FROM assigned
    GROUP BY variant
),
wide AS (
    SELECT
        MAX(CASE WHEN variant = 'A' THEN n        END) AS n_a,
        MAX(CASE WHEN variant = 'A' THEN mean_amt END) AS mean_a,
        MAX(CASE WHEN variant = 'A' THEN sd_amt   END) AS sd_a,
        MAX(CASE WHEN variant = 'B' THEN n        END) AS n_b,
        MAX(CASE WHEN variant = 'B' THEN mean_amt END) AS mean_b,
        MAX(CASE WHEN variant = 'B' THEN sd_amt   END) AS sd_b
    FROM stats
),
calc AS (
    SELECT
        *,
        mean_a - mean_b AS diff,
        SQRT( POWER(sd_a, 2) / n_a + POWER(sd_b, 2) / n_b ) AS se
    FROM wide
)
SELECT
n_a, n_b,
mean_a, mean_b, diff, se, diff / se AS z_score,
diff - 1.96 * se     AS ci_low,
diff + 1.96 * se     AS ci_high,
 CASE WHEN ABS(diff / se) > 1.96
     THEN 'Significant'
     ELSE 'Not significant' END AS verdict
FROM calc;
