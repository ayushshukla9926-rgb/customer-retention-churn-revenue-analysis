-- ============================================================
-- Project: Customer Retention, Churn & Revenue Analytics
-- Phase: Exploratory Data Analysis (EDA)
-- Database: customer_retention_churn_revenue_analysis
-- Source table: raw_online_retail
--
-- IMPORTANT:
-- 1. This script only reads the raw table. It does not modify data.
-- 2. Run sections individually in MySQL Workbench.
-- 3. If your database has a different name, update the USE statement.
-- ============================================================

USE customer_retention_churn_revenue_analysis;

-- Q1. Total number of rows
SELECT COUNT(*) AS total_records
FROM raw_online_retail;

-- Q2. Distinct customers (NULL/blank values are not counted by COUNT DISTINCT,
-- but blank strings are counted, so use the cleaned expression below.)
SELECT COUNT(DISTINCT NULLIF(TRIM(CustomerID), '')) AS distinct_customers
FROM raw_online_retail;

-- Q3. Distinct invoices
SELECT COUNT(DISTINCT InvoiceNo) AS total_invoices
FROM raw_online_retail;

-- Q4. Distinct products
SELECT COUNT(DISTINCT StockCode) AS total_products
FROM raw_online_retail;

-- Q5. Preview records and inspect table structure
SELECT *
FROM raw_online_retail
LIMIT 10;

DESCRIBE raw_online_retail;

-- Q6. Missing CustomerID values (NULL or blank)
SELECT
    COUNT(*) AS total_records,
    SUM(CASE
            WHEN CustomerID IS NULL OR TRIM(CustomerID) = ''
            THEN 1 ELSE 0
        END) AS missing_customer_ids
FROM raw_online_retail;

-- Q7. Missing product descriptions
SELECT COUNT(*) AS missing_descriptions
FROM raw_online_retail
WHERE Description IS NULL OR TRIM(Description) = '';

-- Q8. Negative and zero quantities
SELECT
    SUM(CASE WHEN Quantity < 0 THEN 1 ELSE 0 END) AS negative_quantity_records,
    SUM(CASE WHEN Quantity = 0 THEN 1 ELSE 0 END) AS zero_quantity_records
FROM raw_online_retail;

-- Q9. Negative and zero unit prices
SELECT
    SUM(CASE WHEN UnitPrice < 0 THEN 1 ELSE 0 END) AS negative_prices,
    SUM(CASE WHEN UnitPrice = 0 THEN 1 ELSE 0 END) AS zero_prices
FROM raw_online_retail;

-- Inspect non-positive unit prices
SELECT *
FROM raw_online_retail
WHERE UnitPrice <= 0
ORDER BY UnitPrice;

-- Q10. Count cancelled invoices (invoice number begins with C)
SELECT COUNT(DISTINCT InvoiceNo) AS cancelled_invoices
FROM raw_online_retail
WHERE InvoiceNo LIKE 'C%';

-- Inspect a sample of cancelled invoice rows
SELECT *
FROM raw_online_retail
WHERE InvoiceNo LIKE 'C%'
LIMIT 20;

-- Q11A. Exact duplicate groups: identical values across all source columns.
-- This can be resource-intensive; run separately if needed.
SELECT
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    UnitPrice,
    CustomerID,
    Country,
    COUNT(*) AS duplicate_count
FROM raw_online_retail
GROUP BY
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    UnitPrice,
    CustomerID,
    Country
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;

-- Q11B. Repeated invoice/product combinations.
-- These are NOT automatically exact duplicates; inspect before treatment.
SELECT
    InvoiceNo,
    StockCode,
    COUNT(*) AS occurrences
FROM raw_online_retail
GROUP BY InvoiceNo, StockCode
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 20;

-- Q12. Validate date strings against the imported format
SELECT COUNT(*) AS invalid_dates
FROM raw_online_retail
WHERE STR_TO_DATE(InvoiceDate, '%d-%m-%Y %H:%i') IS NULL;

-- Q13A. Quantity range and average
SELECT
    MIN(Quantity) AS minimum_quantity,
    MAX(Quantity) AS maximum_quantity,
    AVG(Quantity) AS average_quantity
FROM raw_online_retail;

-- Q13B. Inspect the extreme quantity records
SELECT *
FROM raw_online_retail
WHERE Quantity = -80995
   OR Quantity = 80995;

-- Optional: verify the extreme positive and negative entries belong to
-- the same customer/product and have equal-and-opposite quantities.
SELECT
    InvoiceNo,
    StockCode,
    Quantity,
    UnitPrice,
    CustomerID,
    Country
FROM raw_online_retail
WHERE CustomerID = '16446'
  AND StockCode = '23843'
  AND InvoiceNo IN ('581483', 'C581484')
ORDER BY InvoiceDate;
