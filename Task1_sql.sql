CREATE TABLE CUST(
cust_id int,
county varchar(15),
age_rg varchar(10),
sig_date  date
);

copy cust
from 'C:\Program Files\PostgreSQL\17\data\File\CSV files\custt.csv' DELIMITER ',' CSV HEADER;
select * from cust

create table prd(
pro_id int,
pro_name varchar(35),
cateogry varchar (15),
brand varchar(15),
colour varchar(15),
size varchar (2),
cat_price decimal(5,2),
cot_price decimal(5,2),
gender varchar(10)
);

copy prd
from 'C:\Program Files\PostgreSQL\17\data\File\CSV files\prodd.csv'DELIMITER ',' CSV HEADER;

select * from prd

create table sales(
sale_id int,
channel varchar(25),
dis int,
tol_amo decimal(5,2),
sale_dte date,
cust_id int,
country varchar(15)
)

copy sales
from 'C:\Program Files\PostgreSQL\17\data\File\CSV files\saless.csv' delimiter ',' csv header;

select * from sales

create table stosalle (
item_id int,
sale_id int,
pro_id int,
quantity int,
org_price float,
unit_price float,
dis_app int,
dis_per text,
dis int,
item_total float,
sale_dt date,
channel varchar(25),
channel_cam varchar(30)
);
ALTER TABLE stosalle
ALTER COLUMN dis_app TYPE NUMERIC(6,2);



copy stosalle
from 'C:\Program Files\PostgreSQL\17\data\File\CSV files\stosell.csv' delimiter ',' csv header;
select * from stosalle

🔹 Multi-Table Revenue Analysis
-----------------------------------------------------------------------------------------------------------------------------
1. Total revenue, discount, items per customer

SELECT 
  c.cust_id,
  COALESCE(SUM(si.item_total), 0) AS total_revenue,
  COALESCE(SUM(si.dis_app), 0) AS total_discount,
  COALESCE(SUM(si.quantity), 0) AS total_items
FROM cust c
LEFT JOIN sales s 
  ON c.cust_id = s.cust_id
LEFT JOIN stosalle si 
  ON s.sale_id = si.sale_id
GROUP BY c.cust_id
ORDER BY total_revenue DESC;


SELECT * FROM cust;
SELECT * FROM sales;
select * from prd;
SELECT * FROM stosalle;


2. Top 5 customers per country (window function)

SELECT *FROM (
  SELECT 
    c.county,
    c.cust_id,
    SUM(si.item_total) AS revenue,
    RANK() OVER (PARTITION BY c.county ORDER BY SUM(si.item_total) DESC) AS rnk
  FROM cust c
  JOIN sales s ON c.cust_id = s.cust_id
  JOIN stosalle si ON s.sale_id = si.sale_id
  GROUP BY c.county, c.cust_id
) x
WHERE rnk <= 5;


3. Top 3 products per brand per month

SELECT *
FROM (
  SELECT 
    p.brand,
    DATE_TRUNC('month', s.sale_dte) AS month,
    p.pro_name,
    SUM(si.item_total) AS revenue,
    RANK() OVER (
      PARTITION BY p.brand, DATE_TRUNC('month', s.sale_dte)
      ORDER BY SUM(si.item_total) DESC
    ) AS rnk
  FROM sales s
  JOIN stosalle si ON s.sale_id = si.sale_id
  JOIN prd p ON si.pro_id = p.pro_id
  GROUP BY p.brand, month, p.pro_name
) t
WHERE rnk <= 3;


🔹 Profit & Margin Analysis
---------------------------------------------------------------------------------------------------------


4. Total profit per product

SELECT 
  p.pro_name,
  SUM(si.item_total - (si.quantity * p.cot_price)) AS total_profit
FROM stosalle si
JOIN prd p ON si.pro_id = p.pro_id
GROUP BY p.pro_name;


5. Products with negative profit and customers


SELECT 
  p.pro_name,
  p.cot_price,
  si.item_total,
  si.quantity,
  (si.item_total / si.quantity) AS sell_price
FROM stosalle si
JOIN prd p ON si.pro_id = p.pro_id

LIMIT 10;


6. Average profit margin per category and brand

SELECT 
  p.cateogry,
  p.brand,
  AVG(
    (si.item_total - (si.quantity * p.cot_price)) / si.item_total
  ) AS avg_margin
FROM stosalle si
JOIN prd p ON si.pro_id = p.pro_id
GROUP BY p.cateogry, p.brand;


7. Revenue and items per channel & campaign

SELECT 
  s.channel,
  si.channel_cam,
  SUM(si.item_total) AS revenue,
  SUM(si.quantity) AS items_sold
FROM sales s
JOIN stosalle si ON s.sale_id = si.sale_id
GROUP BY s.channel, si.channel_cam;


8. Most effective campaign per channel

SELECT *
FROM (
  SELECT 
    s.channel,
    si.channel_cam,
    SUM(item_total) / SUM(quantity) AS effectiveness,
    RANK() OVER (PARTITION BY 1 ORDER BY SUM(item_total)/SUM(quantity) DESC) rnk
  FROM sales s
  JOIN stosalle si ON s.sale_id = si.sale_id
  GROUP BY s.channel, si.channel_cam
) x
WHERE rnk = 1;

9. Rank channels per month by revenue

SELECT 
  DATE_TRUNC('month', s.sale_dte) AS month,
  s.channel,
  SUM(si.item_total) AS revenue,
  RANK() OVER (
    PARTITION BY DATE_TRUNC('month', s.sale_dte)
    ORDER BY SUM(si.item_total) DESC
  ) AS rank
FROM sales s
JOIN stosalle si ON s.sale_id = si.sale_id
GROUP BY month, s.channel;


🔹 Time-Series & Cohort Analysis
------------------------------------------------------------------------------------------------------------------------------

10. Monthly revenue growth (LAG)

SELECT 
  month,
  revenue,
  revenue - LAG(revenue) OVER (ORDER BY month) AS growth
FROM (
  SELECT 
    DATE_TRUNC('month', s.sale_dte) AS month,
    SUM(si.item_total) AS revenue
  FROM sales s
  JOIN stosalle si ON s.sale_id = si.sale_id
  GROUP BY month
) x;

11. New vs returning customers

SELECT 
  DATE_TRUNC('month', s.sale_dte) AS month,
  COUNT(DISTINCT CASE WHEN s.sale_dte = c.sig_date THEN c.cust_id END) AS new_customers,
  COUNT(DISTINCT CASE WHEN s.sale_dte > c.sig_date THEN c.cust_id END) AS returning_customers
FROM sales s
JOIN cust c ON s.cust_id = c.cust_id
GROUP BY month;

12. Average purchase frequency per cohort

SELECT 
  DATE_TRUNC('month', c.sig_date) AS cohort,
  AVG(purchase_count) AS avg_frequency
FROM (
  SELECT 
    c.cust_id,
    COUNT(s.sale_id) AS purchase_count
  FROM cust c
  JOIN sales s ON c.cust_id = s.cust_id
  GROUP BY c.cust_id
) x
JOIN cust c ON x.cust_id = c.cust_id
GROUP BY cohort;




🔹 Complex Conditional Aggregation
--------------------------------------------------------------------------------------------------------------------------

13. High / Medium / Low revenue customers

SELECT 
  cust_id,
  county,
  CASE 
    WHEN percentile <= 0.33 THEN 'Low'
    WHEN percentile <= 0.66 THEN 'Medium'
    ELSE 'High'
  END AS revenue_group
FROM (
  SELECT 
    c.cust_id,
    c.county,
    PERCENT_RANK() OVER (PARTITION BY c.county ORDER BY SUM(si.item_total)) AS percentile
  FROM cust c
  JOIN sales s ON c.cust_id = s.cust_id
  JOIN stosalle si ON s.sale_id = si.sale_id
  GROUP BY c.cust_id, c.county
) x;


alter table cust
rename column country to county;


14. VIP customers buying all products in a high-margin category


SELECT c.cust_id
FROM cust c
JOIN sales s ON c.cust_id = s.cust_id
JOIN stosalle si ON s.sale_id = si.sale_id
JOIN prd p ON si.pro_id = p.pro_id
WHERE p.cateogry = 'High Margin'
GROUP BY c.cust_id
HAVING COUNT(DISTINCT p.pro_id) =
       (SELECT COUNT(*) FROM prd WHERE cateogry = 'High Margin');

	   SELECT COUNT(*) 
FROM prd 
WHERE cateogry = 'High Margin';

15. Discounted revenue contribution per category

SELECT 
  p.cateogry,
  SUM(si.item_total) AS category_revenue,
  SUM(si.item_total) * 100.0 /
  SUM(SUM(si.item_total)) OVER () AS percentage_contribution
FROM stosalle si
JOIN prd p ON si.pro_id = p.pro_id
GROUP BY p.cateogry;




🔹 Nested CTEs
-----------------------------------------------------------------------------------------------------------------------

16. Pareto analysis (80% revenue)

WITH rev AS (
  SELECT 
    p.cateogry,
    p.pro_name,
    SUM(si.item_total) AS revenue
  FROM stosalle si
  JOIN prd p ON si.pro_id = p.pro_id
  GROUP BY p.cateogry, p.pro_name
),
cum AS (
  SELECT *,
    SUM(revenue) OVER (PARTITION BY cateogry ORDER BY revenue DESC) /
    SUM(revenue) OVER (PARTITION BY cateogry) AS cum_pct
  FROM rev
)
SELECT *
FROM cum
WHERE cum_pct <= 0.8;


18. Customers with 20% MoM quantity increase (recursive)

WITH monthly AS (
  SELECT 
    cust_id,
    DATE_TRUNC('month', sale_dte) AS month,
    SUM(quantity) AS qty
  FROM sales s
  JOIN stosalle si ON s.sale_id = si.sale_id
  GROUP BY cust_id, month
)
SELECT *
FROM (
  SELECT *,
    (qty - LAG(qty) OVER (PARTITION BY cust_id ORDER BY month)) * 1.0 /
     LAG(qty) OVER (PARTITION BY cust_id ORDER BY month) AS growth
  FROM monthly
) x
WHERE growth >= 0.2;


🔹 Advanced Window Functions
----------------------------------------------------------------------------------------------------------------------------------

19. Rank products by revenue per category per month


SELECT 
  cateogry,
  month,
  pro_name,
  RANK() OVER (PARTITION BY cateogry, month ORDER BY revenue DESC) AS rank
FROM (
  SELECT 
    p.cateogry,
    DATE_TRUNC('month', s.sale_dte) AS month,
    p.pro_name,
    SUM(si.item_total) AS revenue
  FROM sales s
  JOIN stosalle si ON s.sale_id = si.sale_id
  JOIN prd p ON si.pro_id = p.pro_id
  GROUP BY p.cateogry, month, p.pro_name
) x;

21. Moving average revenue (3 months)

SELECT 
  pro_id,
  month,
  AVG(revenue) OVER (
    PARTITION BY pro_id
    ORDER BY month
    ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
  ) AS moving_avg
FROM (
  SELECT 
    si.pro_id,
    DATE_TRUNC('month', s.sale_dte) AS month,
    SUM(si.item_total) AS revenue
  FROM sales s
  JOIN stosalle si ON s.sale_id = si.sale_id
  GROUP BY si.pro_id, month
) x;


🔹 Multi-Level Joins & Filtering
---------------------------------------------------------------------------------------------------------------------------

22. Customers buying >3 categories in last 6 months

SELECT c.cust_id
FROM cust c
JOIN sales s ON c.cust_id = s.cust_id
JOIN stosalle si ON s.sale_id = si.sale_id
JOIN prd p ON si.pro_id = p.pro_id
GROUP BY c.cust_id
HAVING COUNT(DISTINCT p.cateogry) > 3;


23. Products sold to ≥5 customers per month with high revenue


SELECT 
  pro_id,
  month,
  revenue
FROM (
  SELECT 
    si.pro_id,
    DATE_TRUNC('month', s.sale_dte) AS month,
    COUNT(DISTINCT s.cust_id) AS customers,
    SUM(si.item_total) AS revenue
  FROM sales s
  JOIN stosalle si ON s.sale_id = si.sale_id
  GROUP BY si.pro_id, month
) x
WHERE customers >= 5
  AND revenue > 1000;

 24. Top-selling product per channel per campaign (with quantity & revenue)
 
 
 SELECT 
  channel,
  channel_cam,
  pro_id,
  total_qty,
  total_revenue
FROM (
  SELECT 
    s.channel,
    si.channel_cam,
    si.pro_id,
    SUM(si.quantity) AS total_qty,
    SUM(si.item_total) AS total_revenue,
    ROW_NUMBER() OVER (
      PARTITION BY s.channel, si.channel_cam
      ORDER BY SUM(si.quantity) DESC
    ) AS rn
  FROM sales s
  JOIN stosalle si ON s.sale_id = si.sale_id
  GROUP BY s.channel, si.channel_cam, si.pro_id
) x
WHERE rn = 1;


25. Customers who bought more than one product from the same brand

SELECT 
  c.cust_id,
  p.brand,
  COUNT(DISTINCT si.pro_id) AS products_bought,
  SUM(si.item_total) AS total_revenue,
  SUM(si.dis_app) AS total_discount
FROM cust c
JOIN sales s ON c.cust_id = s.cust_id
JOIN stosalle si ON s.sale_id = si.sale_id
JOIN prd p ON si.pro_id = p.pro_id
GROUP BY c.cust_id, p.brand
HAVING COUNT(DISTINCT si.pro_id) > 1
ORDER BY total_revenue DESC;
























