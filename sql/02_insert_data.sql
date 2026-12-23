USE Bookshop;
GO

IF EXISTS (SELECT 1 FROM dbo.Authors)
    THROW 50000, 'The tables already have data. Run 01_create_tables.sql first to start over.', 1;

INSERT INTO dbo.Authors (FullName, Country) VALUES
    (N'George Orwell',   N'United Kingdom'),
    (N'Jane Austen',     N'United Kingdom'),
    (N'Mircea Eliade',   N'Romania'),
    (N'Liviu Rebreanu',  N'Romania'),
    (N'Agatha Christie', N'United Kingdom');

INSERT INTO dbo.Books (Title, AuthorId, Genre, Price, Stock) VALUES
    (N'1984',                         1, N'Fiction', 45.00, 12),
    (N'Animal Farm',                  1, N'Fiction', 32.50,  3),
    (N'Pride and Prejudice',          2, N'Romance', 39.90,  8),
    (N'Emma',                         2, N'Romance', 41.00,  0),
    (N'Maitreyi',                     3, N'Romance', 35.00, 10),
    (N'Ion',                          4, N'Fiction', 38.00,  6),
    (N'Murder on the Orient Express', 5, N'Mystery', 42.00, 15),
    (N'And Then There Were None',     5, N'Mystery', 44.50,  4);

INSERT INTO dbo.Customers (FullName, Email, City) VALUES
    (N'Ana Popescu',   'ana@example.com',    N'București'),
    (N'Mihai Ionescu', 'mihai@example.com',  N'Cluj'),
    (N'Elena Radu',    'elena@example.com',  N'Iași'),
    (N'Andrei Stan',   'andrei@example.com', N'București');

INSERT INTO dbo.Orders (CustomerId, OrderDate, Status) VALUES
    (1, '20261102', 'delivered'),
    (2, '20261115', 'delivered'),
    (1, '20261203', 'shipped'),
    (3, '20261210', 'shipped'),
    (2, '20261220', 'new');

INSERT INTO dbo.OrderItems (OrderId, BookId, Quantity, UnitPrice) VALUES
    (1, 1, 1, 45.00),
    (1, 5, 2, 35.00),
    (2, 7, 1, 42.00),
    (2, 8, 1, 44.50),
    (3, 3, 1, 39.90),
    (4, 7, 2, 42.00),
    (4, 2, 1, 30.00),
    (5, 1, 1, 45.00);
GO
