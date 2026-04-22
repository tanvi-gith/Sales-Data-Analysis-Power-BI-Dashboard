
--Customer dimension table
CREATE TABLE dim_customers as 
SELECT DISTINCT
customer_id,
customer_name,
segment
from sales;

--Product Dimension table
CREATE TABLE dim_products AS
SELECT
    ROW_NUMBER() OVER (
        ORDER BY product_id, product_name
    )                   AS product_key, 
    product_id,                          
    category,
    sub_category
FROM (
    SELECT DISTINCT 
        product_id, 
        product_name, 
        category, 
        sub_category
    FROM sales
) t;

--Location dimension table
CREATE TABLE dim_location AS
SELECT
    ROW_NUMBER() OVER (
        ORDER BY country, region, state, city, postal_code
    )                AS location_key,    -- surrogate key
    country,
    region,
    state,
    city,
    postal_code
FROM (
    SELECT DISTINCT
        country,
        region,
        state,
        city,
        postal_code
    FROM sales
) t;

--Date dimension table
CREATE TABLE dim_date AS
SELECT
    d::date AS full_date,
    EXTRACT(YEAR FROM d) AS year,
    EXTRACT(MONTH FROM d) AS month_num,
    TO_CHAR(d, 'Month') AS month_name,
    EXTRACT(QUARTER FROM d) AS quarter,
    TO_CHAR(d, 'Day') AS day_name
FROM generate_series(
    (SELECT MIN(order_date) FROM sales),
    (SELECT MAX(ship_date) FROM sales),
    '1 day'
) d;

--Fact sales table
CREATE TABLE fact_sales AS
SELECT
    s.row_id                                AS fact_id,
    s.order_id,
    s.order_date,
    s.ship_date,
    s.customer_id,
    p.product_key,                         
    s.sales
FROM sales s
JOIN dim_products p
    ON  s.product_id   = p.product_id
    AND s.product_name = p.product_name     
JOIN dim_location l
    ON  s.city        = l.city
    AND s.state       = l.state
    AND s.postal_code = l.postal_code

--Adding primary key 
ALTER TABLE dim_customerS
ADD PRIMARY KEY (customer_id);

ALTER TABLE dim_products 
ADD CONSTRAINT PK_products PRIMARY KEY (product_key);

ALTER TABLE dim_location
ADD CONSTRAINT PK_location PRIMARY KEY (location_key);

ALTER TABLE dim_date
ADD CONSTRAINT PK_date PRIMARY KEY (full_date);

--Adding foreign key
ALTER TABLE fact_sales ADD CONSTRAINT FK_product
    FOREIGN KEY (product_key)  REFERENCES dim_products(product_key);

ALTER TABLE fact_sales ADD CONSTRAINT FK_location
    FOREIGN KEY (location_key) REFERENCES dim_location(location_key);

ALTER TABLE fact_sales ADD CONSTRAINT FK_customer
    FOREIGN KEY (customer_id)  REFERENCES dim_customers(customer_id);

ALTER TABLE fact_sales ADD CONSTRAINT FK_order_date
    FOREIGN KEY (order_date)   REFERENCES dim_date(full_date);
