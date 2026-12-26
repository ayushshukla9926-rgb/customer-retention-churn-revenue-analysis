# Data Cleaning Log – Customer Retention, Churn & Revenue Analytics

## 1. Project Information

- **Project:** Customer Retention, Churn & Revenue Analytics
- **Database:** MySQL 8.0
- **Dataset:** UCI Online Retail Dataset
- **Original table:** `raw_online_retail`
- **Cleaned table:** `cleaned_online_retail`
- **Original records:** 541,909
- **Cleaned records:** 541,909

## 2. Data Cleaning Objective

The objective of this phase was to improve data consistency and reliability while preserving the original dataset.

The raw table was kept unchanged. All cleaning operations were performed on a separate table named `cleaned_online_retail`.

No records were deleted during this cleaning phase.

## 3. Cleaning Operations Performed

### 3.1 Created the Cleaned Table

Created a separate table from the raw dataset and converted `InvoiceDate` from text into the MySQL DATETIME format.

```sql
CREATE TABLE cleaned_online_retail AS
SELECT
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    STR_TO_DATE(InvoiceDate, '%d-%m-%Y %H:%i') AS InvoiceDate,
    UnitPrice,
    CustomerID,
    Country
FROM raw_online_retail;
```

### 3.2 Standardised Missing Values

Converted empty or whitespace-only values in `CustomerID` and `Description` into SQL NULL values.

```sql
UPDATE cleaned_online_retail
SET CustomerID = NULL
WHERE TRIM(CustomerID) = '';

UPDATE cleaned_online_retail
SET Description = NULL
WHERE TRIM(Description) = '';
```

**Reason:** Standardising missing values makes them easier to identify and handle during analysis.

### 3.3 Transaction Classification

Classified transactions into three categories:

| Transaction type | Records |
|---|---:|
| Normal Transaction | 531,285 |
| Cancelled Invoice | 9,288 |
| Negative Quantity (non-cancelled) | 1,336 |
| **Total** | **541,909** |

Cancellation records were identified using invoice numbers beginning with `C`.

**Decision:**
- Retain all cancelled invoice records.
- Retain negative quantities outside cancelled invoices as unclassified adjustments.
- Exclude these categories from normal sales calculations where appropriate.

### 3.4 Missing Value Investigation

Initial investigation identified:

| Data quality issue | Records |
|---|---:|
| Missing CustomerID | 135,080 |
| Missing Description | 1,454 |

Missing CustomerIDs cannot reliably be assigned to individual customers. Such records will be excluded from customer-level retention and churn calculations where customer identification is required.

Missing descriptions are retained because the remaining transaction information may still be useful.

### 3.5 Duplicate Record Investigation

The investigation identified:

| Metric | Records |
|---|---:|
| Exact duplicate groups | 4,879 |
| Rows belonging to duplicate groups | 10,147 |
| Extra repeated rows | 5,268 |

Invoice `555524` was investigated to understand repeated product records.

The investigation showed that identical product records can occur multiple times within the same invoice. However, the dataset does not provide a unique transaction-line identifier to establish whether every repetition is an accidental duplicate.

**Decision:** All repeated records are retained. They are documented as potential duplicates rather than confirmed errors.

### 3.6 Description Whitespace Cleaning

Found 113,452 records containing leading or trailing spaces in the `Description` column.

Removed unnecessary spaces using:

```sql
UPDATE cleaned_online_retail
SET Description = TRIM(Description)
WHERE Description IS NOT NULL
  AND Description <> TRIM(Description);
```

**Verification result:** 0 records with extra spaces.

### 3.7 Other Column Formatting Checks

Checked the following columns for leading and trailing spaces:

| Column | Records with extra spaces |
|---|---:|
| StockCode | 0 |
| InvoiceNo | 0 |
| Country | 0 |
| CustomerID | 0 |

No updates were required for these columns.

### 3.8 UnitPrice Investigation

The price validation produced:

| Price category | Records |
|---|---:|
| Positive Price | 539,388 |
| Zero Price | 2,519 |
| Negative Price | 2 |

Investigation of the two negative-price records identified accounting adjustments described as `Adjust bad debt`.

**Decision:**
- Retain positive-price records.
- Retain zero-price records because they may represent free products or other operational transactions.
- Retain negative-price accounting adjustments but exclude them from normal product revenue calculations.

### 3.9 Quantity Investigation

The quantity validation produced:

| Quantity category | Records |
|---|---:|
| Positive Quantity | 531,285 |
| Negative Quantity | 10,624 |
| Zero Quantity | 0 |

Negative quantities were further classified into:

- 9,288 records belonging to cancelled invoices.
- 1,336 negative-quantity records outside cancelled invoices.

**Decision:** Retain all records. Negative quantities will be handled separately during sales and returns analysis.

## 4. Final Data Quality Decisions

| Issue | Action taken |
|---|---|
| Empty CustomerID | Standardised to NULL |
| Empty Description | Standardised to NULL |
| Leading/trailing spaces in Description | Removed using TRIM() |
| Spaces in other checked columns | No changes required |
| Cancelled invoices | Retained and classified |
| Negative quantities | Retained and classified |
| Zero UnitPrice | Retained |
| Negative UnitPrice | Retained; accounting adjustments excluded from normal product revenue |
| Potential duplicates | Retained; documented as uncertain |

## 5. Final Record Count Validation

The final validation compared the original and cleaned tables.

| Table | Records |
|---|---:|
| `raw_online_retail` | 541,909 |
| `cleaned_online_retail` | 541,909 |

**Result:** No records were deleted during the cleaning process.

## 6. Important Analytical Considerations

1. Cancelled invoices must be excluded from normal sales calculations when calculating gross sales.
2. Negative quantities outside cancelled invoices should be treated separately because their exact business meaning is uncertain.
3. Missing CustomerIDs must not be treated as identifiable customers.
4. Zero-price transactions should not contribute to monetary revenue.
5. Negative-price accounting adjustments must be excluded from normal product revenue.
6. Potential duplicate records are retained because their validity cannot be established conclusively.
7. Customer inactivity and churn must be defined using an explicit observation date and inactivity threshold.

## 7. Conclusion

The data-cleaning phase improved consistency without deleting original transaction records.

A separate cleaned table is now available for subsequent SQL analysis.

The next phase will focus on preparing reliable sales and customer-level datasets for revenue analysis, customer retention, repeat purchasing and churn analysis.

---

**Dataset Source:** UCI Machine Learning Repository – Online Retail Dataset  
https://archive.ics.uci.edu/dataset/352/online+retail

**Dataset Licence:** CC BY 4.0  
https://creativecommons.org/licenses/by/4.0/ अभी तो डाटा एक्सपोरेशन है ना? ये सट्प किया था स्लो काम करता कौन सी free in day, table create me so