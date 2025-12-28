-- find 10 highest revenue generating products
SELECT product_id,
       SUM(sale_price) AS sales
FROM df_orders
GROUP BY product_id
ORDER BY sales DESC
LIMIT 10;

-- find top 5 highest selling products in each region
WITH ranked_sales AS (
    SELECT 
        region,
        product_id,
        SUM(sale_price) AS sales,
        ROW_NUMBER() OVER (
            PARTITION BY region 
            ORDER BY SUM(sale_price) DESC
        ) AS rn
    FROM df_orders
    GROUP BY region, product_id
)
SELECT region, product_id, sales
FROM ranked_sales
WHERE rn <= 5;

-- find month over month growth comparison for 2022 and 2023 sales eg : jan 2022 vs jan 2023
SELECT
    MONTH(order_date) AS order_month,
    SUM(CASE WHEN YEAR(order_date) = 2022 THEN sale_price ELSE 0 END) AS sales_2022,
    SUM(CASE WHEN YEAR(order_date) = 2023 THEN sale_price ELSE 0 END) AS sales_2023
FROM df_orders
GROUP BY MONTH(order_date)
ORDER BY order_month;


-- for each category which month had highest sales 
SELECT
    category,
    order_year_month,
    sales
FROM (
    SELECT
        category,
        DATE_FORMAT(order_date, '%Y%m') AS order_year_month,
        SUM(sale_price) AS sales,
        ROW_NUMBER() OVER (
            PARTITION BY category
            ORDER BY SUM(sale_price) DESC
        ) AS rn
    FROM df_orders
    GROUP BY category, DATE_FORMAT(order_date, '%Y%m')
) t
WHERE rn = 1;




-- which sub category had highest growth by profit in 2023 compare to 2022
WITH cte AS (
    SELECT
        sub_category,
        YEAR(order_date) AS order_year,
        SUM(sale_price) AS sales
    FROM df_orders
    GROUP BY sub_category, YEAR(order_date)
),
cte2 AS (
    SELECT
        sub_category,
        SUM(CASE WHEN order_year = 2022 THEN sales ELSE 0 END) AS sales_2022,
        SUM(CASE WHEN order_year = 2023 THEN sales ELSE 0 END) AS sales_2023
    FROM cte
    GROUP BY sub_category
)
SELECT
    *,
    (sales_2023 - sales_2022) AS sales_growth
FROM cte2
ORDER BY sales_growth DESC
LIMIT 1;

