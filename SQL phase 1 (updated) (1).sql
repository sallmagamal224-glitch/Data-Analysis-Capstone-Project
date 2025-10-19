/*   Full setup script for SmartStoreDB - MODIFIED FOR REALISTIC NAMES
  - Generates realistic customer and product names.
*/

/* -------------------------
   1) Drop database if exists
   ------------------------- */
IF DB_ID('SmartStoreDB') IS NOT NULL
BEGIN
    ALTER DATABASE SmartStoreDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE SmartStoreDB;
END
GO

/* -------------------------
   2) Create and use DB
   ------------------------- */
CREATE DATABASE SmartStoreDB;
GO

USE SmartStoreDB;
GO

/* -------------------------
   3) Create tables (No change here)
   ------------------------- */
-- =======================================
-- TABLE 1: CUSTOMERS
-- =======================================
CREATE TABLE dbo.Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,  -- Unique customer id
    Name NVARCHAR(100) NULL,                   -- Full name
    Gender NVARCHAR(10) NULL,                  -- Gender
    Age INT NULL,                              -- Age
    Location NVARCHAR(100) NULL,               -- City/location
    JoinDate DATE NULL                         -- Date joined
);

-- =======================================
-- TABLE 2: PRODUCTS
-- =======================================
CREATE TABLE dbo.Products (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,   -- Unique product id
    ProductName NVARCHAR(150) NULL,            -- Product name
    Category NVARCHAR(100) NULL,               -- Category
    SubCategory NVARCHAR(100) NULL,            -- Sub-category
    UnitPrice DECIMAL(18,2) NOT NULL           -- Price per unit
);

-- =======================================
-- TABLE 3: SALES
-- =======================================

CREATE TABLE dbo.Sales (
    SaleID INT IDENTITY(1,1) PRIMARY KEY,      -- Unique sale id
    CustomerID INT NOT NULL,                   -- FK -> Customers
    ProductID INT NOT NULL,                    -- FK -> Products
    Quantity INT NOT NULL,                     -- Quantity sold
    Discount DECIMAL(5,2) DEFAULT 0.00,        -- Discount percent (0-100)
    SaleDate DATE NOT NULL,                    -- Sale date
    CONSTRAINT FK_Sales_Customers FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID),
    CONSTRAINT FK_Sales_Products FOREIGN KEY (ProductID) REFERENCES dbo.Products(ProductID)
);

-- =======================================
-- TABLE 4: PAYMENTS
-- =======================================
CREATE TABLE dbo.Payments (
    PaymentID INT IDENTITY(1,1) PRIMARY KEY,   -- Unique payment id
    SaleID INT NOT NULL,                       -- FK -> Sales
    PaymentMethod NVARCHAR(50) NULL,           -- e.g. Cash, Credit Card, Online
    Amount DECIMAL(18,2) NOT NULL,             -- Amount paid
    PaymentDate DATE NOT NULL,                 -- Date of payment
    CONSTRAINT FK_Payments_Sales FOREIGN KEY (SaleID) REFERENCES dbo.Sales(SaleID)
);
GO

/* -------------------------------------------
   4) Generate ~110 customers (MODIFIED NAMES)
   ------------------------------------------- */
DECLARE @CustomerNames TABLE (Name NVARCHAR(100));
INSERT INTO @CustomerNames (Name) VALUES
('Mohamed Ahmed'), ('Fatma Hassan'), ('Amr Ali'), ('Sara Emad'), ('Khaled Mostafa'),
('Aya Tarek'), ('Youssef Magdy'), ('Noha Adel'), ('Mina Gerges'), ('Heba Sayed'),
('Tamer Raouf'), ('Dina Salah'), ('Karim Ezz'), ('Laila Fathy'), ('Hossam Gamal'),
('Mona Refaat'), ('Adham Wael'), ('Naglaa Sobhy'), ('Shady Nabil'), ('Reem Bakr'),
('Eyad Farouk'), ('Samaa Helmy'), ('Mostafa Zaki'), ('Yara Hamdy'), ('Omar Fawzy'),
('Ghada Ashraf'), ('Malek Sameh'), ('Nourhan Samy'), ('Hatem Essam'), ('Mai Wagdy'); -- 30 names, will repeat

DECLARE @i INT = 1;
WHILE @i <= 110
BEGIN
    INSERT INTO dbo.Customers (Name, Gender, Age, Location, JoinDate)
    SELECT TOP 1 
        T.Name,                                                        -- Name from list
        CASE WHEN T.Name IN ('Mohamed Ahmed','Amr Ali','Khaled Mostafa','Youssef Magdy','Mina Gerges','Tamer Raouf','Karim Ezz','Hossam Gamal','Adham Wael','Shady Nabil','Eyad Farouk','Mostafa Zaki','Omar Fawzy','Malek Sameh','Hatem Essam') THEN 'Male' ELSE 'Female' END, -- Gender based on name
        18 + ((@i * 13) % 40),                                         -- Age
        CASE WHEN @i % 6 = 0 THEN 'Cairo'
             WHEN @i % 6 = 1 THEN 'Giza'
             WHEN @i % 6 = 2 THEN 'Alexandria'
             WHEN @i % 6 = 3 THEN 'Tanta'
             WHEN @i % 6 = 4 THEN 'Mansoura'
             ELSE 'Ismailia' END,
        DATEADD(DAY, -(@i % 365), GETDATE())
    FROM @CustomerNames T
    ORDER BY NEWID(); -- Pick a random name from the list
    SET @i += 1;
END;
GO

/* -------------------------------------------
   5) Generate 60 products (MODIFIED NAMES)
   ------------------------------------------- */
DECLARE @ProductNames TABLE (Name NVARCHAR(100), Cat NVARCHAR(100));
INSERT INTO @ProductNames (Name, Cat) VALUES
-- Electronics
('Wireless Headphones Pro', 'Electronics'), ('4K Smart TV 55"', 'Electronics'), ('Portable Bluetooth Speaker', 'Electronics'), ('Power Bank 20000mAh', 'Electronics'), ('Smart Watch Series 7', 'Electronics'), ('Gaming Mouse RGB', 'Electronics'), ('External SSD 1TB', 'Electronics'), ('Home Security Camera', 'Electronics'),
-- Home
('Luxury Cotton Towel Set', 'Home'), ('Aroma Diffuser', 'Home'), ('Espresso Machine Compact', 'Home'), ('Smart LED Lamp', 'Home'), ('Air Fryer XL', 'Home'), ('Ergonomic Office Chair', 'Home'), ('Vacuum Cleaner Robot', 'Home'), ('Bedside Table Wood', 'Home'), ('Set of Dinner Plates', 'Home'),
-- Stationery
('Premium Notebook A4', 'Stationery'), ('Gel Pen Set (12 Colors)', 'Stationery'), ('Desk Organizer Wood', 'Stationery'), ('Highlighter Pack (6)', 'Stationery'), ('Art Sketchbook', 'Stationery'), ('Geometric Ruler Set', 'Stationery'); -- 23 names, will repeat

DECLARE @p INT = 1;
WHILE @p <= 60
BEGIN
    INSERT INTO dbo.Products (ProductName, Category, SubCategory, UnitPrice)
    SELECT TOP 1
        T.Name AS ProductName,                                          -- Product name from list
        T.Cat AS Category,                                               -- Category from list
        CASE WHEN @p % 2 = 0 THEN 'Premium' ELSE 'Standard' END,          -- SubCategory
        CAST( ROUND( (50.0 + ((@p * 7.5) * 0.5) + (ABS(CHECKSUM(NEWID())) % 300) / 10.0), 2) AS DECIMAL(18,2) )
    FROM @ProductNames T
    ORDER BY NEWID();
    SET @p += 1;
END;
GO

/* ----------------------------------------------------
   6) Generate 500 sales (No change in logic)
   ---------------------------------------------------- */
-- Sales will reference random CustomerID between 1..110 and ProductID between 1..60
DECLARE @s INT = 1;
WHILE @s <= 500
BEGIN
    INSERT INTO dbo.Sales (CustomerID, ProductID, Quantity, Discount, SaleDate)
    VALUES (
        ((ABS(CHECKSUM(NEWID())) % 110) + 1),   -- random customer 1..110
        ((ABS(CHECKSUM(NEWID())) % 60) + 1),    -- random product 1..60
        ((ABS(CHECKSUM(NEWID())) % 5) + 1),     -- quantity 1..5
        (ABS(CHECKSUM(NEWID())) % 31),          -- discount 0..30 percent
        DATEADD(DAY, - (ABS(CHECKSUM(NEWID())) % 120), CAST(GETDATE() AS DATE))  -- SaleDate in last 120 days
    );
    SET @s += 1;
END;
GO

/* ----------------------------------------------------
   7) Generate 500 payments (one per sale) (No change in logic)
   ---------------------------------------------------- */
-- Use JOIN to calculate payment amount = Quantity * UnitPrice * (1 - Discount/100)
-- PaymentDate will be SaleDate + 0..7 days
INSERT INTO dbo.Payments (SaleID, PaymentMethod, Amount, PaymentDate)
SELECT
    s.SaleID,
    CASE WHEN s.SaleID % 3 = 0 THEN 'Credit Card'
         WHEN s.SaleID % 3 = 1 THEN 'Cash'
         ELSE 'Online' END AS PaymentMethod,
    CAST( (s.Quantity * p.UnitPrice) * (1.0 - (s.Discount / 100.0)) AS DECIMAL(18,2)) AS Amount,
    DATEADD(DAY, (ABS(CHECKSUM(NEWID())) % 8), s.SaleDate) AS PaymentDate
FROM dbo.Sales s
JOIN dbo.Products p ON s.ProductID = p.ProductID
ORDER BY s.SaleID;  -- ensure payments align with each sale
GO

/* -------------------------
   8) Quick verification counts
   ------------------------- */
SELECT 'Customers' AS [What], COUNT(*) AS [Rows] FROM dbo.Customers
UNION ALL
SELECT 'Products', COUNT(*) FROM dbo.Products
UNION ALL
SELECT 'Sales', COUNT(*) FROM dbo.Sales
UNION ALL
SELECT 'Payments', COUNT(*) FROM dbo.Payments;
GO

/* -------------------------
   9) Sample queries to inspect data (optional)
   ------------------------- */
-- Top 10 customers
SELECT TOP 10 * FROM dbo.Customers ORDER BY CustomerID;

-- Top 10 products
SELECT TOP 10 * FROM dbo.Products ORDER BY ProductID;

-- Recent 10 sales
SELECT TOP 10 s.SaleID, s.SaleDate, c.Name AS CustomerName, p.ProductName, s.Quantity, s.Discount
FROM dbo.Sales s
JOIN dbo.Customers c ON s.CustomerID = c.CustomerID
JOIN dbo.Products p ON s.ProductID = p.ProductID
ORDER BY s.SaleDate DESC;

-- Recent 10 payments
SELECT TOP 10 * FROM dbo.Payments ORDER BY PaymentDate DESC;
GO

EXEC sp_fkeys @fktable_name = 'Sales';
EXEC sp_fkeys @fktable_name = 'Payments';
GO

