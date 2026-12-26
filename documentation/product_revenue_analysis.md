# Product Revenue Analysis

## 1. Objective

The objective of this analysis is to identify the top 10 products generating the highest net revenue and understand their sales performance after adjusting for recorded cancelled invoices.

## 2. Business Questions

1. Which products generate the highest net revenue?
2. Which products have the highest net sales quantity?
3. How many original sales invoices contain each product?
4. Does the product with the highest sales quantity also generate the highest revenue?

## 3. Revenue Calculation Methodology

Net product revenue is calculated using:

**Net Revenue = Positive Sales Revenue + Recorded Cancellation Values**

The analysis includes:

- Original sales invoices with positive quantities.
- Cancellation invoices with negative quantities.
- Only records with positive unit prices.
- Excludes non-product codes such as POST, DOT, M, D, C2 and CRUK.

The most frequently recorded description for each StockCode is selected as its representative product name. This avoids using an arbitrary description when a product code has multiple descriptions.

## 4. SQL Query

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

## 5. Results – Top 10 Products by Net Revenue

| Rank | StockCode | Product | Net Quantity | Net Revenue (£) | Sales Invoices |
|---:|---|---|---:|---:|---:|
| 1 | 22423 | Regency Cake Stand 3 Tier | 13,022 | 164,762.19 | 1,988 |
| 2 | 85123A | White Hanging Heart T-Light Holder | 35,374 | 99,846.98 | 2,265 |
| 3 | 47566 | Party Bunting | 18,018 | 98,302.98 | 1,685 |
| 4 | 85099B | Jumbo Bag Red Retrospot | 47,359 | 92,356.03 | 2,089 |
| 5 | 23084 | Rabbit Night Light | 30,680 | 66,756.59 | 994 |
| 6 | 22086 | Paper Chain Kit 50's Christmas | 18,902 | 63,791.94 | 1,160 |
| 7 | 84879 | Assorted Colour Bird Ornament | 36,381 | 58,959.73 | 1,455 |
| 8 | 79321 | Chilli Lights | 10,226 | 53,768.06 | 661 |
| 9 | 22502 | Picnic Basket Wicker Small | 1,865 | 51,041.37 | 463 |
| 10 | 22197 | Popcorn Holder | 56,450 | 50,987.47 | 1,392 |

## 6. Key Business Insights

### Insight 1 – Highest Revenue Product

Regency Cake Stand 3 Tier is the highest revenue-generating product, with net revenue of £164,762.19.

### Insight 2 – Highest Quantity Sold

Popcorn Holder recorded the highest net quantity among the top 10 products, with 56,450 units.

### Insight 3 – Revenue vs Quantity

The product with the highest quantity sold is not necessarily the product generating the highest revenue.

Regency Cake Stand leads in revenue, whereas Popcorn Holder leads in quantity.

### Insight 4 – Strong Product Performers

Four products generated more than £90,000 in net revenue:

- Regency Cake Stand 3 Tier
- White Hanging Heart T-Light Holder
- Party Bunting
- Jumbo Bag Red Retrospot

These products are important contributors to product revenue.

## 7. Business Recommendations

1. Maintain sufficient inventory of high-revenue products to avoid stockouts.
2. Investigate why some products generate high quantities but comparatively lower revenue.
3. Consider product-specific promotions and bundling opportunities.
4. Monitor cancellation activity to understand its impact on product performance.
5. Evaluate product profitability separately using cost data, which is not available in this dataset.

## 8. Data Limitations

- The analysis covers recorded transactions from December 2010 to December 2011.
- Net revenue adjusts for recorded cancelled invoices only.
- Non-cancelled negative-quantity operational adjustments are excluded.
- Zero-price transactions and negative-price adjustments are excluded.
- Revenue does not represent profit because product costs and operating expenses are unavailable.
- The representative product description is selected by frequency; description variations may represent different product labels or operational notes.
- No unique transaction-line identifier is available to confirm whether every repeated line is a duplicate.

## 9. Conclusion

The analysis identifies Regency Cake Stand 3 Tier as the highest net revenue-generating product and Popcorn Holder as the highest-volume product among the top 10.

Adjusting for recorded cancellations provides a more meaningful view of product performance than considering positive sales alone.

This analysis can help businesses prioritise inventory, understand product demand and identify important revenue contributors.