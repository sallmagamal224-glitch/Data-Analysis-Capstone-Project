USE SmartStoreDB;
GO

-- Create first view
CREATE VIEW vw_SalesSummary AS
SELECT 
    c.Name AS CustomerName,
    p.ProductName,
    p.Category,
    (s.Quantity * p.UnitPrice) * (1 - s.Discount / 100.0) AS TotalAmount,
    s.SaleDate
FROM Sales s
JOIN Customers c ON s.CustomerID = c.CustomerID
JOIN Products p ON s.ProductID = p.ProductID;
GO

-- Create second view
CREATE VIEW vw_RecentSales AS
SELECT 
    c.Name AS CustomerName,
    p.ProductName,
    s.Quantity,
    s.Discount,
    s.SaleDate
FROM Sales s
JOIN Customers c ON s.CustomerID = c.CustomerID
JOIN Products p ON s.ProductID = p.ProductID
WHERE s.SaleDate >= DATEADD(DAY, -30, GETDATE()) 
  AND s.Discount > 0;
GO
