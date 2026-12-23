USE Bookshop;
GO

CREATE OR ALTER VIEW dbo.vw_OrderTotals AS
SELECT o.OrderId, o.CustomerId, c.FullName AS Customer, o.OrderDate, o.Status,
       SUM(oi.Quantity * oi.UnitPrice) AS Total
FROM dbo.Orders AS o
JOIN dbo.Customers AS c ON c.CustomerId = o.CustomerId
JOIN dbo.OrderItems AS oi ON oi.OrderId = o.OrderId
GROUP BY o.OrderId, o.CustomerId, c.FullName, o.OrderDate, o.Status;
GO

CREATE OR ALTER PROCEDURE dbo.usp_AddOrderItem
    @OrderId  INT,
    @BookId   INT,
    @Quantity INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Quantity IS NULL OR @Quantity <= 0
        THROW 50001, 'Quantity must be greater than zero.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.Orders WHERE OrderId = @OrderId AND Status = 'new')
        THROW 50002, 'The order does not exist or has already been shipped.', 1;

    BEGIN TRANSACTION;

    UPDATE dbo.Books
    SET Stock = Stock - @Quantity
    WHERE BookId = @BookId AND Stock >= @Quantity;

    IF @@ROWCOUNT = 0
        THROW 50003, 'The book does not exist or there are not enough copies in stock.', 1;

    INSERT INTO dbo.OrderItems (OrderId, BookId, Quantity, UnitPrice)
    SELECT @OrderId, BookId, @Quantity, Price
    FROM dbo.Books
    WHERE BookId = @BookId;

    COMMIT TRANSACTION;
END;
GO
