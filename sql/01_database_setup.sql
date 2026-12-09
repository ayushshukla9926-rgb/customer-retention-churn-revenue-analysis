create database customer_retention_churn_revenue_anlalysis;
use customer_retention_churn_revenue_anlalysis;
CREATE TABLE RAW_ONLINE_RETAIL(
 InvoiceNo VARCHAR(20),
    StockCode VARCHAR(20),
    Description TEXT,
    Quantity INT,
    InvoiceDate DATETIME,
    UnitPrice DECIMAL(10,2),
    CustomerID VARCHAR(20),
    Country VARCHAR(50)
);
DESCRIBE  RAW_ONLINE_RETAIL;