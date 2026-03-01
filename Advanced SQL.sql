/* =====================================================
   STEP 1: CREATE DATABASE
===================================================== */
CREATE DATABASE IF NOT EXISTS company_db;
USE company_db;

/* =====================================================
   STEP 2: CREATE TABLES
===================================================== */
DROP TABLE IF EXISTS Sales;
DROP TABLE IF EXISTS Products;

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    Price DECIMAL(10,2)
);

CREATE TABLE Sales (
    SaleID INT PRIMARY KEY,
    ProductID INT,
    Quantity INT,
    SaleDate DATE,
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

/* =====================================================
   STEP 3: INSERT SAMPLE DATA
===================================================== */
INSERT INTO Products VALUES
(1, 'Keyboard', 'Electronics', 1200),
(2, 'Mouse', 'Electronics', 800),
(3, 'Chair', 'Furniture', 2500),
(4, 'Desk', 'Furniture', 5500);

INSERT INTO Sales VALUES
(1, 1, 4, '2024-01-05'),
(2, 2, 10, '2024-01-06'),
(3, 3, 2, '2024-01-10'),
(4, 4, 1, '2024-01-11');

/* =====================================================
   Q6 - CTE: Revenue > 3000 (MySQL 8+)
===================================================== */
WITH ProductRevenue AS (
    SELECT 
        p.ProductID,
        p.ProductName,
        SUM(p.Price * s.Quantity) AS TotalRevenue
    FROM Products p
    JOIN Sales s ON p.ProductID = s.ProductID
    GROUP BY p.ProductID, p.ProductName
)
SELECT *
FROM ProductRevenue
WHERE TotalRevenue > 3000;

/* =====================================================
   Q7 - Create View
===================================================== */
CREATE OR REPLACE VIEW vw_CategorySummary AS
SELECT 
    Category,
    COUNT(*) AS TotalProducts,
    AVG(Price) AS AveragePrice
FROM Products
GROUP BY Category;

/* =====================================================
   Q8 - Updatable View + Update
===================================================== */
CREATE OR REPLACE VIEW vw_ProductDetails AS
SELECT ProductID, ProductName, Price
FROM Products;

UPDATE vw_ProductDetails
SET Price = 1500
WHERE ProductID = 1;

/* =====================================================
   Q9 - Stored Procedure
===================================================== */
DROP PROCEDURE IF EXISTS GetProductsByCategory;

DELIMITER $$

CREATE PROCEDURE GetProductsByCategory(IN CategoryName VARCHAR(50))
BEGIN
    SELECT *
    FROM Products
    WHERE Category = CategoryName;
END$$

DELIMITER ;

-- Execute Procedure
CALL GetProductsByCategory('Electronics');

/* =====================================================
   Q10 - Archive Table + Trigger
===================================================== */
CREATE TABLE IF NOT EXISTS ProductArchive (
    ProductID INT,
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    Price DECIMAL(10,2),
    DeletedAt DATETIME
);

DROP TRIGGER IF EXISTS trg_AfterDelete_Product;

DELIMITER $$

CREATE TRIGGER trg_AfterDelete_Product
AFTER DELETE ON Products
FOR EACH ROW
BEGIN
    INSERT INTO ProductArchive
    (ProductID, ProductName, Category, Price, DeletedAt)
    VALUES
    (OLD.ProductID, OLD.ProductName, OLD.Category, OLD.Price, NOW());
END$$

DELIMITER ;