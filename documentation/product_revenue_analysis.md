# Revenue Analysis – Customer Retention, Churn & Revenue Analytics

## 1. Project Overview

**Project:** Customer Retention, Churn & Revenue Analytics  
**Dataset:** UCI Online Retail Dataset  
**Database:** MySQL 8.0  
**Analysis Area:** Revenue Analysis

### Objective

The objective of this analysis is to understand the company's revenue performance, identify its strongest markets and products, analyse monthly revenue trends, and evaluate the impact of cancelled transactions.

The analysis focuses on the following business questions:

1. What is the total gross revenue?
2. How does revenue change month by month?
3. What is the month-over-month revenue growth?
4. Which countries generate the highest revenue?
5. Which countries have the highest average order value?
6. Which products generate the highest gross revenue?
7. What is the impact of cancelled invoices?
8. How does cancellation affect product revenue?
9. Which products generate the highest net revenue after cancellations?
10. Are product descriptions consistent across product codes?

---

## 2. Revenue Calculation Methodology

Before calculating revenue, transaction records were classified based on invoice number, quantity and unit price.

### Gross Revenue

Gross revenue includes positive sales from non-cancelled invoices.

**SQL conditions:**

```sql
WHERE InvoiceNo NOT LIKE 'C%'
  AND Quantity > 0
  AND UnitPrice > 0
```

Revenue calculation:

```sql
Quantity * UnitPrice
```

### Net Product Revenue After Recorded Cancellations

For product-level net revenue, original positive sales and recorded cancellation lines are included.

```sql
WHERE UnitPrice > 0
  AND (
      (InvoiceNo NOT LIKE 'C%' AND Quantity > 0)
      OR
      (InvoiceNo LIKE 'C%' AND Quantity < 0)
  )
```

### Important distinction

- Gross revenue represents positive sales before subtracting recorded cancellations.
- Net revenue in this project means revenue after recorded cancellation invoices.
- Non-cancelled negative-quantity adjustments and negative-price accounting adjustments are excluded from these revenue metrics.
- These figures should not be interpreted as net profit or complete accounting revenue.

---

## 3. Total Gross Revenue

### Business Question

What is the total gross revenue generated during the dataset period?

### SQL Logic

Calculate the sum of quantity multiplied by unit price, including only valid positive sales.

### Query

```sql
SELECT
    ROUND(SUM(Quantity * UnitPrice), 2) AS total_gross_revenue
FROM cleaned_online_retail
WHERE InvoiceNo NOT LIKE 'C%'
  AND Quantity > 0
  AND UnitPrice > 0;
```

### Result

| KPI | Value |
|---|---:|
| Total Gross Revenue | £10,666,684.54 |

### Business Insight

The business generated approximately **£10.67 million in gross sales** during the dataset period.

This provides the baseline for analysing monthly performance, country contributions and product performance.

---

## 4. Monthly Revenue Analysis

### Business Question

How does revenue change from month to month?

### Query

```sql
SELECT
    DATE_FORMAT(InvoiceDate, '%Y-%m') AS sales_month,
    ROUND(SUM(Quantity * UnitPrice), 2) AS monthly_revenue
FROM cleaned_online_retail
WHERE InvoiceNo NOT LIKE 'C%'
  AND Quantity > 0
  AND UnitPrice > 0
GROUP BY DATE_FORMAT(InvoiceDate, '%Y-%m')
ORDER BY sales_month;
```

### Results

| Month | Revenue (£) |
|---|---:|
| Dec 2010 | 823,746.14 |
| Jan 2011 | 691,364.56 |
| Feb 2011 | 523,631.89 |
| Mar 2011 | 717,639.36 |
| Apr 2011 | 537,808.62 |
| May 2011 | 770,536.02 |
| Jun 2011 | 761,739.90 |
| Jul 2011 | 719,221.19 |
| Aug 2011 | 759,138.38 |
| Sep 2011 | 1,058,590.17 |
| Oct 2011 | 1,154,979.30 |
| Nov 2011 | 1,509,496.33 |
| Dec 2011 | 638,792.68 |

### Business Insights

- November 2011 recorded the highest monthly revenue of **£1.51 million**.
- February 2011 recorded the lowest monthly revenue of **£523,631.89**.
- Revenue increased substantially from September through November.
- December 2011 revenue is lower partly because the dataset ends on 9 December 2011.

### Business Recommendation

The company should investigate the factors behind the strong September–November performance. Seasonal demand, promotional activity and product availability could be contributing factors, but further analysis is required to confirm them.

---

## 5. Month-over-Month Revenue Growth

### Business Question

What is the percentage increase or decrease in revenue compared with the previous month?

### SQL Concepts Used

- Common Table Expressions (CTEs)
- `LAG()` window function
- `IFNULL()`
- `NULLIF()`
- Percentage change calculation

### Query

```sql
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
```

### Results

| Month | MoM Growth |
|---|---:|
| Dec 2010 | 0.00% |
| Jan 2011 | -16.07% |
| Feb 2011 | -24.26% |
| Mar 2011 | +37.05% |
| Apr 2011 | -25.06% |
| May 2011 | +43.27% |
| Jun 2011 | -1.14% |
| Jul 2011 | -5.58% |
| Aug 2011 | +5.55% |
| Sep 2011 | +39.45% |
| Oct 2011 | +9.11% |
| Nov 2011 | +30.69% |
| Dec 2011 | -57.68% |

### Business Insights

- May 2011 recorded strong growth of 43.27%.
- September 2011 showed another significant increase of 39.45%.
- November 2011 achieved 30.69% growth compared with October.
- December's decline should not be interpreted as a full-month decline because the dataset ends on 9 December.

### Business Recommendation

Monitor monthly growth to identify periods of increasing or declining demand. Investigate significant changes to understand whether they are related to seasonality, product demand or sales activity.

**Note:** December 2010 has no previous month in this dataset. The query displays 0.00% for that first month as a presentation convention, not as a measured growth rate.

---

## 6. Revenue by Country

### Business Question

Which countries contribute the most revenue?

### Query

```sql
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
```

### Results

| Country | Revenue (£) | Orders | Customers |
|---|---:|---:|---:|
| United Kingdom | 9,025,222.08 | 18,019 | 3,920 |
| Netherlands | 285,446.34 | 94 | 9 |
| EIRE | 283,453.96 | 288 | 3 |
| Germany | 228,867.14 | 457 | 94 |
| France | 209,715.11 | 392 | 87 |
| Australia | 138,521.31 | 57 | 9 |
| Spain | 61,577.11 | 90 | 30 |
| Switzerland | 57,089.90 | 54 | 21 |
| Belgium | 41,196.34 | 98 | 25 |
| Sweden | 38,378.33 | 36 | 8 |

### Business Insights

- The United Kingdom is the largest market by a significant margin.
- UK revenue is approximately 84.6% of total gross revenue.
- The Netherlands and EIRE are the next largest markets by revenue.
- Germany and France show meaningful revenue contributions with more diversified customer bases than some other high-revenue markets.

### Business Recommendation

The company should protect its strong UK market while exploring opportunities to expand in other countries.

Further investigation of the Netherlands and EIRE is useful because their reported revenue is concentrated among a relatively small number of identified customers.

---

## 7. Average Order Value by Country

### Business Question

Which countries have the highest average revenue per order?

### Formula

Average Order Value (AOV):

`Total Revenue / Number of Distinct Orders`

### Query

```sql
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
```

### Results

| Country | Orders | Revenue (£) | AOV (£) |
|---|---:|---:|---:|
| Singapore | 7 | 21,279.29 | 3,039.90 |
| Netherlands | 94 | 285,446.34 | 3,036.66 |
| Australia | 57 | 138,521.31 | 2,430.20 |
| Japan | 19 | 37,416.37 | 1,969.28 |
| Lebanon | 1 | 1,693.88 | 1,693.88 |
| Hong Kong | 11 | 15,691.80 | 1,426.53 |
| Brazil | 1 | 1,143.60 | 1,143.60 |
| Sweden | 36 | 38,378.33 | 1,066.06 |
| Switzerland | 54 | 57,089.90 | 1,057.22 |
| Denmark | 18 | 18,955.34 | 1,053.07 |

### Business Insights

- Singapore has the highest AOV, but this is based on only 7 orders.
- The Netherlands also has a high AOV, supported by 94 orders.
- Lebanon and Brazil have only one order each, so their AOV values should not be treated as reliable indicators of market strength.
- A high AOV does not necessarily mean a country generates the highest total revenue.

### Business Recommendation

Consider both total revenue and order volume when evaluating markets. The Netherlands appears particularly interesting because its high AOV is supported by a larger order count than several other countries in this ranking.

---

## 8. Top 10 Products by Gross Revenue

### Business Question

Which products generate the highest gross revenue before accounting for cancellations?

### Query

```sql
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
```

### Results

| StockCode | Product | Quantity | Revenue (£) | Orders |
|---|---|---:|---:|---:|
| 22423 | REGENCY CAKESTAND 3 TIER | 13,879 | 174,484.74 | 1,988 |
| 23843 | PAPER CRAFT , LITTLE BIRDIE | 80,995 | 168,469.60 | 1 |
| 85123A | WHITE HANGING HEART T-LIGHT HOLDER | 37,952 | 106,471.28 | 2,265 |
| 47566 | PARTY BUNTING | 18,295 | 99,504.33 | 1,685 |
| 85099B | JUMBO BAG RED RETROSPOT | 48,474 | 94,340.05 | 2,089 |
| 23166 | MEDIUM CERAMIC TOP STORAGE JAR | 78,033 | 81,700.92 | 247 |
| 23084 | RABBIT NIGHT LIGHT | 30,788 | 66,964.99 | 994 |
| 22086 | PAPER CHAIN KIT 50'S CHRISTMAS | 19,355 | 64,952.29 | 1,160 |
| 84879 | ASSORTED COLOUR BIRD ORNAMENT | 36,461 | 59,094.93 | 1,455 |
| 79321 | CHILLI LIGHTS | 10,306 | 54,117.76 | 661 |

### Business Insights

- Regency Cake Stand is the highest gross-revenue product.
- Paper Craft, Little Birdie ranks second, but its revenue comes from just one unusually large transaction.
- Several other products generate revenue across hundreds or thousands of orders.

### Important Finding

StockCode 23843 requires additional investigation because its unusually high revenue may not represent a genuine completed sale.

The original transaction was later cancelled. This is why gross product rankings should not be considered final without analysing cancellations.

---

## 9. Cancellation Analysis

### Business Question

How many invoices and product lines were cancelled, and what was their financial value?

### Query

```sql
SELECT
    COUNT(DISTINCT InvoiceNo) AS cancelled_invoices,
    COUNT(*) AS cancelled_product_lines,
    SUM(ABS(Quantity)) AS cancelled_units,
    ROUND(SUM(Quantity * UnitPrice), 2) AS cancellation_value
FROM cleaned_online_retail
WHERE InvoiceNo LIKE 'C%'
  AND Quantity < 0
  AND UnitPrice > 0;
```

### Results

| KPI | Result |
|---|---:|
| Cancelled Invoices | 3,836 |
| Cancelled Product Lines | 9,288 |
| Cancelled Units | 277,574 |
| Cancellation Value | -£896,812.49 |

### Business Insights

- The dataset contains 3,836 cancelled invoices.
- These cancellations represent 9,288 product-line records.
- The total cancellation value is approximately £896,812.49.
- Cancellation records have a meaningful impact on product-level revenue calculations.

### Business Recommendation

Monitor cancellation activity by product and customer to identify products with unusually high cancellation rates and possible operational issues.

---

## 10. Investigation of an Unusually High-Value Transaction

### Business Question

Why did Paper Craft, Little Birdie (StockCode 23843) rank so highly in gross revenue?

### Query

```sql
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
```

### Results

| InvoiceNo | Quantity | Unit Price (£) | Line Value (£) |
|---|---:|---:|---:|
| 581483 | 80,995 | 2.08 | 168,469.60 |
| C581484 | -80,995 | 2.08 | -168,469.60 |

### Investigation Findings

- The original invoice recorded 80,995 units.
- The original transaction generated a line value of £168,469.60.
- A corresponding cancellation invoice recorded -80,995 units.
- The cancellation value was -£168,469.60.
- Both transactions relate to the same product and customer.

### Conclusion

The original sale was completely offset by its recorded cancellation.

This demonstrates why cancellation records must be included when analysing net product revenue.

---

## 11. Top 10 Products by Net Revenue After Cancellations

### Business Question

Which products generate the highest revenue after accounting for recorded cancellations?

### Query

```sql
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
```

### Results

| StockCode | Product | Net Quantity | Net Revenue (£) | Invoice Count |
|---|---|---:|---:|---:|
| 22423 | REGENCY CAKESTAND 3 TIER | 13,022 | 164,762.19 | 2,168 |
| 85123A | WHITE HANGING HEART T-LIGHT HOLDER | 35,374 | 99,846.98 | 2,307 |
| 47566 | PARTY BUNTING | 18,018 | 98,302.98 | 1,705 |
| 85099B | JUMBO BAG RED RETROSPOT | 47,359 | 92,356.03 | 2,132 |
| 23084 | RABBIT NIGHT LIGHT | 30,680 | 66,756.59 | 1,009 |
| 22086 | PAPER CHAIN KIT 50'S CHRISTMAS | 18,902 | 63,791.94 | 1,170 |
| 84879 | ASSORTED COLOUR BIRD ORNAMENT | 36,381 | 58,959.73 | 1,467 |
| 79321 | CHILLI LIGHTS | 10,226 | 53,768.06 | 667 |
| 22502 | PICNIC BASKET WICKER SMALL | 1,865 | 51,041.37 | 472 |
| 22197 | POPCORN HOLDER | 56,450 | 50,987.47 | 1,442 |

### Business Insights

- Regency Cake Stand remains the highest net-revenue product.
- Paper Craft, Little Birdie no longer appears in the top 10 because its original sale was completely cancelled.
- White Hanging Heart T-Light Holder ranks second by net revenue.
- Popcorn Holder has the highest net quantity among these top 10 products.

### Business Recommendation

Use net revenue after recorded cancellations for product-performance decisions rather than relying only on gross revenue rankings.

---

## 12. Product Description Consistency Analysis

### Business Question

Do individual product codes have multiple descriptions?

### Query

```sql
SELECT
    StockCode,
    COUNT(DISTINCT Description) AS description_variants
FROM cleaned_online_retail
WHERE Description IS NOT NULL
GROUP BY StockCode
HAVING COUNT(DISTINCT Description) > 1
ORDER BY description_variants DESC;
```

### Findings

Several product codes have multiple descriptions.

Examples from the analysis:

| StockCode | Number of Description Variants |
|---|---:|
| 20713 | 7 |
| 23084 | 7 |
| 21830 | 6 |
| 85175 | 6 |
| 22423 | 3 |
| 85123A | 4 |

### Business Insight

A single product code can have multiple descriptions due to inconsistent naming, operational notes, damaged-product descriptions or other data-entry variations.

Using `MAX(Description)` alone may therefore select a description that is not the most representative product name.

### Further Investigation

The frequency of descriptions was checked for the top 10 net-revenue products.

Example query:

```sql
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
```

### Representative Product Description Results

The most frequently occurring description was selected for each top product.

| StockCode | Representative Product Name | Records |
|---|---|---:|
| 22086 | PAPER CHAIN KIT 50'S CHRISTMAS | 1,210 |
| 22197 | POPCORN HOLDER | 865 |
| 22423 | REGENCY CAKESTAND 3 TIER | 2,200 |
| 22502 | PICNIC BASKET WICKER SMALL | 477 |
| 23084 | RABBIT NIGHT LIGHT | 1,051 |
| 47566 | PARTY BUNTING | 1,727 |
| 79321 | CHILLI LIGHTS | 679 |
| 84879 | ASSORTED COLOUR BIRD ORNAMENT | 1,501 |
| 85099B | JUMBO BAG RED RETROSPOT | 2,159 |
| 85123A | WHITE HANGING HEART T-LIGHT HOLDER | 2,369 |

---

## 13. Final Top 10 Products by Net Revenue with Representative Names

### Business Objective

Combine net product revenue with the most frequently occurring description for each product code.

This produces a more reliable product-performance report.

### SQL Concepts Used

- CTEs
- `SUM()`
- `COUNT(DISTINCT)`
- `ROW_NUMBER()`
- Window functions
- `LEFT JOIN`

### Query

```sql
WITH product_revenue AS (
    SELECT
        StockCode,
        SUM(Quantity) AS net_quantity,
        ROUND(SUM(Quantity * UnitPrice), 2) AS net_revenue,
        COUNT(DISTINCT CASE
            WHEN InvoiceNo NOT LIKE 'C%' AND Quantity > 0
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
```

### Final Results

| StockCode | Product Name | Net Quantity | Net Revenue (£) | Sales Invoices |
|---|---|---:|---:|---:|
| 22423 | REGENCY CAKESTAND 3 TIER | 13,022 | 164,762.19 | 1,988 |
| 85123A | WHITE HANGING HEART T-LIGHT HOLDER | 35,374 | 99,846.98 | 2,265 |
| 47566 | PARTY BUNTING | 18,018 | 98,302.98 | 1,685 |
| 85099B | JUMBO BAG RED RETROSPOT | 47,359 | 92,356.03 | 2,089 |
| 23084 | RABBIT NIGHT LIGHT | 30,680 | 66,756.59 | 994 |
| 22086 | PAPER CHAIN KIT 50'S CHRISTMAS | 18,902 | 63,791.94 | 1,160 |
| 84879 | ASSORTED COLOUR BIRD ORNAMENT | 36,381 | 58,959.73 | 1,455 |
| 79321 | CHILLI LIGHTS | 10,226 | 53,768.06 | 661 |
| 22502 | PICNIC BASKET WICKER SMALL | 1,865 | 51,041.37 | 463 |
| 22197 | POPCORN HOLDER | 56,450 | 50,987.47 | 1,392 |

### Business Insights

1. Regency Cake Stand is the highest net-revenue product, generating £164,762.19.
2. White Hanging Heart T-Light Holder ranks second with £99,846.98.
3. Party Bunting and Jumbo Bag Red Retrospot are also strong revenue contributors.
4. Popcorn Holder has the highest net quantity among these products.
5. The representative-description method improves product naming consistency.

---

## 14. Overall Revenue Analysis Summary

| KPI | Result |
|---|---:|
| Total Gross Revenue | £10,666,684.54 |
| Cancellation Value | -£896,812.49 |
| Revenue After Recorded Cancellations | £9,769,872.05 |
| Cancelled Invoices | 3,836 |
| Cancelled Product Lines | 9,288 |
| Cancelled Units | 277,574 |
| Highest Revenue Month | November 2011 |
| Highest Revenue Country | United Kingdom |
| Highest Gross-Revenue Product | Regency Cake Stand 3 Tier |
| Highest Net-Revenue Product | Regency Cake Stand 3 Tier |

**Calculation:**

£10,666,684.54 - £896,812.49 = £9,769,872.05

This is revenue after recorded cancellations only. It excludes non-cancelled negative-quantity adjustments and negative-price accounting adjustments.

---

## 15. Key Business Findings

### 1. Strong UK Market Contribution

The United Kingdom contributes approximately 84.6% of total gross revenue, making it the company's dominant market.

### 2. Strong Performance Towards Year-End

Revenue increased substantially from September through November 2011, with November recording the highest monthly revenue.

### 3. Cancellation Activity Affects Revenue

Recorded cancellations reduced gross sales by approximately £896,812.49.

### 4. Product Rankings Change After Cancellations

Paper Craft, Little Birdie ranked second in gross product revenue but disappeared from the top 10 after its complete cancellation was included.

### 5. Regency Cake Stand Is a Strong Performer

Regency Cake Stand 3 Tier is the leading product by both gross and net revenue.

### 6. Product Description Inconsistency Exists

Multiple descriptions for the same product code can create inaccurate product reporting. Selecting the most frequent description improves consistency.

---

## 16. Business Recommendations

1. **Protect the UK market:** Maintain product availability and customer experience in the company's largest revenue-generating market.

2. **Explore international opportunities:** Investigate the Netherlands, Germany and France for potential growth.

3. **Monitor cancellations:** Track cancellation rates by product and customer to identify potential operational issues.

4. **Prioritise high-performing products:** Ensure sufficient inventory for products such as Regency Cake Stand, White Hanging Heart and Party Bunting.

5. **Investigate seasonal performance:** Analyse the strong revenue growth between September and November to understand seasonal demand.

6. **Improve product master data:** Standardise descriptions to support accurate product-level reporting.

---

## 17. Limitations

1. The dataset covers December 2010 to December 2011 only.
2. December 2011 is incomplete because the dataset ends on 9 December 2011.
3. Revenue calculations exclude zero-price and negative-price records.
4. Non-cancelled negative-quantity adjustments are excluded from revenue calculations because their exact business meaning is not established.
5. Cancellation analysis covers recorded cancellation invoices only.
6. Revenue is not equivalent to profit because cost of goods, operating expenses and other costs are not available.
7. Product descriptions are inconsistent for some product codes.
8. The dataset does not provide a complete accounting ledger.
9. Country-level AOV can be distorted by very small order counts.

---

## 18. Conclusion

The Revenue Analysis provides an overview of the company's sales performance across months, countries and products.

The company generated £10.67 million in gross positive sales during the dataset period. After subtracting recorded cancellation values, revenue was approximately £9.77 million.

The United Kingdom was the dominant market, November 2011 was the strongest revenue month, and Regency Cake Stand 3 Tier was the highest net-revenue product.

The analysis also identified important data-quality and business considerations, including cancelled high-value transactions, inconsistent product descriptions and incomplete year-end data.

These findings provide a foundation for the next stage of the project: **Customer Analysis**, where customer purchasing behaviour, repeat purchases, retention and churn will be investigated.

---

**SQL Script:** `sql/revenue_analysis/revenue_analysis.sql`  
**Documentation:** `documentation/revenue_analysis.md`  
**Database:** MySQL 8.0  
**Dataset Source:** [UCI Online Retail Dataset](https://archive.ics.uci.edu/dataset/352/online+retail)