```sql
/*
=========================================================
PROJECT: Customer Retention, Churn & Revenue Analytics
DATASET: UCI Online Retail
DATABASE: MySQL 8.0

FILE: revenue_analysis.sql

PURPOSE:
Analyse gross revenue, monthly revenue trends, country
performance, average order value, product performance,
and the impact of cancelled invoices.

REVENUE RULES:
1. Exclude cancelled invoices from gross sales.
2. Include only positive quantities.
3. Include only positive unit prices.
4. Exclude non-product codes from product analysis.
5. Include recorded cancellations separately when
   calculating product net revenue.

=========================================================
*/


-- =====================================================
-- 1. TOTAL GROSS REVENUE
-- Business Question:
-- What is the total gross revenue generated?
-- =====================================================

SELECT
    ROUND(SUM(Quantity * UnitPrice), 2) AS total_gross_revenue
FROM cleaned_online_retail
WHERE InvoiceNo NOT LIKE 'C%'
  AND Quantity > 0
  AND UnitPrice > 0;


-- =====================================================
-- 2. MONTHLY REVENUE
-- Business Question:
-- How does revenue change from month to month?
-- =====================================================

SELECT
    DATE_FORMAT(InvoiceDate, '%Y-%m') AS sales_month,
    ROUND(SUM(Quantity * UnitPrice), 2) AS monthly_revenue
FROM cleaned_online_retail
WHERE InvoiceNo NOT LIKE 'C%'
  AND Quantity > 0
  AND UnitPrice > 0
GROUP BY DATE_FORMAT(InvoiceDate, '%Y-%m')
ORDER BY sales_month;


-- =====================================================
-- 3. MONTH-OVER-MONTH REVENUE GROWTH
-- Business Question:
-- What is the percentage increase or decrease
-- in revenue compared with the previous month?
-- =====================================================

WITH monthly_revenue AS (
    SELECT
        DATE_FORMAT(InvoiceDate, '%Y-%m') AS sales_month,
        SUM(Quantity * UnitPrice) AS revenue
    FROM cleaned_online_retail
    WHERE InvoiceNo NOT LIKE 'C%'
      AND Quantity > 0
      AND UnitPrice > 0
    GROUP BY DATE_FORMAT(InvoiceDate, '%Y-%m')
),
previous_month AS (
    SELECT
        sales_month,
        revenue,
        LAG(revenue) OVER (
            ORDER BY sales_month
        ) AS previous_revenue
    FROM monthly_revenue
)
SELECT
    sales_month,
    ROUND(revenue, 2) AS monthly_revenue,
    ROUND(IFNULL(previous_revenue, 0), 2) AS previous_month_revenue,
    ROUND(
        IFNULL(
            (revenue - previous_revenue)
            / NULLIF(previous_revenue, 0) * 100,
            0
        ),
        2
    ) AS mom_growth_percentage
FROM previous_month
ORDER BY sales_month;


-- =====================================================
-- 4. REVENUE BY COUNTRY
-- Business Question:
-- Which countries contribute the most revenue?
-- =====================================================

SELECT
    Country,
    ROUND(SUM(Quantity * UnitPrice), 2) AS total_revenue,
    COUNT(DISTINCT InvoiceNo) AS total_orders,
    COUNT(DISTINCT CustomerID) AS total_customers
FROM cleaned_online_retail
WHERE InvoiceNo NOT LIKE 'C%'
  AND Quantity > 0
  AND UnitPrice > 0
GROUP BY Country
ORDER BY total_revenue DESC
LIMIT 10;


-- =====================================================
-- 5. AVERAGE ORDER VALUE BY COUNTRY
-- Business Question:
-- Which countries have the highest average
-- revenue per order?
-- =====================================================

SELECT
    Country,
    COUNT(DISTINCT InvoiceNo) AS total_orders,
    ROUND(SUM(Quantity * UnitPrice), 2) AS total_revenue,
    ROUND(
        SUM(Quantity * UnitPrice)
        / COUNT(DISTINCT InvoiceNo),
        2
    ) AS average_order_value
FROM cleaned_online_retail
WHERE InvoiceNo NOT LIKE 'C%'
  AND Quantity > 0
  AND UnitPrice > 0
GROUP BY Country
ORDER BY average_order_value DESC
LIMIT 10;


-- =====================================================
-- 6. TOP 10 PRODUCTS BY GROSS REVENUE
-- Business Question:
-- Which products generate the highest gross revenue?
--
-- Note:
-- This is gross product revenue. A product may still
-- appear here even if its original sale was later
-- cancelled. Cancellation impact is analysed separately.
-- =====================================================

SELECT
    StockCode,
    MAX(Description) AS product_name,
    SUM(Quantity) AS total_quantity_sold,
    ROUND(SUM(Quantity * UnitPrice), 2) AS total_revenue,
    COUNT(DISTINCT InvoiceNo) AS total_orders
FROM cleaned_online_retail
WHERE InvoiceNo NOT LIKE 'C%'
  AND Quantity > 0
  AND UnitPrice > 0
  AND StockCode NOT IN ('POST', 'DOT', 'M', 'D', 'C2', 'CRUK')
GROUP BY StockCode
ORDER BY total_revenue DESC
LIMIT 10;


-- =====================================================
-- 7. CANCELLATION ANALYSIS
-- Business Question:
-- How many invoices and product lines were cancelled,
-- and what was their financial value?
-- =====================================================

SELECT
    COUNT(DISTINCT InvoiceNo) AS cancelled_invoices,
    COUNT(*) AS cancelled_product_lines,
    SUM(ABS(Quantity)) AS cancelled_units,
    ROUND(SUM(Quantity * UnitPrice), 2) AS cancellation_value
FROM cleaned_online_retail
WHERE InvoiceNo LIKE 'C%'
  AND Quantity < 0
  AND UnitPrice > 0;


-- =====================================================
-- 8. INVESTIGATING A HIGH-VALUE PRODUCT TRANSACTION
-- Business Question:
-- Why did StockCode 23843 rank unusually high
-- in gross product revenue?
--
-- This query checks the original sale and its
-- corresponding cancellation.
-- =====================================================

SELECT
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    UnitPrice,
    Quantity * UnitPrice AS line_value,
    InvoiceDate,
    CustomerID,
    Country
FROM cleaned_online_retail
WHERE InvoiceNo IN ('581483', 'C581484')
  AND StockCode = '23843'
ORDER BY InvoiceDate;


-- =====================================================
-- 9. TOP 10 PRODUCTS BY NET REVENUE AFTER CANCELLATIONS
-- Business Question:
-- Which products generate the highest revenue after
-- accounting for recorded cancellation invoices?
--
-- Includes:
-- Positive quantities from normal invoices.
-- Negative quantities from cancellation invoices.
--
-- Excludes:
-- Non-cancelled negative-quantity adjustments,
-- zero/negative prices, and non-product codes.
-- =====================================================

SELECT
    StockCode,
    MAX(Description) AS product_name,
    SUM(Quantity) AS net_quantity,
    ROUND(SUM(Quantity * UnitPrice), 2) AS net_revenue,
    COUNT(DISTINCT InvoiceNo) AS invoice_count
FROM cleaned_online_retail
WHERE UnitPrice > 0
  AND (
      (InvoiceNo NOT LIKE 'C%' AND Quantity > 0)
      OR
      (InvoiceNo LIKE 'C%' AND Quantity < 0)
  )
  AND StockCode NOT IN ('POST', 'DOT', 'M', 'D', 'C2', 'CRUK')
GROUP BY StockCode
ORDER BY net_revenue DESC
LIMIT 10;


-- =====================================================
-- 10. PRODUCT DESCRIPTION VALIDATION
-- Business Question:
-- Do individual product codes have multiple descriptions?
--
-- Purpose:
-- Identify inconsistent product descriptions before
-- selecting a representative product name.
-- =====================================================

SELECT
    StockCode,
    COUNT(DISTINCT Description) AS description_variants
FROM cleaned_online_retail
WHERE Description IS NOT NULL
GROUP BY StockCode
HAVING COUNT(DISTINCT Description) > 1
ORDER BY description_variants DESC;


-- =====================================================
-- 11. DESCRIPTION FREQUENCY FOR TOP 10 NET-REVENUE
--     PRODUCTS
-- Business Question:
-- Which descriptions occur most frequently for each
-- of the top 10 products?
-- =====================================================

SELECT
    StockCode,
    Description,
    COUNT(*) AS record_count
FROM cleaned_online_retail
WHERE StockCode IN (
    '22423', '85123A', '47566', '85099B',
    '23084', '22086', '84879', '79321',
    '22502', '22197'
)
AND Description IS NOT NULL
GROUP BY StockCode, Description
ORDER BY StockCode, record_count DESC;


-- =====================================================
-- 12. FINAL TOP 10 PRODUCTS BY NET REVENUE
--     WITH REPRESENTATIVE PRODUCT NAMES
--
-- Business Question:
-- What are the top 10 products by net revenue after
-- recorded cancellations, using the most frequent
-- description as the representative product name?
--
-- sales_invoices counts only original positive sales
-- invoices, not cancellation invoices.
-- =====================================================

WITH product_revenue AS (
    SELECT
        StockCode,
        SUM(Quantity) AS net_quantity,
        ROUND(SUM(Quantity * UnitPrice), 2) AS net_revenue,
        COUNT(DISTINCT CASE
            WHEN InvoiceNo NOT LIKE 'C%'
             AND Quantity > 0
            THEN InvoiceNo
        END) AS sales_invoices
    FROM cleaned_online_retail
    WHERE UnitPrice > 0
      AND (
          (InvoiceNo NOT LIKE 'C%' AND Quantity > 0)
          OR
          (InvoiceNo LIKE 'C%' AND Quantity < 0)
      )
      AND StockCode NOT IN ('POST', 'DOT', 'M', 'D', 'C2', 'CRUK')
    GROUP BY StockCode
),
description_counts AS (
    SELECT
        StockCode,
        Description,
        COUNT(*) AS record_count
    FROM cleaned_online_retail
    WHERE Description IS NOT NULL
    GROUP BY StockCode, Description
),
ranked_descriptions AS (
    SELECT
        StockCode,
        Description,
        ROW_NUMBER() OVER (
            PARTITION BY StockCode
            ORDER BY record_count DESC, Description
        ) AS rn
    FROM description_counts
)
SELECT
    p.StockCode,
    d.Description AS product_name,
    p.net_quantity,
    p.net_revenue,
    p.sales_invoices
FROM product_revenue p
LEFT JOIN ranked_descriptions d
    ON p.StockCode = d.StockCode
   AND d.rn = 1
ORDER BY p.net_revenue DESC
LIMIT 10;


/*
=========================================================
END OF REVENUE ANALYSIS
=========================================================

IMPORTANT INTERPRETATION NOTES:

1. Gross revenue represents positive sales before
   subtracting recorded cancellations.

2. Net product revenue in this analysis includes
   cancellation invoices but excludes non-cancelled
   negative-quantity adjustments.

3. The dataset does not provide a complete accounting
   ledger. Therefore, this measure should be described
   as revenue after recorded cancellations, not profit.

4. December 2011 is an incomplete month because the
   dataset ends on 9 December 2011.

5. Product descriptions can vary for the same StockCode.
   The final query uses the most frequent description
   as the representative product name.

=========================================================
*/
```