IF DB_ID(N'Bookshop') IS NULL
    CREATE DATABASE Bookshop;
GO

USE Bookshop;
GO

DROP TABLE IF EXISTS dbo.OrderItems;
DROP TABLE IF EXISTS dbo.Orders;
DROP TABLE IF EXISTS dbo.Customers;
DROP TABLE IF EXISTS dbo.Books;
DROP TABLE IF EXISTS dbo.Authors;
GO

CREATE TABLE dbo.Authors (
    AuthorId INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Country  NVARCHAR(50)  NOT NULL
);

CREATE TABLE dbo.Books (
    BookId   INT IDENTITY(1,1) PRIMARY KEY,
    Title    NVARCHAR(150) NOT NULL,
    AuthorId INT           NOT NULL REFERENCES dbo.Authors (AuthorId),
    Genre    NVARCHAR(30)  NOT NULL,
    Price    DECIMAL(8,2)  NOT NULL CHECK (Price > 0),
    Stock    INT           NOT NULL DEFAULT 0 CHECK (Stock >= 0)
);

CREATE TABLE dbo.Customers (
    CustomerId INT IDENTITY(1,1) PRIMARY KEY,
    FullName   NVARCHAR(100) NOT NULL,
    Email      VARCHAR(100)  NOT NULL UNIQUE,
    City       NVARCHAR(50)  NOT NULL
);

CREATE TABLE dbo.Orders (
    OrderId    INT IDENTITY(1,1) PRIMARY KEY,
    CustomerId INT         NOT NULL REFERENCES dbo.Customers (CustomerId),
    OrderDate  DATE        NOT NULL DEFAULT GETDATE(),
    Status     VARCHAR(10) NOT NULL DEFAULT 'new' CHECK (Status IN ('new', 'shipped', 'delivered'))
);

CREATE TABLE dbo.OrderItems (
    OrderId   INT          NOT NULL REFERENCES dbo.Orders (OrderId),
    BookId    INT          NOT NULL REFERENCES dbo.Books (BookId),
    Quantity  INT          NOT NULL CHECK (Quantity > 0),
    UnitPrice DECIMAL(8,2) NOT NULL CHECK (UnitPrice > 0),
    PRIMARY KEY (OrderId, BookId)
);
GO
