USE Superstore;

-- ============================================================================================

-- БЛОК 0. Проверка данных/BLOCK 0. Data verification
-- В скобках будет дано значение из Эксель/The value from Excel will be given in brackets


-- 0.1 Количество строк в таблице/Number of rows in the table

SELECT COUNT(row_id) AS rows_count FROM orders;

-- Результат/Result = 9994 (9994)


-- 0.2 Количество уникальных заказов/Number of unique orders

SELECT COUNT(DISTINCT order_id) AS unique_orders FROM orders;

-- Результат/Result = 5009 (5009)


-- 0.3 Количество уникальных клиентов/ Number of unique customers

SELECT COUNT(DISTINCT customer_name) AS unique_customers FROM orders;

-- Результат/Result = 793 (793)


-- 0.4 Количество уникальных товаров/Number of unique products

SELECT COUNT(DISTINCT product_name) AS uniqe_products FROM orders;

-- Результат/Result = 1850 (1850)


-- 0.5 Количество уникальных городов и штатов/Number of unique cities and states

SELECT COUNT(DISTINCT city) AS unique_cities, COUNT(DISTINCT state) AS unique_states FROM orders;

-- Результат/Result = 531 (531) [Города/Cities]; 49 (49) [Штаты/States]


-- 0.6 Общая сумма продаж/Total sales

SELECT SUM(sales) AS total_sales, SUM(profit) AS total_profit, SUM(quantity) AS total_quantity FROM orders;

-- Результат/Result = 2,297,200.86 (2,297,200.86) [Сумма продаж/Total sales]; 286,397.02 (286,397.02) [Сумма выручки/Total profit]; 37,873 (37,873) [Количество проданных товаров/Number of sold items]


-- 0.7 Минимальная и максимальная дата заказа/Minimum and maximum order date

SELECT MIN(order_date) AS min_order_date, MAX(order_date) AS max_order_date FROM orders;

-- Результат/Result [Месяц/День/Год; Month/Day/Year] = 01/03/2014 (01/03/2014) [Минимальная дата заказа/Minimum order date]; 12/30/2017 (12/30/2017) [Максимальная дата заказа/Maximum order date]


-- 0.8 Количество 'NULL' значений в столбцах продажи, выручка, скидка и дата доставки/Number of 'NULL' values ​​in the sales, profit, discount, and ship date columns

SELECT COUNT(*)                    AS total_rows,
       COUNT(*) - COUNT(sales)     AS null_sales,
       COUNT(*) - COUNT(profit)    AS null_profit,
       COUNT(*) - COUNT(discount)  AS null_discount,
       COUNT(*) - COUNT(ship_date) AS null_ship_date
FROM orders;

-- Результат/Result = 9994; 0; 0; 0; 0


-- ============================================================================================

-- БЛОК 1. Продажи и прибыль по месяцам (срез по году)/Sales and profit by month (year slicer)

-- 1.1 Продажи и прибыль по месяцам за 2017 год/Sales and profit by month for 2017

SELECT IF(GROUPING(m), 'Total', m) AS month,
       ROUND(SUM(sales), -2)  AS sales,
       ROUND(SUM(profit), -2) AS profit
FROM (
    SELECT MONTH(order_date) AS m, sales, profit
    FROM orders
    WHERE YEAR(order_date) = 2017
) AS t
GROUP BY m WITH ROLLUP;

-- Результат сошелся с эксель/The result matched with Excel
 

 -- 1.2 Продажи и прибыль по всем годам и месяцам, отсортировано по году и месяцу/Sales and profits for all years and months, sorted by year and month

SELECT IF(GROUPING(y), 'All Years', y) AS year,
       IF(GROUPING(m), 'All Month', m) AS month,
       ROUND(SUM(sales), -2)  AS sales,
       ROUND(SUM(profit), -2) AS profit
FROM (
    SELECT YEAR(order_date) AS y, MONTH(order_date) AS m, sales, profit
    FROM orders
) AS t
GROUP BY y, m WITH ROLLUP;

-- Результат сошелся с эксель/The result matched with Excel


-- 1.3 Годовые итоги: продажи, прибыль, число заказов, маржа в процентах/Annual results: sales, profit, number of orders, margin percentage

SELECT  YEAR(order_date) AS year, 
        ROUND(SUM(sales), -2) AS sales_by_year, 
        ROUND(SUM(profit), -2) AS profit_by_year,
        COUNT(DISTINCT(order_id)) AS count_unique_orders,
        ROUND(SUM(profit)/SUM(sales)*100, 2) AS 'margin, %'
FROM orders
GROUP BY YEAR(order_date)
ORDER BY YEAR(order_date);

-- Результат сошелся с эксель/The result matched with Excel


-- ============================================================================================

-- БЛОК 2. Категории и подкатегории/Categories and subcategories

-- 2.1 Продажи, прибыль и количество единиц по категориям/Sales, profit and number of quantity by category

SELECT IF(GROUPING(cat), 'Total', cat) AS category,
       ROUND(SUM(sales), -2)  AS sales,
       ROUND(SUM(profit), -2) AS profit,
       SUM(quantity) AS total_quantity
FROM (
    SELECT category AS cat, sales, profit, quantity
    FROM orders
) AS t
GROUP BY cat WITH ROLLUP;

-- Результат сошелся с эксель/The result matched with Excel


-- 2.2 Продажи, прибыль и количество единиц по подкатегориям вместе с категорией/Sales, profit and number of quantity by subcategory along with category

SELECT IF(GROUPING(cat), 'Total_category', cat) AS category,
       IF(GROUPING(sub_cat), 'Total_sub_category', sub_cat) AS sub_category, 
       ROUND(SUM(sales), -2)  AS sales,
       ROUND(SUM(profit), -2) AS profit,
       SUM(quantity) AS total_quantity
FROM (
    SELECT category AS cat, sub_category AS sub_cat, sales, profit, quantity
    FROM orders
) AS t
GROUP BY cat, sub_cat WITH ROLLUP;

-- Результат сошелся с эксель/The result matched with Excel


-- 2.3 Подкатегории с отрицательной общей прибылью/Subcategories with negative total profit

SELECT category,
       sub_category, 
       ROUND(SUM(sales), -2)  AS sales,
       ROUND(SUM(profit), -2) AS profit,
       SUM(quantity) AS total_quantity
FROM orders
GROUP BY category, sub_category
HAVING SUM(profit)<0;

-- Результат сошелся с эксель/The result matched with Excel


-- ============================================================================================

-- БЛОК 3. Топ-10 прибыльных и убыточных товаров/Top 10 Profitable and Losing Products

-- 3.1 Топ-10 товаров по прибыли/Top 10 Products by Profit

SELECT product_name, ROUND(SUM(profit), -2) AS all_year_profit FROM orders
GROUP BY product_name
ORDER BY SUM(profit) DESC
LIMIT 10;

-- Результат сошелся с эксель/The result matched with Excel


-- 3.2 Топ-10 самых убыточных товаров/Top 10 Loss-Making Products

SELECT product_name, ROUND(SUM(profit), -2) AS all_year_profit FROM orders
GROUP BY product_name
ORDER BY SUM(profit)
LIMIT 10;

-- Результат сошелся с эксель/The result matched with Excel


-- 3.3 10 самых прибыльных и самых убыточных товаров/10 Most Profitable and Most Loss-Making Products

(
    SELECT 'Топ-10 товаров по прибыли/Top 10 Products by Profit' AS product_name, NULL AS all_year_profit, 1 AS sort_order
)
UNION ALL
(
    SELECT product_name, ROUND(SUM(profit), -2) AS all_year_profit, 2 AS sort_order 
    FROM orders
    GROUP BY product_name
    ORDER BY SUM(profit) DESC
    LIMIT 10
)
UNION ALL
(
    SELECT 'Топ-10 самых убыточных товаров/Top 10 Loss-Making Products' AS product_name, NULL AS all_year_profit, 3 AS sort_order
)
UNION ALL
(
    SELECT product_name, ROUND(SUM(profit), -2) AS all_year_profit, 4 AS sort_order 
    FROM orders
    GROUP BY product_name
    ORDER BY SUM(profit) ASC
    LIMIT 10
)
ORDER BY sort_order, all_year_profit DESC;

-- Результат сошелся с эксель/The result matched with Excel


-- ============================================================================================

-- БЛОК 4. Карты по штатам/Maps by state

-- 4.1 Продажи и прибыль по штатам, отсортированные по продажам/Sales and profit by state, sorted by sales

SELECT state, ROUND(SUM(sales), -2) AS all_year_sales, ROUND(SUM(profit), -2) AS all_year_profit
FROM orders 
GROUP BY state
ORDER BY SUM(sales) DESC;

-- Результат сошелся с эксель/The result matched with Excel


-- 4.2 5 штатов с наибольшей и 5 с наименьшей прибылью/5 states with the highest and 5 with the lowest profit

(
    SELECT '5 штатов с наибольшей прибылью/5 States with the Highest Profit' AS state, 
            NULL AS all_year_sales, 
            NULL AS all_year_profit, 
            1 AS sort_order
)
UNION ALL
(
    SELECT  state, 
            ROUND(SUM(sales), -2) AS all_year_sales, 
            ROUND(SUM(profit), -2) AS all_year_profit, 
            2 AS sort_order 
    FROM orders
    GROUP BY state
    ORDER BY SUM(profit) DESC
    LIMIT 5
)
UNION ALL
(
    SELECT '5 штатов с наименьшей прибылью/5 States with the Lowest Profit' AS state, 
            NULL AS all_year_sales, 
            NULL AS all_year_profit, 
            3 AS sort_order
)
UNION ALL
(
    SELECT  state, 
            ROUND(SUM(sales), -2) AS all_year_sales, 
            ROUND(SUM(profit), -2) AS all_year_profit, 
            4 AS sort_order 
    FROM orders
    GROUP BY state
    ORDER BY SUM(profit) ASC
    LIMIT 5
)
ORDER BY sort_order, all_year_profit DESC;

-- Результат сошелся с эксель/The result matched with Excel


-- 4.3 Штаты с отрицательной прибылью/States with negative profit

 SELECT state, 
        ROUND(SUM(sales), -2) AS all_year_sales, 
        ROUND(SUM(profit), -2) AS all_year_profit 
FROM orders
GROUP BY state
HAVING SUM(profit)<0
ORDER BY SUM(profit);

-- Результат сошелся с эксель/The result matched with Excel


-- ============================================================================================

-- БЛОК 5. Скидка и прибыль/Discount and profit

-- 5.1 Средняя прибыль и количество строк по каждому уровню скидки/Average profit and number of rows for each discount level

SELECT discount, ROUND(AVG(profit),2) AS avg_profit, COUNT(discount) AS number_of_discounts
FROM orders
GROUP BY discount
ORDER BY discount;

-- Результат сошелся с эксель/The result matched with Excel


-- 5.2 Группы скидок/Discount groups

SELECT 
    CASE 
        WHEN discount = 0 THEN 'without_discount'
        WHEN discount > 0 AND discount <= 0.20 THEN 'below_20%'
        WHEN discount > 0.20 AND discount <= 0.40 THEN '20–40%'
        WHEN discount > 0.40 THEN 'above_40%'
    END AS discount_group,
    COUNT(*) AS row_count,                   
    ROUND(SUM(profit), 1) AS total_profit,   
    ROUND(AVG(profit), 2) AS avg_profit      
FROM orders
GROUP BY 
    CASE 
        WHEN discount = 0 THEN 'without_discount'
        WHEN discount > 0 AND discount <= 0.20 THEN 'below_20%'
        WHEN discount > 0.20 AND discount <= 0.40 THEN '20–40%'
        WHEN discount > 0.40 THEN 'above_40%'
    END
ORDER BY 
    MIN(discount);



-- 5.3 Порог скидки, при котором средняя прибыль становится отрицательной (по результату 5.1)/Discount threshold at which average profit becomes negative (based on result 5.1)

/* Вывод/Conclusion (B19):
Средняя прибыль положительна при скидках до 20% (+24.70) и становится отрицательной
при 30% (-45.68). Любая скидка выше 20% в среднем убыточна. Строки со скидкой
выше 20% (около 14% таблицы) дают порядка -135 тыс. прибыли, самый большой
суммарный убыток приходится на скидки 70% и 80%.
Average profit is positive up to a 20% discount (+24.70) and negative from 30%
(-45.68). Any discount above 20% is loss-making on average. Rows with discounts
above 20% (about 14% of the table) account for roughly -135K profit; the largest
total loss comes from the 70% and 80% discount levels. */


-- ============================================================================================

-- БЛОК 6. Сегменты клиентов/Customer segments

-- 6.1 Продажи, прибыль и число клиентов по сегментам/Sales, profit and number of customers by segment

SELECT  segment, 
        ROUND(SUM(sales), -2) AS sum_sales, 
        ROUND(SUM(profit), -2) AS sum_profit, 
        COUNT(DISTINCT(customer_id)) AS count_customers
FROM orders
GROUP BY segment;

-- Результат сошелся с эксель/The result matched with Excel


-- 6.2 Средний чек по сегментам/Average check by segment

SELECT  segment, 
        ROUND((SUM(sales)/COUNT(DISTINCT(order_id))),2) AS avg_bill_by_segment, 
        ROUND(AVG(sales), 2) AS avg_sales
FROM orders
GROUP BY segment;

-- Результат сошелся с эксель/The result matched with Excel


-- ============================================================================================

-- БЛОК 7. Способы доставки/Shipping modes

-- 7.1 Количество заказов, продажи и прибыль для каждого способа доставки/Number of orders, sales and profit for each ship mode

SELECT  ship_mode, 
        COUNT(*) AS count_lines, 
        ROUND(SUM(sales), -2) AS sum_sales, 
        ROUND(SUM(profit), -2) AS sum_profit
FROM orders
GROUP BY ship_mode
ORDER BY 
    CASE ship_mode
        WHEN 'same day' THEN 1
        WHEN 'first class' THEN 2
        WHEN 'second class' THEN 3
        WHEN 'standard class' THEN 4
    END ASC;

-- Результат сошелся с эксель/The result matched with Excel


-- 7.2 Среднее число дней доставки по способам/Average number of shipping days by ship mode

SELECT ship_mode, ROUND(AVG(DATEDIFF(ship_date, order_date)), 1) AS avg_shipping_days FROM orders
GROUP BY ship_mode
ORDER BY 
    CASE ship_mode
        WHEN 'same day' THEN 1
        WHEN 'first class' THEN 2
        WHEN 'second class' THEN 3
        WHEN 'standard class' THEN 4
    END ASC;

-- Результат сошелся с эксель/The result matched with Excel


-- 7.3 Доля каждого способа доставки в общем числе заказов в процентах/The share of each ship_mode in the total number of orders as a percentage

SELECT  ship_mode,
        COUNT(DISTINCT(order_id)) AS total_orders,
        ROUND(100*COUNT(DISTINCT(order_id))/(SELECT COUNT(DISTINCT(order_id)) FROM orders), 2) AS share_ship_mode
FROM orders
GROUP BY ship_mode
ORDER BY 
    CASE ship_mode
        WHEN 'same day' THEN 1
        WHEN 'first class' THEN 2
        WHEN 'second class' THEN 3
        WHEN 'standard class' THEN 4
    END ASC;


-- 7.4 Способ доставки с самыми долгими и самыми быстрыми поставками/The shipping method with the longest and fastest deliveries

WITH shipping_days_table AS (
    SELECT  region, ship_mode,
            ROUND(AVG(DATEDIFF(ship_date, order_date)), 2) AS avg_ship_days
    FROM orders
    GROUP BY region, ship_mode
),
rank_table AS (
    SELECT  *,
            RANK() OVER (PARTITION BY region ORDER BY avg_ship_days DESC) AS r_max,
            RANK() OVER (PARTITION BY region ORDER BY avg_ship_days ASC) AS r_min
    FROM shipping_days_table
)
SELECT  region, ship_mode, avg_ship_days,
        CASE
            WHEN r_max = 1 
            THEN 'longest' 
            ELSE 'fastest' 
        END AS fastest_or_longest_mode
FROM rank_table
WHERE r_max = 1 OR r_min = 1
ORDER BY region;

-- Результат сошелся с эксель/The result matched with Excel


-- ============================================================================================

-- БЛОК 8. ABC-анализ (Парето)/ABC analysis (Pareto)

-- 8.1 Продажи по каждому товару/Sales for each product

WITH t1 AS (
    SELECT  product_name, 
            SUM(sales) AS sum_sales, 
            SUM(profit) AS sum_profit
    FROM orders
    GROUP BY product_name
),
t2 AS (
    SELECT  product_name,
            sum_sales,
            sum_profit,
            (SUM(sum_sales) OVER (ORDER BY sum_sales DESC, product_name))/SUM(sum_sales) OVER () AS cum_share
    FROM t1
),
t3 AS (
    SELECT *,
        CASE
        WHEN cum_share < 0.8 THEN 'A'
        WHEN cum_share >= 0.8 AND cum_share < 0.95 THEN 'B'
        ELSE 'C' END AS grp
    FROM t2
)
SELECT  grp,
        COUNT(*) AS products,
        ROUND(100 * COUNT(*)/SUM(COUNT(*)) OVER (), 2) AS products_share_pct,
        ROUND(SUM(sum_sales), -2) AS grp_sales,
        ROUND(100 * SUM(sum_sales)/SUM(SUM(sum_sales)) OVER (), 2) AS sales_share_pct,
        ROUND(SUM(sum_profit), -2) AS grp_profit
FROM t3        
GROUP BY grp
ORDER BY grp;

-- Результат сошелся с эксель/The result matched with Excel


-- 8.2 Доля товара в общих продажах в процентах/Product share in total sales as a percentage

WITH t1 AS (
    SELECT  product_name, 
            SUM(sales) AS sum_sales
    FROM orders
    GROUP BY product_name
)
SELECT product_name, ROUND(sum_sales, -2) AS total_sales, ROUND(100 * sum_sales/(SUM(sum_sales) OVER()), 4) AS product_share_prct
FROM t1
ORDER BY sum_sales DESC;

-- Результат сошелся с эксель/The result matched with Excel


-- 8.3 Накопительная доля при сортировке товаров по убыванию продаж/Cumulative share when sorting products in descending order of sales

WITH t1 AS (
    SELECT  product_name, 
            SUM(sales) AS sum_sales
    FROM orders
    GROUP BY product_name
),
t2 AS (
SELECT product_name, sum_sales, ROUND(100 * sum_sales/(SUM(sum_sales) OVER()), 4) AS product_share_prct
FROM t1
)
SELECT  product_name, ROUND(sum_sales, -2) AS total_sales, product_share_prct,
        SUM(product_share_prct) OVER (ORDER BY sum_sales DESC, product_name) AS cum_share
FROM t2
ORDER BY sum_sales DESC;

-- Результат сошелся с эксель/The result matched with Excel


-- 8.4 Группы: A (накопительно до 80%), B (80–95%), C (остальное)/Groups: A (cumulatively up to 80%), B (80–95%), C (rest)

WITH t1 AS (
    SELECT  product_name, 
            SUM(sales) AS sum_sales
    FROM orders
    GROUP BY product_name
),
t2 AS (
    SELECT product_name, sum_sales, 100 * sum_sales/(SUM(sum_sales) OVER()) AS product_share_prct
    FROM t1
)
SELECT  product_name, ROUND(sum_sales, -2) AS total_sales, ROUND(product_share_prct, 4),
        ROUND(SUM(product_share_prct) OVER (ORDER BY sum_sales DESC, product_name), 4) AS cum_share,
        CASE
            WHEN SUM(product_share_prct) OVER (ORDER BY sum_sales DESC, product_name) < 80 THEN 'A'
            WHEN SUM(product_share_prct) OVER (ORDER BY sum_sales DESC, product_name) >= 80 AND 
            SUM(product_share_prct) OVER (ORDER BY sum_sales DESC, product_name) < 95 THEN 'B'
            ELSE 'C' END AS grp
FROM t2
ORDER BY sum_sales DESC;

-- Результат сошелся с эксель/The result matched with Excel


-- 8.5 Количество товаров, продажи, прибыль по группам/Number of products, sales, profit by group

WITH t1 AS (
    SELECT  product_name, 
            SUM(sales) AS sum_sales,
            SUM(profit) AS sum_profit
    FROM orders
    GROUP BY product_name
),
t2 AS (
    SELECT product_name, sum_sales, sum_profit, 
    ROUND(100 * sum_sales/(SUM(sum_sales) OVER()), 4) AS product_share_prct
    FROM t1
),
t3 AS (
    SELECT  product_name, sum_sales, sum_profit, product_share_prct,
        CASE
            WHEN SUM(product_share_prct) OVER (ORDER BY sum_sales DESC, product_name) < 80 THEN 'A'
            WHEN SUM(product_share_prct) OVER (ORDER BY sum_sales DESC, product_name) >= 80 AND 
            SUM(product_share_prct) OVER (ORDER BY sum_sales DESC, product_name) < 95 THEN 'B'
            ELSE 'C' END AS grp
    FROM t2
)
SELECT  grp,
        COUNT(*) AS products_count,
        ROUND(SUM(sum_sales), -2) AS grp_sales,
        ROUND(SUM(sum_profit), -2) AS grp_profit
FROM t3 
GROUP BY grp
ORDER BY grp;

-- Результат сошелся с эксель/The result matched with Excel


-- 8.6 Сколько убыточных товаров в каждой группе/How many loss-making products in each group

WITH t1 AS (
    SELECT  product_name, 
            SUM(sales) AS sum_sales,
            SUM(profit) AS sum_profit
    FROM orders
    GROUP BY product_name
),
t2 AS (
    SELECT product_name, sum_sales, sum_profit, 
    ROUND(100 * sum_sales/(SUM(sum_sales) OVER()), 4) AS product_share_prct
    FROM t1
),
t3 AS (
    SELECT  product_name, sum_sales, sum_profit, product_share_prct,
            SUM(product_share_prct) OVER (ORDER BY sum_sales DESC, product_name) AS cum_share
    FROM t2
),
t4 AS (
    SELECT  product_name, sum_sales, sum_profit, product_share_prct, cum_share,
            CASE
                WHEN cum_share < 80 THEN 'A'
                WHEN cum_share < 95 THEN 'B'
                ELSE 'C' END AS grp,
            IF(sum_profit < 0, 1, 0) AS neg_profit
    FROM t3
)
SELECT  grp,
        COUNT(*) AS products,
        SUM(neg_profit) AS loss_making, 
        ROUND((100 * SUM(neg_profit)/COUNT(*)), 1) AS share_loss_making_products_prct
FROM t4 
GROUP BY grp
ORDER BY grp;

-- Результат сошелся с эксель/The result matched with Excel


-- ============================================================================================

-- БЛОК 9. Маржа и скидка по категориям/Margin and discount by category

-- 9.1 Маржа в процентах и средняя скидка по категориям/Margin in percentage and average discount by category

SELECT  category,
        ROUND(100 * SUM(profit)/SUM(sales), 2) AS margin_prct,
        ROUND(100 * AVG(discount), 1) AS avg_discount_prct
FROM orders
GROUP BY category;

-- Результат сошелся с эксель/The result matched with Excel


-- 9.2 Подкатегории, у которых маржа ниже средней по всей таблице/Subcategories with margins below the average for the entire table

SELECT category,
       sub_category,
       ROUND(100 * SUM(profit)/SUM(sales), 1) AS margin_pct
FROM orders
GROUP BY category, sub_category
HAVING SUM(profit)/SUM(sales) < (SELECT SUM(profit)/SUM(sales) FROM orders)
ORDER BY margin_pct;

-- Результат сошелся с эксель/The result matched with Excel


-- ============================================================================================

-- БЛОК 10. Сезонность по категориям/Seasonality by category

-- 10.1 Продажи по месяцам и категориям за один год/Sales by month and category for one year

SELECT category, MONTH(order_date) AS month,  ROUND(SUM(sales), -2) AS sales
FROM orders
WHERE YEAR(order_date) = 2017
GROUP BY category, MONTH(order_date)
ORDER BY category, MONTH(order_date);

-- Результат сошелся с эксель/The result matched with Excel

-- 10.2 Сводная таблица продаж по месяцам и годам/Pivot table of sales by month and year

SELECT  MONTH(order_date) AS month,
        ROUND(SUM(CASE WHEN YEAR(order_date) = 2014 THEN sales END), -2) AS y2014,
        ROUND(SUM(CASE WHEN YEAR(order_date) = 2015 THEN sales END), -2) AS y2015,
        ROUND(SUM(CASE WHEN YEAR(order_date) = 2016 THEN sales END), -2) AS y2016,
        ROUND(SUM(CASE WHEN YEAR(order_date) = 2017 THEN sales END), -2) AS y2017
FROM orders
GROUP BY month
ORDER BY month;

-- Результат сошелся с эксель/The result matched with Excel


-- 10.3 Месяц с максимальными продажами в каждой категории/The month with the highest sales in each category

WITH t1 AS (
    SELECT  category,
            MONTH(order_date) AS month,
            SUM(sales) as month_sales
    FROM orders
    GROUP BY category, month
), 
t2 AS ( 
    SELECT  *, 
            RANK() OVER (PARTITION BY category ORDER BY month_sales DESC) AS rnk
    FROM t1
)
SELECT category, month, ROUND(month_sales, -2) AS month_sales FROM t2 WHERE rnk = 1;

-- Результат сошелся с эксель/The result matched with Excel


-- ============================================================================================

-- БЛОК 11. Топ-10 клиентов/Top 10 customers

-- 11.1 Топ-10 клиентов по продажам/Top 10 Clients by Sales

SELECT customer_name, ROUND(SUM(sales), -1) AS sum_sales
FROM orders
GROUP BY customer_name
ORDER BY SUM(sales) DESC
LIMIT 10;   

-- Результат сошелся с эксель/The result matched with Excel


-- 11.2 Топ-10 клиентов по прибыли/Top 10 clients by profit

SELECT customer_name, ROUND(SUM(profit), -1) AS sum_profit
FROM orders
GROUP BY customer_name
ORDER BY SUM(profit) DESC
LIMIT 10;

-- Результат сошелся с эксель/The result matched with Excel


-- 11.3 Клиенты, которые вошли в оба топа/Customers who in both top lists
 
WITH t1 AS (
    SELECT customer_name AS scustomer_name, ROUND(SUM(sales), -1) AS sum_sales
    FROM orders
    GROUP BY customer_name
    ORDER BY SUM(sales) DESC
    LIMIT 10
),
t2 AS (
    SELECT customer_name AS pcustomer_name, ROUND(SUM(profit), -1) AS sum_profit
    FROM orders
    GROUP BY customer_name
    ORDER BY SUM(profit) DESC
    LIMIT 10
)
SELECT scustomer_name FROM t1
JOIN t2 ON t1.scustomer_name=t2.pcustomer_name;


-- 11.4 Клиенты с отрицательной общей прибылью и больше чем 5 заказами/Clients with negative total profit and more than 5 orders

SELECT  customer_name,
        ROUND(SUM(profit), 1) AS sum_profit, 
        COUNT(DISTINCT(order_id)) AS count_orders
FROM orders
GROUP BY customer_name
HAVING SUM(profit) < 0 AND COUNT(DISTINCT(order_id)) > 5
ORDER BY sum_profit;

-- Результат сошелся с эксель/The result matched with Excel


-- ============================================================================================

-- БЛОК 12. Итоговые задачи/Final tasks

-- 12.1 Для каждого года категория с максимальной прибылью/For each year category with the highest profit

WITH t1 AS (
    SELECT category, YEAR(order_date) AS year, SUM(profit) AS profit
    FROM orders
    GROUP BY category, YEAR(order_date)
),
t2 AS (
    SELECT *,
            RANK() OVER (PARTITION BY year ORDER BY profit DESC) AS rnk
    FROM t1
)
SELECT year, category, ROUND(profit, -1) AS sum_profit
FROM t2
WHERE rnk = 1
ORDER BY year;

-- Результат сошелся с эксель/The result matched with Excel


-- 12.2 Клиенты, которые покупали в 2016 году, но не покупали в 2017/Customers who bought in 2016 but did not buy in 2017

WITH t1 AS (
    SELECT DISTINCT customer_id, customer_name 
    FROM orders
    WHERE YEAR(order_date) = 2016 
),
t2 AS (
    SELECT DISTINCT customer_id, customer_name 
    FROM orders
    WHERE YEAR(order_date) = 2017 
)
SELECT t1.customer_id, t1.customer_name FROM t1
    LEFT JOIN t2 ON t1.customer_id=t2.customer_id
WHERE t2.customer_id IS NULL;



-- 12.3 Регионы, где доля убыточных строк выше 25%/Regions where the share of unprofitable lines is above 25%

WITH t1 AS (
    SELECT region, profit,
    IF(profit < 0, 1, 0) AS neg_flag
    FROM orders
)
SELECT region, ROUND((100 * SUM(neg_flag)/COUNT(*)), 2) AS share_neg_profit_prct
FROM t1
GROUP BY region
HAVING 100 * SUM(neg_flag)/COUNT(*) > 25;



-- 12.4 Продажи, прибыль, маржа, число заказов, средний чек, средняя скидка по регионам/Sales, profit, margin, number of orders, average bill, average discount by region

SELECT  region,
        ROUND(SUM(sales), 2) AS sales,
        ROUND(SUM(profit), 2) AS profit,
        ROUND((100 * SUM(profit)/SUM(sales)), 2) AS margin_prct,
        COUNT(DISTINCT order_id) AS total_orders,
        ROUND(SUM(sales)/COUNT(DISTINCT order_id), 2) AS avg_bill,
        ROUND(100 * AVG(discount), 2) AS avg_discount_prct
FROM orders
GROUP BY region
ORDER BY sales DESC;

-- Результат сошелся с эксель/The result matched with Excel