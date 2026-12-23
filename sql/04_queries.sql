USE Bookshop;
GO

SELECT b.Title, a.FullName AS Author, b.Genre, b.Price, b.Stock
FROM dbo.Books AS b
JOIN dbo.Authors AS a ON a.AuthorId = b.AuthorId
ORDER BY b.Title;

SELECT Title, Stock
FROM dbo.Books
WHERE Stock < 5
ORDER BY Stock;

SELECT OrderId, Customer, OrderDate, Status, Total
FROM dbo.vw_OrderTotals
ORDER BY OrderId;

SELECT TOP (3) b.Title, SUM(oi.Quantity) AS CopiesSold
FROM dbo.OrderItems AS oi
JOIN dbo.Books AS b ON b.BookId = oi.BookId
GROUP BY b.BookId, b.Title
ORDER BY CopiesSold DESC, b.Title;

SELECT c.FullName, c.Email
FROM dbo.Customers AS c
LEFT JOIN dbo.Orders AS o ON o.CustomerId = c.CustomerId
WHERE o.OrderId IS NULL;

WITH Spending AS (
    SELECT CustomerId, Customer, SUM(Total) AS TotalSpent
    FROM dbo.vw_OrderTotals
    GROUP BY CustomerId, Customer
)
SELECT RANK() OVER (ORDER BY TotalSpent DESC) AS Position, Customer, TotalSpent
FROM Spending
ORDER BY Position;

BEGIN TRANSACTION;

INSERT INTO dbo.Orders (CustomerId) VALUES (4);
DECLARE @OrderId INT = SCOPE_IDENTITY();

EXEC dbo.usp_AddOrderItem @OrderId = @OrderId, @BookId = 1, @Quantity = 2;
EXEC dbo.usp_AddOrderItem @OrderId = @OrderId, @BookId = 6, @Quantity = 1;

SELECT * FROM dbo.vw_OrderTotals WHERE OrderId = @OrderId;

ROLLBACK TRANSACTION;
GO
