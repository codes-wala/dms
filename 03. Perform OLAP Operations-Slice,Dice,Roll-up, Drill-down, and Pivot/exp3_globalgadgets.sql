-- EXP 3: OLAP Operations - GlobalGadgets
-- Run exp2_globalgadgets.sql first (it creates the tables and data).
-- If your compiler shows only the LAST result, run one query at a time.

-- 1. SLICE: fix ONE dimension (Time: year = 2024)
SELECT p.category, SUM(f.amount) AS total_sales
FROM Fact_Sales f
JOIN Dim_Product p ON f.product_id = p.product_id
JOIN Dim_Time    t ON f.time_id    = t.time_id
WHERE t.year = 2024
GROUP BY p.category;

-- 2. DICE: filter on MULTIPLE dimensions (Time + Product + Location)
SELECT p.category, l.region, SUM(f.amount) AS total_sales
FROM Fact_Sales f
JOIN Dim_Product  p ON f.product_id  = p.product_id
JOIN Dim_Location l ON f.location_id = l.location_id
JOIN Dim_Time     t ON f.time_id     = t.time_id
WHERE t.year = 2024
  AND p.category IN ('Audio', 'Computers')
  AND l.region   IN ('West', 'North')
GROUP BY p.category, l.region;

-- 3. ROLL-UP: go UP the hierarchy (Quarter -> Year -> Grand Total)
-- NULL in a column means a subtotal row. (UNION ALL works in every database)
SELECT * FROM (
    SELECT t.year AS year, t.quarter AS quarter, SUM(f.amount) AS total_sales
    FROM Fact_Sales f
    JOIN Dim_Time t ON f.time_id = t.time_id
    GROUP BY t.year, t.quarter
    UNION ALL
    SELECT t.year, NULL, SUM(f.amount)
    FROM Fact_Sales f
    JOIN Dim_Time t ON f.time_id = t.time_id
    GROUP BY t.year
    UNION ALL
    SELECT NULL, NULL, SUM(f.amount)
    FROM Fact_Sales f
) AS r
ORDER BY year IS NULL, year, quarter IS NULL, quarter;

-- 4. DRILL-DOWN: go DOWN the hierarchy (Year -> Quarter -> Month)
-- Level 1: Year
SELECT t.year, SUM(f.amount) AS total_sales
FROM Fact_Sales f
JOIN Dim_Time t ON f.time_id = t.time_id
GROUP BY t.year;

-- Level 2: Quarter (for 2024)
SELECT t.year, t.quarter, SUM(f.amount) AS total_sales
FROM Fact_Sales f
JOIN Dim_Time t ON f.time_id = t.time_id
WHERE t.year = 2024
GROUP BY t.year, t.quarter;

-- Level 3: Month (for Q1 2024)
SELECT t.quarter, t.month, SUM(f.amount) AS total_sales
FROM Fact_Sales f
JOIN Dim_Time t ON f.time_id = t.time_id
WHERE t.year = 2024 AND t.quarter = 'Q1'
GROUP BY t.quarter, t.month;

-- 5. PIVOT: rotate rows into columns (Category as rows, Quarters as columns)
SELECT p.category,
       SUM(CASE WHEN t.quarter = 'Q1' THEN f.amount ELSE 0 END) AS Q1,
       SUM(CASE WHEN t.quarter = 'Q2' THEN f.amount ELSE 0 END) AS Q2,
       SUM(CASE WHEN t.quarter = 'Q3' THEN f.amount ELSE 0 END) AS Q3,
       SUM(CASE WHEN t.quarter = 'Q4' THEN f.amount ELSE 0 END) AS Q4
FROM Fact_Sales f
JOIN Dim_Product p ON f.product_id = p.product_id
JOIN Dim_Time    t ON f.time_id    = t.time_id
WHERE t.year = 2024
GROUP BY p.category;
