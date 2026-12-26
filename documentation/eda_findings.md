# Exploratory Data Analysis (EDA) Findings

## Project
**Customer Retention, Churn & Revenue Analytics Using MySQL 8.0**

## Dataset
UCI Online Retail dataset. The raw source table is `raw_online_retail`.
The dataset contains invoice-line records: one row represents a product line,
not necessarily one complete order.

Source: https://archive.ics.uci.edu/dataset/352/online+retail  
Licence: CC BY 4.0 — https://creativecommons.org/licenses/by/4.0/

## EDA results

| Check | Result |
|---|---:|
| Total records | 541,909 |
| Missing CustomerID (NULL or blank) | 135,080 |
| Missing CustomerID percentage | 24.93% |
| Missing descriptions | 1,454 |
| Negative quantity records | 10,624 |
| Zero quantity records | 0 |
| Negative unit prices | 2 |
| Zero unit prices | 2,519 |
| Cancelled invoices (distinct InvoiceNo beginning with C) | 3,836 |
| Exact duplicate groups | 4,702 |
| Rows within exact duplicate groups | 9,518 |
| Extra copies beyond one retained row per group | 4,816 |
| Invalid date strings | 0 |
| Minimum quantity | -80,995 |
| Maximum quantity | 80,995 |
| Average quantity per row | 9.5522 |

## Findings and interpretation

### 1. Missing customer identifiers
135,080 rows (24.93%) have a missing CustomerID, counting both SQL NULL
and blank strings. These rows cannot be reliably attributed to an individual
customer. Exclude them from customer-level retention, churn and RFM analysis.
They may still be considered in transaction-level reporting when the
transaction otherwise qualifies.

### 2. Missing product descriptions
1,454 rows have a NULL or blank description. Do not delete these rows
automatically. Product-level reporting may need to exclude or separately
label records without a usable description.

### 3. Negative quantities
There are 10,624 rows with negative quantities and no zero-quantity rows.
Negative quantities can represent cancellations/returns or other reversals.
They should be analysed separately and included appropriately when calculating
net revenue. Do not treat every negative quantity as an ordinary sale.

### 4. Non-positive unit prices
There are 2 negative-price rows and 2,519 zero-price rows.
The two negative-price examples are `Adjust bad debt` accounting adjustments
(InvoiceNo A563186 and A563187), not ordinary product sales. Exclude these
from ordinary product-sales revenue calculations, while retaining them in
the raw source.
Zero-price rows are varied and may include free items, samples, damaged goods,
or non-standard records. Do not remove all zero-price rows without further
classification.

### 5. Cancellations
There are 3,836 distinct invoice numbers beginning with `C`.
The inspected sample shows negative quantities with positive unit prices.
Keep cancellation rows in the raw table and separate them from completed
sales/order calculations. Where possible, analyse cancellations and returns
as their own business measures.

### 6. Duplicate records
The exact-row grouping identified 4,702 duplicate groups, containing 9,518
rows in total. This means 4,816 additional copies exist beyond one row per
group. These are exact matches across the eight source fields.
Repeated InvoiceNo + StockCode combinations are a different check and are
not automatically exact duplicates. Investigate duplicate groups before
removing any records; no rows have been deleted at the EDA stage.

### 7. Date validity
No invalid date strings were found when parsing `InvoiceDate` with
`%d-%m-%Y %H:%i`.

### 8. Extreme quantities
The minimum and maximum quantities are -80,995 and +80,995.
The inspected records are:
- Invoice 581483: +80,995 units of product 23843 for customer 16446.
- Invoice C581484: -80,995 units of the same product for the same customer.
Both have unit price 2.08. The negative transaction reverses the full quantity
of the positive transaction. The gross line value is 168,469.60 in the
dataset's price currency, and the equal negative line reverses that value.
This pair should not be counted as a completed net sale. Do not infer that
all cancellation records have a matching original invoice without validating
the relationship.

## Data handling decisions for the next phase

1. Preserve `raw_online_retail` unchanged.
2. Create a separate cleaned/analysis table in the data-cleaning phase.
3. Parse `InvoiceDate` into a proper DATETIME column in the cleaned table.
4. Standardise blank CustomerID values to NULL in the cleaned table.
5. Exclude cancellation invoices (`InvoiceNo` beginning with `C`) from
   completed-sales and completed-order measures; retain cancellation data
   separately for return/cancellation analysis.
6. Treat negative quantities and zero/negative prices using documented,
   explicit business rules rather than deleting them blindly.
7. Investigate exact duplicates before deciding whether to deduplicate.
8. Exclude missing CustomerID records from customer-level retention, churn
   and RFM calculations, while documenting the resulting coverage limitation.

## Limitations to remember
- A row is an invoice line, not an order. Use distinct InvoiceNo for order counts.
- Missing CustomerID affects customer-level coverage.
- The dataset covers a historical period; churn should be defined relative to
  a fixed analysis date and inactivity threshold.
- First observed purchase is not necessarily the customer's true acquisition date.
- Historical revenue is not predictive customer lifetime value.

## EDA status
EDA checks completed based on the query outputs recorded during the project.
No source rows have been deleted or updated.

### Duplicate Record Investigation

- Exact duplicate groups: 4,879
- Rows belonging to duplicate groups: 10,147
- Extra repeated rows: 5,268

Investigation of invoice 555524 revealed repeated product records
with identical transaction details. However, the dataset does not
provide a unique transaction-line identifier.

Removing these records could incorrectly reduce recorded sales
quantity and revenue.

Decision: All records are retained in the cleaned table.
Repeated records are documented as potential duplicates rather
than confirmed errors.


### Product Revenue Analysis – After Invoice Cancellations

Product revenue was recalculated by including both positive sales and negative quantities from cancelled invoices. This allows recorded cancellation values to offset their original sales.

Key findings:
- Regency Cake Stand 3 Tier ranked first, generating £164,762.19 in net revenue.
- White Hanging Heart T-Light Holder ranked second, generating £99,846.98.
- Small Popcorn Holder recorded the highest net quantity among the top 10 products, with 56,450 units.
- PAPER CRAFT, LITTLE BIRDIE (StockCode 23843) was excluded from the top 10 after its original sale of £168,469.60 was offset by an exact cancellation.

**Business interpretation:** Product performance should be evaluated after accounting for recorded cancellations. Ranking products using only positive sales can overstate revenue when transactions are subsequently cancelled.

**Metric limitation:** This analysis accounts for cancellation invoices but excludes non-cancelled negative-quantity operational adjustments.