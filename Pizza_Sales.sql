select * from dbo.pizza_sales

--Total Revenue
SELECT FORMAT(SUM(total_price), 'C', 'en-US') AS Total_revenue
FROM dbo.pizza_sales;

--Total orders placed
SELECT COUNT(DISTINCT order_id) AS Total_orders_placed 
FROM dbo.pizza_sales 

--Highest priced pizza
SELECT TOP 1 pizza_name, pizza_size, unit_price 
FROM dbo.pizza_sales 
ORDER BY unit_price DESC;

--Common pizza sizes ordered
SELECT pizza_size, SUM(quantity) AS Common_pizza_sizes_ordered
FROM dbo.pizza_sales
GROUP BY pizza_size
ORDER BY Common_pizza_sizes_ordered DESC;

--Top 5 ordered pizza types
SELECT TOP 5 pizza_name, SUM(quantity) AS Top_5_ordered_pizza_types
FROM dbo.pizza_sales
GROUP BY pizza_name
ORDER BY Top_5_ordered_pizza_types DESC;

--Distribution of orders by hour
SELECT DATEPART(HOUR, order_time) AS Order_hour, COUNT (DISTINCT order_id) AS Total_orders
FROM dbo.pizza_sales
GROUP BY DATEPART(HOUR, order_time)
ORDER BY Order_hour;

--Category-wise revenue by percentage
SELECT pizza_category, SUM(total_price) AS Category_revenue,
CONCAT(CAST(100.0 * SUM(total_price) / SUM(SUM(total_price)) OVER () AS DECIMAL(5,2)), '%') AS Percentage_of_category_revenue
FROM dbo.pizza_sales
GROUP BY pizza_category
ORDER BY SUM(total_price) DESC;

--Inserting a new date column with (date) datatype
ALTER TABLE dbo.pizza_sales ADD order_date_new DATE;
GO

UPDATE dbo.pizza_sales
SET order_date_new = CASE
        WHEN order_date LIKE '%/%' THEN TRY_CONVERT(DATE, order_date, 103)
        ELSE TRY_CONVERT(DATE, order_date, 105)
    END;

--Cummulative revenue over time
WITH monthly AS (
    SELECT DATEFROMPARTS(YEAR(order_date_new), MONTH(order_date_new), 1) AS Month_start,
           SUM(total_price) AS Monthly_revenue
    FROM dbo.pizza_sales
    GROUP BY DATEFROMPARTS(YEAR(order_date_new), MONTH(order_date_new), 1)
)
SELECT Month_start,
       Monthly_revenue,
       SUM(Monthly_revenue) OVER (ORDER BY Month_start ROWS UNBOUNDED PRECEDING) AS Cumulative_revenue
FROM monthly
ORDER BY Month_start;

--Ranking with windows function
WITH pizza_revenue AS (
    SELECT pizza_category, pizza_name, SUM(total_price) AS revenue
    FROM dbo.pizza_sales
    GROUP BY pizza_category, pizza_name
)
SELECT pizza_category, pizza_name, revenue, Ranks
FROM (
    SELECT pizza_category, pizza_name, revenue,
           RANK() OVER (PARTITION BY pizza_category ORDER BY revenue DESC) AS Ranks
    FROM pizza_revenue
) ranked
WHERE Ranks <= 3
ORDER BY pizza_category, Ranks;

