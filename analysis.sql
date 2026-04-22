-- Total sales
SELECT SUM(sales) AS total_sales,
	AVG(sales) AS avg_order_value
FROM sales;

-- Region wise sales
SELECT region, SUM(sales) AS total_sales
FROM sales
GROUP BY region
ORDER BY total_sales DESC;

-- Top 5 cities by sales
SELECT city, SUM(sales) AS total_sales
FROM sales
GROUP BY city
ORDER BY total_sales DESC
LIMIT 5;

-- Top 5 products by sales
SELECT product_name, SUM(sales) AS total_sales
FROM sales
GROUP BY product_name
ORDER BY total_sales DESC
LIMIT 5;

-- Monthly sales trend
SELECT 
	EXTRACT(YEAR FROM order_date) AS year,
    EXTRACT(MONTH FROM order_date) AS month,
    SUM(sales) AS total_sales
FROM sales
GROUP BY year, month
ORDER BY year, month;

