/*
================================================================================
  ShopDB RESET SCRIPT
  Drops and recreates ShopDB with the original tables and sample data.
  Run it before the practice questions, and again any time you want a clean
  start.

  Tables
    Customer        (CustomerID, CustomerName, City, Email, IsActive)
    Product         (ProductID, ProductName, Price, StockQty)
    Orders          (OrderID, CustomerID, OrderDate, Status)
    OrderItem       (OrderItemID, OrderID, ProductID, Qty, UnitPrice)
    CustomerWallet  (CustomerID, Balance)
================================================================================
*/

USE master;
GO
IF DB_ID(N'ShopDB') IS NOT NULL
BEGIN
    ALTER DATABASE ShopDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE ShopDB;
END
GO
CREATE DATABASE ShopDB;
GO
USE ShopDB;
GO

CREATE TABLE dbo.Customer
(
    CustomerID    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Customer PRIMARY KEY,
    CustomerName  NVARCHAR(100)     NOT NULL,
    City          NVARCHAR(50)      NOT NULL,
    Email         VARCHAR(100)      NULL,
    IsActive      BIT               NOT NULL CONSTRAINT DF_Customer_IsActive DEFAULT (1)
);

CREATE TABLE dbo.Product
(
    ProductID    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Product PRIMARY KEY,
    ProductName  VARCHAR(50)       NOT NULL,
    Price        DECIMAL(10,2)     NOT NULL,
    StockQty     INT               NOT NULL CONSTRAINT CK_Product_Stock CHECK (StockQty >= 0)
);

CREATE TABLE dbo.Orders
(
    OrderID     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Orders PRIMARY KEY,
    CustomerID  INT               NOT NULL
                CONSTRAINT FK_Orders_Customer REFERENCES dbo.Customer(CustomerID),
    OrderDate   DATE              NOT NULL,
    Status      VARCHAR(20)       NOT NULL
);

CREATE TABLE dbo.OrderItem
(
    OrderItemID  INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_OrderItem PRIMARY KEY,
    OrderID      INT               NOT NULL
                 CONSTRAINT FK_OrderItem_Orders  REFERENCES dbo.Orders(OrderID),
    ProductID    INT               NOT NULL
                 CONSTRAINT FK_OrderItem_Product REFERENCES dbo.Product(ProductID),
    Qty          INT               NOT NULL,
    UnitPrice    DECIMAL(10,2)     NOT NULL
);

-- Store credit. The CHECK constraint stops a balance going below zero.
CREATE TABLE dbo.CustomerWallet
(
    CustomerID  INT           NOT NULL CONSTRAINT PK_CustomerWallet PRIMARY KEY
                CONSTRAINT FK_Wallet_Customer REFERENCES dbo.Customer(CustomerID),
    Balance     DECIMAL(12,2) NOT NULL CONSTRAINT CK_Wallet_Balance CHECK (Balance >= 0)
);
GO

INSERT dbo.Customer (CustomerName, City, Email, IsActive) VALUES
 (N'Asha',  N'Hyderabad', 'asha@mail.com',  1),
 (N'Ravi',  N'Chennai',   'ravi@mail.com',  1),
 (N'Meena', N'Pune',      NULL,             1),
 (N'Karan', N'Hyderabad', 'karan@mail.com', 1),
 (N'Neha',  N'Chennai',   'neha@mail.com',  0);

INSERT dbo.Product (ProductName, Price, StockQty) VALUES
 ('Laptop',   60000,  10),
 ('Mouse',      500, 100),
 ('Keyboard',  1500,  50),
 ('Monitor',  12000,  15);

INSERT dbo.Orders (CustomerID, OrderDate, Status) VALUES
 (1, '2026-11-01', 'Delivered'),
 (2, '2026-11-02', 'Shipped'),
 (1, '2026-11-05', 'Placed');

INSERT dbo.OrderItem (OrderID, ProductID, Qty, UnitPrice) VALUES
 (1, 1, 1, 60000),
 (1, 2, 2,   500),
 (2, 3, 1,  1500),
 (2, 4, 1, 12000),
 (3, 2, 3,   500);

INSERT dbo.CustomerWallet (CustomerID, Balance) VALUES (1, 5000), (2, 3000), (3, 1000);
GO
