# Bookshop Database

A SQL Server database for a small online bookshop, written in T-SQL. It stores authors, books,
customers and orders, and it refuses to sell books that are out of stock.

**What it demonstrates**

- Related tables with primary keys, foreign keys and check constraints
- A view that calculates order totals
- A stored procedure that uses a transaction, so an order and the stock never disagree
- Queries with joins, grouping, a CTE and a window function
- Automated tests that run on GitHub Actions at every push

## Database diagram

```mermaid
erDiagram
    Authors ||--o{ Books : writes
    Customers ||--o{ Orders : places
    Orders ||--o{ OrderItems : contains
    Books ||--o{ OrderItems : "appears in"

    Authors {
        int AuthorId PK
        nvarchar FullName
        nvarchar Country
    }
    Books {
        int BookId PK
        nvarchar Title
        int AuthorId FK
        nvarchar Genre
        decimal Price
        int Stock
    }
    Customers {
        int CustomerId PK
        nvarchar FullName
        varchar Email
        nvarchar City
    }
    Orders {
        int OrderId PK
        int CustomerId FK
        date OrderDate
        varchar Status
    }
    OrderItems {
        int OrderId PK, FK
        int BookId PK, FK
        int Quantity
        decimal UnitPrice
    }
```

## How to run it

You need SQL Server 2016 SP1 or newer (the free Express edition works) and SSMS.
Open the files from the `sql` folder in SSMS and press **F5** on each, in this order:

| File | What it does |
|---|---|
| `01_create_tables.sql` | Creates the database and tables. Running it again resets the data. |
| `02_insert_data.sql` | Adds the sample data |
| `03_view_and_procedure.sql` | Creates the view and the stored procedure |
| `04_queries.sql` | Seven example queries |

## Example

Customers ranked by how much they have spent:

```sql
WITH Spending AS (
    SELECT CustomerId, Customer, SUM(Total) AS TotalSpent
    FROM dbo.vw_OrderTotals
    GROUP BY CustomerId, Customer
)
SELECT RANK() OVER (ORDER BY TotalSpent DESC) AS Position, Customer, TotalSpent
FROM Spending
ORDER BY Position;
```

| Position | Customer | TotalSpent |
|---|---|---|
| 1 | Ana Popescu | 154.90 |
| 2 | Mihai Ionescu | 131.50 |
| 3 | Elena Radu | 114.00 |

## Design decisions

- **Each order item stores its own price.** Old orders stay correct when a book's price changes.
- **Stock is checked and reduced in one statement.** Two customers cannot both buy the last copy.
- **The database enforces the rules.** Constraints block negative stock, duplicate emails and
  orders for customers who do not exist, whichever program writes the data.

## Tests

The tests check the order totals, the stock changes and the purchases that must be refused.
With Docker installed, run them from Linux, macOS or WSL:

```bash
bash tests/run_tests.sh
```

The sample customers and orders are made up.
