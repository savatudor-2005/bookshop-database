USE Bookshop;
GO
SET NOCOUNT ON;

DECLARE @Results TABLE (Test VARCHAR(80), Passed BIT);
DECLARE @OrderId INT, @Error INT;

INSERT INTO @Results
SELECT 'Order 1 total is 115.00',
       IIF((SELECT Total FROM dbo.vw_OrderTotals WHERE OrderId = 1) = 115.00, 1, 0);

INSERT INTO dbo.Orders (CustomerId) VALUES (4);
SET @OrderId = SCOPE_IDENTITY();
EXEC dbo.usp_AddOrderItem @OrderId, 1, 2;

INSERT INTO @Results
SELECT 'Buying a book reduces the stock',
       IIF((SELECT Stock FROM dbo.Books WHERE BookId = 1) = 10, 1, 0);
INSERT INTO @Results
SELECT 'The order total uses the current price',
       IIF((SELECT Total FROM dbo.vw_OrderTotals WHERE OrderId = @OrderId) = 90.00, 1, 0);

UPDATE dbo.Books SET Price = 60.00 WHERE BookId = 1;
INSERT INTO @Results
SELECT 'A price change does not affect old orders',
       IIF((SELECT Total FROM dbo.vw_OrderTotals WHERE OrderId = @OrderId) = 90.00, 1, 0);

SET @Error = 0;
BEGIN TRY EXEC dbo.usp_AddOrderItem @OrderId, 2, 100; END TRY
BEGIN CATCH SET @Error = ERROR_NUMBER(); IF @@TRANCOUNT > 0 ROLLBACK; END CATCH;
INSERT INTO @Results SELECT 'Cannot buy more than the stock', IIF(@Error = 50003, 1, 0);

SET @Error = 0;
BEGIN TRY EXEC dbo.usp_AddOrderItem @OrderId, 2, 0; END TRY
BEGIN CATCH SET @Error = ERROR_NUMBER(); IF @@TRANCOUNT > 0 ROLLBACK; END CATCH;
INSERT INTO @Results SELECT 'Cannot buy zero copies', IIF(@Error = 50001, 1, 0);

SET @Error = 0;
BEGIN TRY EXEC dbo.usp_AddOrderItem 1, 2, 1; END TRY
BEGIN CATCH SET @Error = ERROR_NUMBER(); IF @@TRANCOUNT > 0 ROLLBACK; END CATCH;
INSERT INTO @Results SELECT 'Cannot change a delivered order', IIF(@Error = 50002, 1, 0);

SET @Error = 0;
BEGIN TRY EXEC dbo.usp_AddOrderItem @OrderId, 1, 1; END TRY
BEGIN CATCH SET @Error = ERROR_NUMBER(); IF @@TRANCOUNT > 0 ROLLBACK; END CATCH;
INSERT INTO @Results
SELECT 'A failed purchase puts the stock back',
       IIF(@Error = 2627 AND (SELECT Stock FROM dbo.Books WHERE BookId = 1) = 10, 1, 0);

SELECT IIF(Passed = 1, 'PASS', 'FAIL') AS Result, Test FROM @Results;

IF EXISTS (SELECT 1 FROM @Results WHERE Passed = 0)
    THROW 50010, 'Some tests failed.', 1;
GO
