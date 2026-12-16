# Superstore Sales Analysis: MySQL, cross-checked against Excel

The same 40 business questions about the Superstore sales dataset, answered twice: first in **Excel pivot-table dashboard**, then independently in an .**MySQL** Every task shows the MySQL result first and the Excel result second. Where the two tools disagree, the discrepancy is explained.

## Dataset

| Item | Value |
|---|---|
| Source | Superstore sales (Kaggle) |
| Period | 2014–2017 |
| Order lines | 9,994 |
| Distinct orders | 5,009 |
| Customers | 793 |
| Products | 1,850 |
| Total sales / profit | $2,297.2K / $286.4K (margin 12.5%) |

## Tools and approach

- **MySQL**: table `orders`; `order_date` converted to `DATE`. Used aggregates, `GROUP BY`/`HAVING`, joins, subqueries, CTEs (`WITH`), `CASE`, window functions (running totals, ranking).
- **Excel**: pivot tables, slicers, filled maps, conditional formatting, a Pareto (ABC) table with `IF` flags.
- **Validation**: block 0 checks the loaded data against Excel (row counts, unique values, totals, dates, NULLs); then each SQL result was reconciled with the Excel dashboard. Totals match in all blocks. 

**Conventions.** SQL money values are rounded to hundreds of dollars (`total_sales = 61600`). Excel shows the same values in thousands (`61.6 K`). `—` means the task was not repeated in Excel. Full queries (blocks 0–12, bilingual RU/EN comments): `sql/superstore_queries.sql`.

## Contents

0. [Data verification](#0-data-verification)
1. [Time dynamics](#1-time-dynamics)
2. [Categories and sub-categories](#2-categories-and-sub-categories)
3. [Products: best and worst](#3-products-best-and-worst)
4. [Geography (states)](#4-geography-states)
5. [Discounts](#5-discounts)
6. [Customer segments](#6-customer-segments)
7. [Shipping](#7-shipping)
8. [ABC (Pareto) analysis](#8-abc-pareto-analysis)
9. [Margin and discount by category](#9-margin-and-discount-by-category)
10. [Seasonality](#10-seasonality)
11. [Customers](#11-customers)
12. [Additional analysis](#12-additional-analysis)
13. [Key findings](#key-findings)


---

## 0. Data verification

Before the analysis, the table loaded into MySQL was checked against the Excel source.

| #   | check                                       | MySQL                              | Excel                                |
| --- | ------------------------------------------- | ---------------------------------- | ------------------------------------ |
| 0.1 | Rows in the table                           | 9,994                              | 9,994 ✅                              |
| 0.2 | Unique orders                               | 5,009                              | 5,009 ✅                              |
| 0.3 | Unique customers                            | 793                                | 793 ✅                                |
| 0.4 | Unique products                             | 1,850                              | 1,850 ✅                              |
| 0.5 | Unique cities / states                      | 531 / 49                           | 531 / 49 ✅                           |
| 0.6 | Total sales / profit / quantity             | 2,297,200.86 / 286,397.02 / 37,873 | 2,297,200.86 / 286,397.02 / 37,873 ✅ |
| 0.7 | Min / max order date                        | 2014-01-03 / 2017-12-30            | 2014-01-03 / 2017-12-30 ✅            |
| 0.8 | NULLs in sales, profit, discount, ship_date | 0 / 0 / 0 / 0 (of 9,994 rows)      | —                                    |

---

## 1. Time dynamics

### 1.1 Sales and profit by month (latest year, 2017)

**MySQL**

| month | sales | profit |
|---:|---:|---:|
| 1 | 44,000 | 7,100 |
| 2 | 20,300 | 1,600 |
| 3 | 58,900 | 14,800 |
| 4 | 36,500 | 900 |
| 5 | 44,300 | 6,300 |
| 6 | 53,000 | 8,200 |
| 7 | 45,300 | 7,000 |
| 8 | 63,100 | 9,000 |
| 9 | 87,900 | 11,000 |
| 10 | 77,800 | 9,300 |
| 11 | 118,400 | 9,700 |
| 12 | 83,800 | 8,500 |
| **Total** | **733,200** | **93,400** |

**Excel** (01 Dashboard_1 or 04 Sales & Profit by Month, year slicer = 2017): identical values (Jan 44.0 K / 7.1 K … Dec 83.8 K / 8.5 K; Grand Total 733.2 K / 93.4 K). ✅

### 1.2 Sales and profit by year and month

**MySQL** (sales / profit)

| month | 2014 | 2015 | 2016 | 2017 |
|---:|---:|---:|---:|---:|
| 1 | 14,200 / 2,500 | 18,200 / −3,300 | 18,500 / 2,800 | 44,000 / 7,100 |
| 2 | 4,500 / 900 | 12,000 / 2,800 | 23,000 / 5,000 | 20,300 / 1,600 |
| 3 | 55,700 / 500 | 38,700 / 9,700 | 51,700 / 3,600 | 58,900 / 14,800 |
| 4 | 28,300 / 3,500 | 34,200 / 4,200 | 38,800 / 3,000 | 36,500 / 900 |
| 5 | 23,600 / 2,700 | 30,100 / 4,700 | 57,000 / 8,700 | 44,300 / 6,300 |
| 6 | 34,600 / 5,000 | 24,800 / 3,300 | 40,300 / 4,800 | 53,000 / 8,200 |
| 7 | 33,900 / −800 | 28,800 / 3,300 | 39,300 / 4,400 | 45,300 / 7,000 |
| 8 | 27,900 / 5,300 | 36,900 / 5,400 | 31,100 / 2,100 | 63,100 / 9,000 |
| 9 | 81,800 / 8,300 | 64,600 / 8,200 | 73,400 / 9,300 | 87,900 / 11,000 |
| 10 | 31,500 / 3,400 | 31,400 / 2,800 | 59,700 / 16,200 | 77,800 / 9,300 |
| 11 | 78,600 / 9,300 | 76,000 / 12,500 | 79,400 / 4,000 | 118,400 / 9,700 |
| 12 | 69,500 / 9,000 | 74,900 / 8,000 | 97,000 / 17,900 | 83,800 / 8,500 |
| **All months** | **484,200 / 49,500** | **470,500 / 61,600** | **609,200 / 81,800** | **733,200 / 93,400** |

Grand total (all years): **2,297,200 / 286,400**.

**Excel** (04 Sales & Profit by Month): identical values in every cell; year totals 484.2 K / 49.5 K, 470.5 K / 61.6 K, 609.2 K / 81.8 K, 733.2 K / 93.4 K; Grand Total 2297.2 K / 286.4 K. ✅

### 1.3 Yearly summary: sales, profit, unique orders, margin

**MySQL**

| year | sales | profit | unique orders | margin, % |
|---:|---:|---:|---:|---:|
| 2014 | 484,200 | 49,500 | 969 | 10.23 |
| 2015 | 470,500 | 61,600 | 1,038 | 13.10 |
| 2016 | 609,200 | 81,800 | 1,315 | 13.43 |
| 2017 | 733,200 | 93,400 | 1,687 | 12.74 |

**Excel**

| Year | Distinct Order ID |
|---|---:|
| 2014 | 969 |
| 2015 | 1,038 |
| 2016 | 1,315 |
| 2017 | 1,687 |
| **Total** | **5,009** |

Sales and profit by year come from the pivot in 1.2 and match. ✅

---

## 2. Categories and sub-categories

### 2.1 Totals by category

**MySQL**

| category | sales | profit | quantity |
|---|---:|---:|---:|
| Furniture | 742,000 | 18,500 | 8,028 |
| Office Supplies | 719,000 | 122,500 | 22,906 |
| Technology | 836,200 | 145,500 | 6,939 |
| **Total** | **2,297,200** | **286,400** | **37,873** |

**Excel** (05 Sales & Profit by Category)

| Category | Sales | Profit | Quantity |
|---|---:|---:|---:|
| Furniture | 742.0 K | 18.5 K | 8,028 |
| Office Supplies | 719.0 K | 122.5 K | 22,906 |
| Technology | 836.2 K | 145.5 K | 6,939 |
| **Grand Total** | **2,297.2 K** | **286.4 K** | **37,873** |

✅ Match.

### 2.2 Sub-category breakdown with subtotals

**MySQL**

| category | sub-category | sales | profit | quantity |
|---|---|---:|---:|---:|
| Furniture | Bookcases | 114,900 | −3,500 | 868 |
| Furniture | Chairs | 328,400 | 26,600 | 2,356 |
| Furniture | Furnishings | 91,700 | 13,100 | 3,563 |
| Furniture | Tables | 207,000 | −17,700 | 1,241 |
| Furniture | *subtotal* | 742,000 | 18,500 | 8,028 |
| Office Supplies | Appliances | 107,500 | 18,100 | 1,729 |
| Office Supplies | Art | 27,100 | 6,500 | 3,000 |
| Office Supplies | Binders | 203,400 | 30,200 | 5,974 |
| Office Supplies | Envelopes | 16,500 | 7,000 | 906 |
| Office Supplies | Fasteners | 3,000 | 900 | 914 |
| Office Supplies | Labels | 12,500 | 5,500 | 1,400 |
| Office Supplies | Paper | 78,500 | 34,100 | 5,178 |
| Office Supplies | Storage | 223,800 | 21,300 | 3,158 |
| Office Supplies | Supplies | 46,700 | −1,200 | 647 |
| Office Supplies | *subtotal* | 719,000 | 122,500 | 22,906 |
| Technology | Accessories | 167,400 | 41,900 | 2,976 |
| Technology | Copiers | 149,500 | 55,600 | 234 |
| Technology | Machines | 189,200 | 3,400 | 440 |
| Technology | Phones | 330,000 | 44,500 | 3,289 |
| Technology | *subtotal* | 836,200 | 145,500 | 6,939 |
| **Total** | | **2,297,200** | **286,400** | **37,873** |

**Excel** (05 Sales & Profit by Category, slicer - all years): give the same figures, e.g. Tables 207.0 K / −17.7 K / 1,241; Copiers 149.5 K / 55.6 K / 234; Grand Total 2297.2 K / 286.4 K / 37,873. Negative profits are highlighted red by conditional formatting. ✅

### 2.3 Loss-making sub-categories

**MySQL**

| category | sub-category | sales | profit | quantity |
|---|---|---:|---:|---:|
| Furniture | Bookcases | 114,900 | −3,500 | 868 |
| Furniture | Tables | 207,000 | −17,700 | 1,241 |
| Office Supplies | Supplies | 46,700 | −1,200 | 647 |

**Excel**: the same three sub-categories are highlighted red in the 2.2 pivot (−3.5 K, −17.7 K, −1.2 K). ✅

---

## 3. Products: best and worst

### 3.1 Top 10 products by profit

**MySQL**

| # | product | profit |
|---:|---|---:|
| 1 | Canon imageCLASS 2200 Advanced Copier | 25,200 |
| 2 | Fellowes PB500 Electric Punch Plastic Comb Binding Machine | 7,800 |
| 3 | Hewlett Packard LaserJet 3310 Copier | 7,000 |
| 4 | Canon PC1060 Personal Laser Copier | 4,600 |
| 5 | HP Designjet T520 Inkjet Large Format Printer, 24" Color | 4,100 |
| 6 | Ativa V4110MDD Micro-Cut Shredder | 3,800 |
| 7 | 3D Systems Cube Printer, 2nd Generation, Magenta | 3,700 |
| 8 | Plantronics Savi W720 Multi-Device Wireless Headset System | 3,700 |
| 9 | Ibico EPK-21 Electric Binding System | 3,300 |
| 10 | Zebra ZM400 Thermal Label Printer | 3,300 |

**Excel** (09 TOP10_Products pos Profit; product names shortened in the pivot): same ten products and values, top-10 total 66.5 K. ✅

### 3.2 Top 10 loss-making products

**MySQL**

| # | product | profit |
|---:|---|---:|
| 1 | Cubify CubeX 3D Printer Double Head Print | −8,900 |
| 2 | Lexmark MX611dhe Monochrome Laser Printer | −4,600 |
| 3 | Cubify CubeX 3D Printer Triple Head Print | −3,800 |
| 4 | Chromcraft Bull-Nose Wood Oval Conference Tables & Bases | −2,900 |
| 5 | Bush Advantage Collection Racetrack Conference Table | −1,900 |
| 6 | GBC DocuBind P400 Electric Binding System | −1,900 |
| 7 | Cisco TelePresence System EX90 Videoconferencing Unit | −1,800 |
| 8 | Martin Yale Chadless Opener Electric Letter Opener | −1,300 |
| 9 | Balt Solid Wood Round Tables | −1,200 |
| 10 | BoxOffice By Design Rectangular and Half-Moon Meeting Room Tables | −1,100 |

**Excel** (10 TOP10_Products neg Profit): same products and values, bottom-10 total −29.5 K. 

### 3.3 Combined report: top 10 and bottom 10 in one result

Built with `UNION ALL` plus a `sort_order` column (1 = header, 2 = top-10 rows, 3 = header, 4 = bottom-10 rows) so that a single query returns a ready-to-use report. Rows are identical to 3.1 and 3.2, with the headers *Top 10 Products by Profit* and *Top 10 Loss-Making Products*.

**Excel**: the same report is built as two separate pivots (3.1 and 3.2). ✅

---

## 4. Geography (states)

### 4.1 Sales and profit by state

**MySQL** (49 states, sorted by sales; top 10 shown)

| state | sales | profit |
|---|---:|---:|
| California | 457,700 | 76,400 |
| New York | 310,900 | 74,000 |
| Texas | 170,200 | −25,700 |
| Washington | 138,600 | 33,400 |
| Pennsylvania | 116,500 | −15,600 |
| Florida | 89,500 | −3,400 |
| Illinois | 80,200 | −12,600 |
| Ohio | 78,300 | −17,000 |
| Michigan | 76,300 | 24,500 |
| Virginia | 70,600 | 18,600 |
| … | … | … |

**Excel** (07 Map 1, 08 Map 2): pivot by state plus two filled maps (sales, profit). All 49 states match the SQL result (e.g. California 457.7 K / 76.4 K, Texas 170.2 K / −25.7 K; Grand Total 2297.2 K / 286.4 K). ✅

### 4.2 Top 5 and bottom 5 states by profit

**MySQL**

| group | state | sales | profit |
|---|---|---:|---:|
| 5 most profitable | California | 457,700 | 76,400 |
| | New York | 310,900 | 74,000 |
| | Washington | 138,600 | 33,400 |
| | Michigan | 76,300 | 24,500 |
| | Virginia | 70,600 | 18,600 |
| 5 least profitable | North Carolina | 55,600 | −7,500 |
| | Illinois | 80,200 | −12,600 |
| | Pennsylvania | 116,500 | −15,600 |
| | Ohio | 78,300 | −17,000 |
| | Texas | 170,200 | −25,700 |

**Excel**: taken from the state pivot sorted by profit; same values. ✅

### 4.3 All loss-making states (10 worst)

**MySQL**

| state | sales | profit |
|---|---:|---:|
| Texas | 170,200 | −25,700 |
| Ohio | 78,300 | −17,000 |
| Pennsylvania | 116,500 | −15,600 |
| Illinois | 80,200 | −12,600 |
| North Carolina | 55,600 | −7,500 |
| Colorado | 32,100 | −6,500 |
| Tennessee | 30,700 | −5,300 |
| Arizona | 35,300 | −3,400 |
| Florida | 89,500 | −3,400 |
| Oregon | 17,400 | −1,200 |

**Excel**: same ten states have negative profit in the state pivot. ✅

---

## 5. Discounts

### 5.1 Average profit by discount level

**MySQL**

| discount | avg profit per line | order lines |
|---:|---:|---:|
| 0.00 | 66.90 | 4,798 |
| 0.10 | 96.06 | 94 |
| 0.15 | 27.29 | 52 |
| 0.20 | 24.70 | 3,657 |
| 0.30 | −45.68 | 227 |
| 0.32 | −88.56 | 27 |
| 0.40 | −111.93 | 206 |
| 0.45 | −226.65 | 11 |
| 0.50 | −310.70 | 66 |
| 0.60 | −43.08 | 138 |
| 0.70 | −95.87 | 418 |
| 0.80 | −101.80 | 300 |

**Excel** (11 Discount): (discounts grouped into 0.1-wide bins):

| bin | order lines |
|---|---:|
| 0–0.1 | 4,798 |
| 0.1–0.2 | 146 |
| 0.2–0.3 | 3,657 |
| 0.3–0.4 | 254 |
| 0.4–0.5 | 217 |
| 0.5–0.6 | 66 |
| 0.6–0.7 | 138 |
| 0.7–0.8 | 718 |
| **Total** | **9,994** |

✅ Bins agree with the SQL rows (e.g. 0.1–0.2 = 94 + 52 = 146; 0.7–0.8 = 418 + 300 = 718).

### 5.2 Discount groups: profit

**MySQL**

| discount group | order lines | total profit | avg profit |
|---|---:|---:|---:|
| no discount | 4,798 | 320,987.6 | 66.90 |
| up to 20% | 3,803 | 100,785.5 | 26.50 |
| 20–40% | 460 | −35,817.5 | −77.86 |
| above 40% | 933 | −99,558.6 | −106.71 |

**Excel**: — (not repeated). Group boundaries: no discount = 0; "below_20%" means 0 < discount ≤ 20%; 20–40% means 20% < discount ≤ 40%; above 40% is the rest.

### 5.3 Discount threshold at which average profit turns negative

*(Text conclusion based on 5.1, no table.)*

Average profit is positive at discounts up to 20% (+24.70) and becomes negative at 30% (−45.68). Any discount above 20% is loss-making on average. Lines with a discount above 20% (about 14% of the table) account for roughly −$135K of profit; the largest total loss comes from the 70% and 80% discount levels.

---

## 6. Customer segments

### 6.1 Sales, profit and customers by segment

**MySQL**

| segment | sales | profit | customers |
|---|---:|---:|---:|
| Consumer | 1,161,400 | 134,100 | 409 |
| Corporate | 706,100 | 92,000 | 236 |
| Home Office | 429,700 | 60,300 | 148 |

**Excel** (13 Segments)

| Segment | Sales | Profit | Customers (distinct) |
|---|---:|---:|---:|
| Consumer | 1,161.4 K | 134.1 K | 409 |
| Corporate | 706.1 K | 92.0 K | 236 |
| Home Office | 429.7 K | 60.3 K | 148 |
| **Grand Total** | **2,297.2 K** | **286.4 K** | **793** |

✅ Match.

### 6.2 Average order value by segment

**MySQL**

| segment | avg order value (per order) | avg sales (per line) |
|---|---:|---:|
| Consumer | 449.11 | 223.73 |
| Corporate | 466.41 | 233.82 |
| Home Office | 472.67 | 240.97 |

**Excel** (14 Average_Bill)

| Segment | Orders | Average order, $ | Average of Sales (per line) |
|---|---:|---:|---:|
| Consumer | 2,586 | 449.1 | 223.73 |
| Corporate | 1,514 | 466.4 | 233.82 |
| Home Office | 909 | 472.7 | 240.97 |
| **Grand Total** | **5,009** | **458.6** | **229.86** |

✅ Match.

---

## 7. Shipping

### 7.1 Order lines, sales and profit by ship mode

**MySQL**

| ship mode | order lines | sales | profit |
|---|---:|---:|---:|
| Same Day | 543 | 128,400 | 15,900 |
| First Class | 1,538 | 351,400 | 49,000 |
| Second Class | 1,945 | 459,200 | 57,400 |
| Standard Class | 5,968 | 1,358,200 | 164,100 |

**Excel** (15 Shipping)

| Ship mode | Order lines | Sales | Profit |
|---|---:|---:|---:|
| First Class | 1,538 | 351.4 K | 49.0 K |
| Same Day | 543 | 128.4 K | 15.9 K |
| Second Class | 1,945 | 459.2 K | 57.4 K |
| Standard Class | 5,968 | 1,358.2 K | 164.1 K |
| **Grand Total** | **9,994** | **2,297.2 K** | **286.4 K** |

✅ Match.

### 7.2 Average delivery time by ship mode

**MySQL** (`DATEDIFF(ship_date, order_date)`)

| ship mode | avg days |
|---|---:|
| Same Day | 0.0 |
| First Class | 2.2 |
| Second Class | 3.2 |
| Standard Class | 5.0 |

**Excel**: same values (overall average 4.0 days). ✅

### 7.3 Share of each ship mode

**MySQL** (share of **distinct orders**)

| ship mode | orders | share, % |
|---|---:|---:|
| Same Day | 264 | 5.27 |
| First Class | 787 | 15.71 |
| Second Class | 964 | 19.25 |
| Standard Class | 2,994 | 59.77 |

**Excel** (share of **order lines**)

| Ship mode | share |
|---|---:|
| Same Day | 5.43% |
| First Class | 15.39% |
| Second Class | 19.46% |
| Standard Class | 59.72% |

⚠️ Slightly different shares because the two tools count different things (orders vs. order lines). Both views tell the same story: about 60% of volume ships Standard Class. 

### 7.4 Fastest and slowest ship mode by region

**MySQL**

| region | ship mode | avg days | role |
|---|---|---:|---|
| Central | Same Day | 0.03 | fastest |
| Central | Standard Class | 4.99 | longest |
| East | Same Day | 0.00 | fastest |
| East | Standard Class | 4.97 | longest |
| South | Same Day | 0.01 | fastest |
| South | Standard Class | 5.00 | longest |
| West | Same Day | 0.10 | fastest |
| West | Standard Class | 5.06 | longest |

**Excel**: — (not repeated).

---

## 8. ABC (Pareto) analysis

Products are sorted by sales; cumulative share of total sales defines the group: **A** = first 80% of sales, **B** = next 15% (up to 95%), **C** = the remaining 5%.

### 8.1 Group summary: share of products vs share of sales

**MySQL**

| group | products | % of products | group sales | % of sales | group profit |
|---|---:|---:|---:|---:|---:|
| A | 419 | 22.65 | 1,836,700 | 79.96 | 201,700 |
| B | 490 | 26.49 | 345,300 | 15.03 | 57,300 |
| C | 941 | 50.86 | 115,100 | 5.01 | 27,400 |

**Excel** (18 Paretto 20-80)

| Group | Share of products | Revenue share |
|---|---:|---:|
| A | 22.6% | 80.0% |
| B | 26.5% | 15.0% |
| C | 50.9% | 5.0% |
| **Total** | **100%** | **100%** |

✅ Match. 22.6% of products generate 80% of sales.

### 8.2 Share of each product in total sales

**MySQL** (1,850 products; top 5 shown)

| product | sales | share, % |
|---|---:|---:|
| Canon imageCLASS 2200 Advanced Copier | 61,600 | 2.6815 |
| Fellowes PB500 Electric Punch Plastic Comb Binding Machine | 27,500 | 1.1951 |
| Cisco TelePresence System EX90 Videoconferencing Unit | 22,600 | 0.9855 |
| HON 5400 Series Task Chairs for Big and Tall | 21,900 | 0.9521 |
| GBC DocuBind TL300 Electric Binding System | 19,800 | 0.8629 |
| … | … | … |

**Excel** (18 Paretto 20-80): the ABC table (columns *Product, Sales, Cumulative %, Group, Profit, IF*) uses unrounded sales (e.g. 61,599.82 for the first product) and gives the same ranking and shares. ✅

### 8.3 Cumulative share (running total with a window function)

**MySQL** (`SUM(share) OVER (ORDER BY sales DESC)`; top 5 shown)

| product | share, % | cumulative, % |
|---|---:|---:|
| Canon imageCLASS 2200 Advanced Copier | 2.6815 | 2.6815 |
| Fellowes PB500 Electric Punch Plastic Comb Binding Machine | 1.1951 | 3.8766 |
| Cisco TelePresence System EX90 Videoconferencing Unit | 0.9855 | 4.8621 |
| HON 5400 Series Task Chairs for Big and Tall | 0.9521 | 5.8142 |
| GBC DocuBind TL300 Electric Binding System | 0.8629 | 6.6771 |
| … | … | … |
| Eureka Disposable Bags for Sanitaire Vibra Groomer I Upright Vac | 0.0001 | 99.9989 |

**Excel** (18 Paretto 20-80): *Cumulative %* column of the ABC table (0.0268 → 1.0000, shown as fractions). ✅ Differences only in the 4th decimal place, because SQL sales are rounded to hundreds.

### 8.4 Group assignment (A / B / C)

**MySQL** (`CASE` on cumulative share: < 80 → A, < 95 → B, else C)

| boundary | product | cumulative, % | group |
|---|---|---:|:---:|
| last A | Ames Color-File Green Diamond Border X-ray Mailers | 79.9554 | A |
| first B | Airmail Envelopes | 80.0146 | B |
| last B | Contract Clock, 14", Brown | 94.9878 | B |
| first C | Holmes 99% HEPA Air Purifier | 95.0024 | C |

Group sizes: A = 419, B = 490, C = 941 products.

**Excel** (18 Paretto 20-80): *Group* column of the same table; the boundaries and sizes are the same. ✅

### 8.5 Group totals: products, sales, profit

**MySQL**

| group | products | sales | profit |
|---|---:|---:|---:|
| A | 419 | 1,836,700 | 201,700 |
| B | 490 | 345,300 | 57,300 |
| C | 941 | 115,100 | 27,400 |

**Excel** (19 Loss_Making_Products): Profit by group 201.7 K / 57.3 K / 27.4 K (total 286.4 K); sales and product counts as in 8.1. ✅

### 8.6 Share of loss-making products in each group

**MySQL**

| group | products | loss-making | share, % |
|---|---:|---:|---:|
| A | 419 | 115 | 27.4 |
| B | 490 | 78 | 15.9 |
| C | 941 | 106 | 11.3 |

**Excel** (19 Loss_Making_Products) (`IF` flag per product, summed per group)

| Group | Profit | Share of loss-making products |
|---|---:|---:|
| A | 201.7 K | 27.9% |
| B | 57.3 K | 15.9% |
| C | 27.4 K | 11.3% |
| **Total** | **286.4 K** | **16.3%** |

⚠️ Groups B and C match. Group A differs by two products (27.4% vs 27.9%): in Excel two items with profit ≈ 0 (shown as 0.0) are flagged as losses by the `IF` formula. Either way, group A, the core of the revenue, has the highest share of unprofitable products.

---

## 9. Margin and discount by category

### 9.1 Margin and average discount

**MySQL**

| category | margin, % | avg discount, % |
|---|---:|---:|
| Furniture | 2.49 | 17.4 |
| Office Supplies | 17.04 | 15.7 |
| Technology | 17.40 | 13.2 |

**Excel** (20 Margin)

| Category | Sales | Profit | Margin | Avg discount |
|---|---:|---:|---:|---:|
| Furniture | 742.0 K | 18.5 K | 2.5% | 17.4% |
| Office Supplies | 719.0 K | 122.5 K | 17.0% | 15.7% |
| Technology | 836.2 K | 145.5 K | 17.4% | 13.2% |
| **Grand Total** | **2,297.2 K** | **286.4 K** | **12.5%** | **15.6%** |

✅ Match. Furniture has the highest discounts and by far the lowest margin.

### 9.2 Sub-categories with a margin below the overall average (12.5%)

**MySQL**

| category | sub-category | margin, % |
|---|---|---:|
| Furniture | Tables | −8.6 |
| Furniture | Bookcases | −3.0 |
| Office Supplies | Supplies | −2.5 |
| Technology | Machines | 1.8 |
| Furniture | Chairs | 8.1 |
| Office Supplies | Storage | 9.5 |

**Excel**: — (not repeated). Sanity check: Tables −17.7 / 207.0 = −8.6%, in line with 2.2.

---

## 10. Seasonality

### 10.1 Sales by category and month (2017)

**MySQL**

| month | Furniture | Office Supplies | Technology |
|---:|---:|---:|---:|
| 1 | 6,000 | 21,300 | 16,700 |
| 2 | 6,900 | 7,400 | 6,000 |
| 3 | 10,900 | 14,600 | 33,400 |
| 4 | 9,100 | 15,100 | 12,400 |
| 5 | 17,000 | 13,700 | 13,600 |
| 6 | 19,000 | 16,900 | 17,100 |
| 7 | 11,800 | 10,200 | 23,200 |
| 8 | 15,400 | 30,100 | 17,600 |
| 9 | 29,000 | 31,900 | 26,900 |
| 10 | 21,900 | 23,000 | 32,900 |
| 11 | 37,100 | 31,500 | 49,900 |
| 12 | 31,400 | 30,400 | 22,000 |
| **Total** | **215,400** | **246,100** | **271,700** |

**Excel** (21 Seasonality 1, slicer - 2017): pivot by category and month, identical (Furniture 215.4 K, Office Supplies 246.1 K, Technology 271.7 K, Grand Total 733.2 K). ✅

### 10.2 Monthly sales: year-over-year comparison

**MySQL**

| month | 2014 | 2015 | 2016 | 2017 |
|---:|---:|---:|---:|---:|
| 1 | 14,200 | 18,200 | 18,500 | 44,000 |
| 2 | 4,500 | 12,000 | 23,000 | 20,300 |
| 3 | 55,700 | 38,700 | 51,700 | 58,900 |
| 4 | 28,300 | 34,200 | 38,800 | 36,500 |
| 5 | 23,600 | 30,100 | 57,000 | 44,300 |
| 6 | 34,600 | 24,800 | 40,300 | 53,000 |
| 7 | 33,900 | 28,800 | 39,300 | 45,300 |
| 8 | 27,900 | 36,900 | 31,100 | 63,100 |
| 9 | 81,800 | 64,600 | 73,400 | 87,900 |
| 10 | 31,500 | 31,400 | 59,700 | 77,800 |
| 11 | 78,600 | 76,000 | 79,400 | 118,400 |
| 12 | 69,500 | 74,900 | 97,000 | 83,800 |

**Excel** (22 Seasonality 2): same matrix (months × years) as a pivot, shown in K (Jan 14.2 K / 18.2 K / 18.5 K / 44.0 K … Dec 69.5 K / 74.9 K / 97.0 K / 83.8 K). Also drawn as a line chart with one line per year. ✅

### 10.3 Peak month for each category (all years)

**MySQL**

| category | peak month | sales in that month |
|---|---:|---:|
| Furniture | 12 | 121,800 |
| Office Supplies | 12 | 102,600 |
| Technology | 11 | 131,100 |

**Excel**: —. Furniture and Office Supplies peak in December, Technology in November.

---

## 11. Customers

### 11.1 Top 10 customers by sales

**MySQL**

|   # | customer           |  sales |
| --: | ------------------ | -----: |
|   1 | Sean Miller        | 25,040 |
|   2 | Tamara Chand       | 19,050 |
|   3 | Raymond Buch       | 15,120 |
|   4 | Tom Ashbrook       | 14,600 |
|   5 | Adrian Barton      | 14,470 |
|   6 | Ken Lonsdale       | 14,180 |
|   7 | Sanjit Chand       | 14,140 |
|   8 | Hunter Lopez       | 12,870 |
|   9 | Sanjit Engle       | 12,210 |
|  10 | Christopher Conant | 12,130 |

**Excel** (16 TOP10_Customers_Sales)

|   # | Customer           |       Sales |     Profit |
| --: | ------------------ | ----------: | ---------: |
|   1 | Sean Miller        |      25.0 K |     -2.0 K |
|   2 | Tamara Chand       |      19.1 K |      9.0 K |
|   3 | Raymond Buch       |      15.1 K |      7.0 K |
|   4 | Tom Ashbrook       |      14.6 K |      4.7 K |
|   5 | Adrian Barton      |      14.5 K |      5.4 K |
|   6 | Ken Lonsdale       |      14.2 K |      0.8 K |
|   7 | Sanjit Chand       |      14.1 K |      5.8 K |
|   8 | Hunter Lopez       |      12.9 K |      5.6 K |
|   9 | Sanjit Engle       |      12.2 K |      2.7 K |
|  10 | Christopher Conant |      12.1 K |      2.2 K |
|     | **Total**          | **153.8 K** | **41.1 K** |

✅ Match.

### 11.2 Top 10 customers by profit

**MySQL**

|   # | customer             | profit |
| --: | -------------------- | -----: |
|   1 | Tamara Chand         |  8,980 |
|   2 | Raymond Buch         |  6,980 |
|   3 | Sanjit Chand         |  5,760 |
|   4 | Hunter Lopez         |  5,620 |
|   5 | Adrian Barton        |  5,440 |
|   6 | Tom Ashbrook         |  4,700 |
|   7 | Christopher Martinez |  3,900 |
|   8 | Keith Dawkins        |  3,040 |
|   9 | Andy Reiter          |  2,880 |
|  10 | Daniel Raglin        |  2,870 |

**Excel** (17 TOP10_Customers_Profit)

| Customer             |       Sales |     Profit |
| -------------------- | ----------: | ---------: |
| Tamara Chand         |      19.1 K |      9.0 K |
| Raymond Buch         |      15.1 K |      7.0 K |
| Sanjit Chand         |      14.1 K |      5.8 K |
| Hunter Lopez         |      12.9 K |      5.6 K |
| Adrian Barton        |      14.5 K |      5.4 K |
| Tom Ashbrook         |      14.6 K |      4.7 K |
| Christopher Martinez |       9.0 K |      3.9 K |
| Keith Dawkins        |       8.2 K |      3.0 K |
| Andy Reiter          |       6.6 K |      2.9 K |
| Daniel Raglin        |       8.4 K |      2.9 K |
| **Total**            | **122.3 K** | **50.2 K** |

✅ Match.

### 11.3 Customers in both top-10 lists (sales and profit)

**MySQL**

| customer |
|---|
| Tamara Chand |
| Raymond Buch |
| Tom Ashbrook |
| Adrian Barton |
| Sanjit Chand |
| Hunter Lopez |

**Excel**: ✅ Match. From the two pivots the overlap is the same.

### 11.4 Customers with negative total profit and more than 5 orders

Customers with negative total profit **and more than 5 orders** (71 customers; 10 worst shown).

**MySQL**

| customer | total profit | orders |
|---|---:|---:|
| Cindy Stewart | −6,626.4 | 6 |
| Luke Foster | −3,584.0 | 7 |
| Henry Goldwyn | −2,798.0 | 12 |
| Nathan Cano | −2,204.8 | 6 |
| Sean Braxton | −2,082.7 | 7 |
| Christine Phan | −1,850.3 | 8 |
| Natalie Fritzler | −1,696.0 | 7 |
| Tracy Blumstein | −1,603.0 | 9 |
| Dan Campbell | −1,441.6 | 9 |
| David Bremer | −1,421.8 | 7 |
| … | … | … |

**Excel**: — (not repeated).

---

## 12. Additional analysis

### 12.1 Most profitable category in each year

**MySQL**

| year | category | profit |
|---:|---|---:|
| 2014 | Office Supplies | 22,590 |
| 2015 | Technology | 33,500 |
| 2016 | Technology | 39,770 |
| 2017 | Technology | 50,680 |

**Excel**: —. Technology leads in 2015–2017 and its profit grows every year.

### 12.2 Customers who bought in 2016 but not in 2017 (lost customers)

**MySQL** (`LEFT JOIN` of 2016 customers to 2017 customers, keeping rows with no match; first 10 shown).

| customer_id | customer_name |
|---|---|
| IM-15070 | Irene Maddox |
| GH-14485 | Gene Hale |
| ON-18715 | Odella Nelson |
| KD-16270 | Karen Daniels |
| ER-13855 | Elpida Rittenbach |
| JD-15895 | Jonathan Doherty |
| LH-17155 | Logan Haushalter |
| RC-19825 | Roy Collins |
| JL-15850 | John Lucas |
| SS-20590 | Sonia Sunley |
| … | … |

**Excel**: — (not repeated).

### 12.3 Regions where the share of loss-making order lines is above 25%

**MySQL** (`HAVING` share > 25%; only one region passes the filter)

| region | share, % |
|---|---:|
| Central | 31.90 |

**Excel**: — (not repeated). The remaining regions are below the 25% threshold.

### 12.4 Regional summary

**MySQL**

| region | sales | profit | margin, % | orders | avg order | avg discount, % |
|---|---:|---:|---:|---:|---:|---:|
| West | 725,457.82 | 108,418.45 | 14.94 | 1,611 | 450.32 | 10.93 |
| East | 678,781.24 | 91,522.78 | 13.48 | 1,401 | 484.50 | 14.54 |
| Central | 501,239.89 | 39,706.36 | 7.92 | 1,175 | 426.59 | 24.04 |
| South | 391,721.91 | 46,749.43 | 11.93 | 822 | 476.55 | 14.73 |

**Excel**: —. Central has the lowest margin and by far the highest average discount (24%), which fits the discount findings in section 5.

---

## Key findings

- **Growth**: sales grew every year except 2015 (484K → 471K → 609K → 733K); profit grew from 49.5K to 93.4K. Margin stays at 10–13%.
- **Seasonality**: September–December are the strongest months in every year; November is the peak.
- **Furniture is the weak spot**: margin 2.5% against ~17% in the other categories. Tables (−17.7K) and Bookcases (−3.5K) lose money; Furniture also has the highest average discount.
- **Discounts above 20% destroy profit**: average profit per line is +26.5 up to 20% and turns negative from 30% (−78 in the 20–40% group, −107 above 40%).
- **Geography**: California and New York bring about half of the profit; Texas, Ohio, Pennsylvania and Illinois lose money. The Central region has the lowest margin (7.9%) and the deepest discounts (24%).
- **ABC**: 22.6% of products make 80% of sales, and group A also holds the largest share of unprofitable products (~27%). That is the first place to look for pricing and discount problems.
- **Shipping**: ~60% of orders ship Standard Class (5 days); delivery time is consistent across regions.
- **Customers**: Consumer is the largest segment, while Home Office has the highest average order value ($472.7).


## Repository structure

```
├── sql/superstore_queries.sql      # all MySQL queries (bilingual comments)
├── excel/Superstore_dashboard.xlsx # pivot-table dashboard
├── img/                            # dashboard screenshots
└── README_SQL.md
```
