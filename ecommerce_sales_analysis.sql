USE ecommerce_db;

SELECT COUNT(*) AS Total_Records
FROM online_retail;
USE ecommerce_db;

SHOW TABLES;
SELECT
    TABLE_NAME
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'ecommerce_db';
SELECT
    TABLE_NAME,
    TABLE_ROWS,
    ENGINE
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'ecommerce_db';
SELECT COUNT(*) AS Total_Records
FROM `online retail`;
SELECT *
FROM `online retail`
LIMIT 10;
SELECT
    COUNT(*) AS Total_Records,
    SUM(CustomerID IS NULL) AS Missing_CustomerID,
    SUM(Description IS NULL) AS Missing_Description
FROM `online retail`;
SELECT
    InvoiceNo,
    StockCode,
    COUNT(*) AS Duplicate_Count
FROM `online retail`
GROUP BY InvoiceNo, StockCode
HAVING COUNT(*) > 1
ORDER BY Duplicate_Count DESC;
SELECT
    COUNT(*) AS Total_Records,
    SUM(CustomerID IS NULL) AS Missing_CustomerID,
    SUM(Description IS NULL) AS Missing_Description,
    SUM(InvoiceNo IS NULL) AS Missing_InvoiceNo,
    SUM(Quantity IS NULL) AS Missing_Quantity,
    SUM(UnitPrice IS NULL) AS Missing_UnitPrice
FROM `online retail`;
SELECT
    SUM(Quantity * UnitPrice) AS Total_Revenue
FROM `online retail`;
SELECT
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM `online retail`;
SELECT
    StockCode,
    Description,
    SUM(Quantity) AS Total_Quantity_Sold
FROM `online retail`
GROUP BY StockCode, Description
ORDER BY Total_Quantity_Sold DESC
LIMIT 10;
SELECT
    Country,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM `online retail`
GROUP BY Country
ORDER BY Total_Revenue DESC;

SELECT
    Description,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM `online retail`
WHERE Quantity > 0
  AND UnitPrice > 0
  AND Description IS NOT NULL
GROUP BY Description
ORDER BY Total_Revenue DESC
LIMIT 10;

SELECT
    DATE_FORMAT(InvoiceDate, '%Y-%m') AS Sales_Month,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Monthly_Revenue
FROM `online retail`
WHERE Quantity > 0
  AND UnitPrice > 0
GROUP BY Sales_Month
ORDER BY Monthly_Revenue DESC;

SELECT
    CustomerID,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM `online retail`
WHERE Quantity > 0
  AND UnitPrice > 0
  AND CustomerID IS NOT NULL
GROUP BY CustomerID
ORDER BY Total_Revenue DESC
LIMIT 10;

SELECT
    DATE(InvoiceDate) AS Sales_Date,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Daily_Revenue
FROM `online retail`
WHERE Quantity > 0
  AND UnitPrice > 0
GROUP BY DATE(InvoiceDate)
ORDER BY Sales_Date;

SELECT DISTINCT DATE(InvoiceDate) AS Sales_Date
FROM `online retail`
ORDER BY Sales_Date;



SELECT
    ROUND(
        SUM(Quantity * UnitPrice) /
        COUNT(DISTINCT InvoiceNo), 2
    ) AS Average_Order_Value
FROM `online retail`
WHERE Quantity > 0
  AND UnitPrice > 0
  AND InvoiceNo NOT LIKE 'C%';

SELECT
    CustomerID,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders
FROM `online retail`
WHERE CustomerID IS NOT NULL
  AND InvoiceNo NOT LIKE 'C%'
GROUP BY CustomerID
HAVING COUNT(DISTINCT InvoiceNo) > 1
ORDER BY Total_Orders DESC;

SELECT
    COUNT(DISTINCT CASE
        WHEN InvoiceNo LIKE 'C%' THEN InvoiceNo
    END) AS Cancelled_Orders,

    COUNT(DISTINCT CASE
        WHEN Quantity < 0 THEN InvoiceNo
    END) AS Return_Orders,

    ROUND(SUM(CASE
        WHEN Quantity < 0
        THEN ABS(Quantity * UnitPrice)
        ELSE 0
    END), 2) AS Total_Return_Value

FROM `online retail`;

SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE
        WHEN Quantity < 0 THEN 1
        ELSE 0
    END) AS Negative_Quantity_Records,

    SUM(CASE
        WHEN InvoiceNo LIKE 'C%' THEN 1
        ELSE 0
    END) AS Cancelled_Records

FROM `online retail`;

SELECT
    Country,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM `online retail`
WHERE Quantity > 0
  AND UnitPrice > 0
GROUP BY Country
ORDER BY Total_Revenue DESC
LIMIT 5;

SELECT
    CustomerID,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue,
    RANK() OVER (
        ORDER BY SUM(Quantity * UnitPrice) DESC
    ) AS Customer_Rank
FROM `online retail`
WHERE CustomerID IS NOT NULL
  AND Quantity > 0
  AND UnitPrice > 0
GROUP BY CustomerID
ORDER BY Customer_Rank
LIMIT 10;


WITH Monthly_Sales AS (
    SELECT
        DATE_FORMAT(
            STR_TO_DATE(InvoiceDate, '%m/%d/%Y %H:%i'),
            '%Y-%m'
        ) AS Sales_Month,
        SUM(Quantity * UnitPrice) AS Monthly_Revenue
    FROM `online retail`
    WHERE Quantity > 0
      AND UnitPrice > 0
    GROUP BY Sales_Month
),
Sales_Growth AS (
    SELECT
        Sales_Month,
        ROUND(Monthly_Revenue, 2) AS Monthly_Revenue,
        LAG(Monthly_Revenue) OVER (
            ORDER BY Sales_Month
        ) AS Previous_Month_Revenue
    FROM Monthly_Sales
)
SELECT
    Sales_Month,
    Monthly_Revenue,
    ROUND(Previous_Month_Revenue, 2) AS Previous_Month_Revenue,
    ROUND(
        Monthly_Revenue - Previous_Month_Revenue, 2
    ) AS Revenue_Growth
FROM Sales_Growth
ORDER BY Sales_Month;

WITH Country_Sales AS (
    SELECT
        Country,
        SUM(Quantity * UnitPrice) AS Total_Revenue
    FROM `online retail`
    WHERE Quantity > 0
      AND UnitPrice > 0
    GROUP BY Country
)
SELECT
    Country,
    ROUND(Total_Revenue, 2) AS Total_Revenue,
    ROUND(
        (Total_Revenue / SUM(Total_Revenue) OVER ()) * 100,
        2
    ) AS Revenue_Percentage
FROM Country_Sales
ORDER BY Total_Revenue DESC;


WITH Customer_Sales AS (
    SELECT
        CustomerID,
        SUM(Quantity * UnitPrice) AS Total_Revenue
    FROM `online retail`
    WHERE CustomerID IS NOT NULL
      AND Quantity > 0
      AND UnitPrice > 0
    GROUP BY CustomerID
),
Customer_Ranking AS (
    SELECT
        CustomerID,
        Total_Revenue,
        NTILE(3) OVER (
            ORDER BY Total_Revenue DESC
        ) AS Customer_Group
    FROM Customer_Sales
)
SELECT
    CustomerID,
    ROUND(Total_Revenue, 2) AS Total_Revenue,
    CASE
        WHEN Customer_Group = 1 THEN 'High Value'
        WHEN Customer_Group = 2 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS Customer_Segment
FROM Customer_Ranking
ORDER BY Total_Revenue DESC;


WITH Customer_Sales AS (
    SELECT
        CustomerID,
        SUM(Quantity * UnitPrice) AS Total_Revenue
    FROM `online retail`
    WHERE CustomerID IS NOT NULL
      AND Quantity > 0
      AND UnitPrice > 0
    GROUP BY CustomerID
),
Customer_Segments AS (
    SELECT
        CustomerID,
        Total_Revenue,
        NTILE(3) OVER (
            ORDER BY Total_Revenue DESC
        ) AS Customer_Group
    FROM Customer_Sales
)
SELECT
    CASE
        WHEN Customer_Group = 1 THEN 'High Value'
        WHEN Customer_Group = 2 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS Customer_Segment,
    COUNT(CustomerID) AS Total_Customers,
    ROUND(SUM(Total_Revenue), 2) AS Segment_Revenue
FROM Customer_Segments
GROUP BY Customer_Group
ORDER BY Customer_Group;


SELECT
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    COUNT(DISTINCT CustomerID) AS Total_Customers,
    COUNT(DISTINCT StockCode) AS Total_Products,
    SUM(Quantity) AS Total_Quantity_Sold,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue,
    ROUND(AVG(UnitPrice), 2) AS Average_Product_Price
FROM `online retail`
WHERE Quantity > 0
  AND UnitPrice > 0
  AND InvoiceNo NOT LIKE 'C%';
