use customer_retention_churn_revenue_anlalysis;

/*Query 1: How many transaction records do we have?*/
SELECT COUNT(*) AS total_records
FROM raw_online_retail;

/* query 2 : how many unique customers are present ??
*/
select count(distinct(CustomerID)) total_customers from raw_online_retail;

/* query 3 : How many unique invoices are present 
*/
select count(distinct InvoiceNo) as total_invoice from  raw_online_retail;

/*query 4 : haow many unique products are present
*/
select count(distinct StockCode) products from raw_online_retail;

/*what does the dat looks like
*/
select * from raw_online_retail limit 10;