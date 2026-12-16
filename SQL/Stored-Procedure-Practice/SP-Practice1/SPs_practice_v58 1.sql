/*
================================================================================
  STORED PROCEDURE PRACTICE: 15 SCENARIOS ON ShopDB

  Before you start
  1. Run ShopDB_Reset.sql to get a clean ShopDB, then run:  USE ShopDB;
  2. Each scenario is in a comment block with the business rules, the procedure
     name and parameters to use, test calls, and the expected output.
  3. Write your procedure in the space below the comment, run it, then run the
     test calls and compare the output.
  4. Error numbers and messages are given in the rules. Use them exactly, so
     your output matches.
  5. For scenarios that change data, run the tests inside BEGIN TRAN ... ROLLBACK
     as shown, so the data stays the same for the next scenario.
  6. A THROW stops the rest of the batch. Run the calls marked "-- error" one
     at a time (select the line and press F5).
  7. The scenarios start simple and finish with full end-to-end procedures.

  Tables (all in the dbo schema)
    Customer        (CustomerID, CustomerName, City, Email, IsActive)
    Product         (ProductID, ProductName, Price, StockQty)
    Orders          (OrderID, CustomerID, OrderDate, Status)
    OrderItem       (OrderItemID, OrderID, ProductID, Qty, UnitPrice)
    CustomerWallet  (CustomerID, Balance)

  Order status values: Placed, Shipped, Delivered, Cancelled
================================================================================
*/
USE ShopDB;
GO


/* ********************************************************************************
   SIMPLE
   ******************************************************************************** */

/*
 Stored procedure Scenario:
 Q.1 The Scenario: Customers can be filtered by city. Create a procedure that lists the ACTIVE customers of a given city.

   -> Show CustomerID, CustomerName, City and Email.
   -> Inactive customers must not appear.
   -> Sort by CustomerID.
   -> A city with no customers simply returns no rows (no error).

 Procedure : dbo.usp_GetCustomersByCity
 Parameters: @City NVARCHAR(50)

 Test it with:

   EXEC dbo.usp_GetCustomersByCity @City = N'Hyderabad';
   EXEC dbo.usp_GetCustomersByCity @City = N'Chennai';
   EXEC dbo.usp_GetCustomersByCity @City = N'Delhi';

 Expected output:

   'Hyderabad':
   CustomerID  CustomerName  City       Email
   ----------  ------------  ---------  --------------
   1           Asha          Hyderabad  asha@mail.com
   4           Karan         Hyderabad  karan@mail.com

   'Chennai' (Neha is inactive, so only Ravi):
   CustomerID  CustomerName  City     Email
   ----------  ------------  -------  --------------
   2           Ravi          Chennai  ravi@mail.com

   'Delhi':
   0 rows
*/

-- Write your answer below

Create or ALTER Procedure dbo.usp_GetCustomersByCity 
	@City NVARCHAR(50)
AS 
Begin
	Set Nocount on; 
	Select CustomerID,CustomerName,City,Email
	From Customer
	Where IsActive=1 and City=@City
	Order by CustomerID
End
GO 

EXEC dbo.usp_GetCustomersByCity @City = N'Hyderabad';
EXEC dbo.usp_GetCustomersByCity @City = N'Chennai';
EXEC dbo.usp_GetCustomersByCity @City = N'Delhi';


/*
 Stored procedure Scenario:
 Q.2 The Scenario: The stock team wants a low-stock alert. Create a procedure that lists the products running low, using a limit that the caller can change.

   -> The limit is a parameter with a default of 20.
   -> A product is low when StockQty is less than or equal to the limit.
   -> Show ProductName and StockQty, lowest stock first (ties by ProductName).

 Procedure : dbo.usp_GetLowStockProducts
 Parameters: @Threshold INT = 20

 Test it with:

   EXEC dbo.usp_GetLowStockProducts;
   EXEC dbo.usp_GetLowStockProducts @Threshold = 60;
   EXEC dbo.usp_GetLowStockProducts @Threshold = 5;

 Expected output:

   Default (20):
   ProductName  StockQty
   -----------  --------
   Laptop       10
   Monitor      15

   @Threshold = 60:
   ProductName  StockQty
   -----------  --------
   Laptop       10
   Monitor      15
   Keyboard     50

   @Threshold = 5:
   0 rows
*/

-- Write your answer below

CREATE OR ALTER PROCEDURE dbo.usp_GetLowStockProducts
    @Threshold INT = 20
AS
BEGIN
    SET NOCOUNT ON;

    SELECT ProductName, StockQty
    FROM dbo.Product
    WHERE StockQty <= @Threshold
    ORDER BY StockQty ASC, ProductName ASC;
END
GO
   EXEC dbo.usp_GetLowStockProducts;
   EXEC dbo.usp_GetLowStockProducts @Threshold = 60;
   EXEC dbo.usp_GetLowStockProducts @Threshold = 5;

/*
 Stored procedure Scenario:
 Q.3 The Scenario: Billing needs the total amount a customer has spent so far, handed back through an OUTPUT parameter.

   -> Total = the sum of Qty * UnitPrice over every order of the customer.
   -> A customer with no orders (or an unknown CustomerID) gets 0.00, not NULL, and no error.

 Procedure : dbo.usp_GetCustomerSpend
 Parameters: @CustomerID INT, @TotalSpent DECIMAL(12,2) OUTPUT

 Test it with:

   DECLARE @T DECIMAL(12,2);
   EXEC dbo.usp_GetCustomerSpend @CustomerID = 1, @TotalSpent = @T OUTPUT;  SELECT @T AS TotalSpent;
   EXEC dbo.usp_GetCustomerSpend @CustomerID = 2, @TotalSpent = @T OUTPUT;  SELECT @T AS TotalSpent;
   EXEC dbo.usp_GetCustomerSpend @CustomerID = 3, @TotalSpent = @T OUTPUT;  SELECT @T AS TotalSpent;
   EXEC dbo.usp_GetCustomerSpend @CustomerID = 99, @TotalSpent = @T OUTPUT; SELECT @T AS TotalSpent;

 Expected output:

   Customer 1:   62500.00
   Customer 2:   13500.00
   Customer 3:   0.00
   Customer 99:  0.00
*/

-- Write your answer below

CREATE OR ALTER PROCEDURE dbo.usp_GetCustomerSpend
    @CustomerID INT,
    @TotalSpent DECIMAL(12,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT @TotalSpent = COALESCE(SUM(oi.Qty * oi.UnitPrice), 0)
    FROM dbo.OrderItem oi
    JOIN dbo.Orders o
        ON oi.OrderID = o.OrderID
    WHERE o.CustomerID = @CustomerID;
END
GO

   DECLARE @T DECIMAL(12,2);
   EXEC dbo.usp_GetCustomerSpend @CustomerID = 1, @TotalSpent = @T OUTPUT;  SELECT @T AS TotalSpent;
   EXEC dbo.usp_GetCustomerSpend @CustomerID = 2, @TotalSpent = @T OUTPUT;  SELECT @T AS TotalSpent;
   EXEC dbo.usp_GetCustomerSpend @CustomerID = 3, @TotalSpent = @T OUTPUT;  SELECT @T AS TotalSpent;
   EXEC dbo.usp_GetCustomerSpend @CustomerID = 99, @TotalSpent = @T OUTPUT; SELECT @T AS TotalSpent;


/*
 Stored procedure Scenario:
 Q.4 The Scenario: Before a payment, the application asks whether a customer's wallet can cover an amount. The answer must come back as a RETURN code, not as a result set.

   -> RETURN 0 when the wallet balance is greater than or equal to the amount.
   -> RETURN 1 when the balance is lower than the amount.
   -> RETURN 2 when the customer has no wallet row at all.

 Procedure : dbo.usp_CheckWallet
 Parameters: @CustomerID INT, @Amount DECIMAL(12,2)

 Test it with:

   DECLARE @rc INT;
   EXEC @rc = dbo.usp_CheckWallet @CustomerID = 1, @Amount = 4000;  SELECT @rc AS ReturnCode;
   EXEC @rc = dbo.usp_CheckWallet @CustomerID = 1, @Amount = 5000;  SELECT @rc AS ReturnCode;
   EXEC @rc = dbo.usp_CheckWallet @CustomerID = 3, @Amount = 2000;  SELECT @rc AS ReturnCode;
   EXEC @rc = dbo.usp_CheckWallet @CustomerID = 4, @Amount = 100;   SELECT @rc AS ReturnCode;

 Expected output:

   Customer 1, 4000:  0   (balance 5000)
   Customer 1, 5000:  0   (exactly enough)
   Customer 3, 2000:  1   (balance 1000)
   Customer 4, 100:   2   (no wallet)
*/

-- Write your answer below
CREATE OR ALTER PROCEDURE dbo.usp_CheckWallet
    @CustomerID INT,
    @Amount DECIMAL(12,2)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @rc INT = 2;

    SELECT @rc =
        CASE
            WHEN Balance < @Amount THEN 1
            WHEN Balance >= @Amount THEN 0
            ELSE 2
        END
    FROM dbo.CustomerWallet
    WHERE CustomerID = @CustomerID;

    RETURN @rc;
END
GO

   DECLARE @rc INT;
   EXEC @rc = dbo.usp_CheckWallet @CustomerID = 1, @Amount = 4000;  SELECT @rc AS ReturnCode;
   EXEC @rc = dbo.usp_CheckWallet @CustomerID = 1, @Amount = 5000;  SELECT @rc AS ReturnCode;
   EXEC @rc = dbo.usp_CheckWallet @CustomerID = 3, @Amount = 2000;  SELECT @rc AS ReturnCode;
   EXEC @rc = dbo.usp_CheckWallet @CustomerID = 4, @Amount = 100;   SELECT @rc AS ReturnCode;

/*
 Stored procedure Scenario:
 Q.5 The Scenario: Reception adds new customers through a procedure. It must refuse bad input instead of saving it.

   -> The name is trimmed. If it is blank after trimming:  THROW 51001, 'Customer name is required.'
   -> If the city is blank:  THROW 51002, 'City is required.'
   -> If an email is given and has no '@' in it:  THROW 51003, 'Email is not valid.'
   -> If an email is given and another customer already uses it:  THROW 51004, 'Email already exists.'
   -> Check the rules in the order above. Email is optional (default NULL).
   -> On success insert the customer and hand back the new CustomerID in an OUTPUT parameter.

 Procedure : dbo.usp_AddCustomerSafe
 Parameters: @CustomerName NVARCHAR(100), @City NVARCHAR(50), @Email VARCHAR(100) = NULL, @CustomerID INT OUTPUT

 Test it with:

   -- Run every test inside a transaction and roll it back, so the data stays clean.
   BEGIN TRAN;
       DECLARE @Id INT;
       EXEC dbo.usp_AddCustomerSafe N'  Divya ', N'Pune', 'divya@mail.com', @Id OUTPUT;
       SELECT @Id AS NewCustomerID;
       SELECT CustomerID, CustomerName FROM dbo.Customer WHERE CustomerID = @Id;
   ROLLBACK;

   EXEC dbo.usp_AddCustomerSafe N'',    N'Pune', NULL,             @Id OUTPUT;   -- error
   EXEC dbo.usp_AddCustomerSafe N'Zed', N'',     NULL,             @Id OUTPUT;   -- error
   EXEC dbo.usp_AddCustomerSafe N'Zed', N'Pune', 'zed.mail.com',   @Id OUTPUT;   -- error
   EXEC dbo.usp_AddCustomerSafe N'Zed', N'Pune', 'asha@mail.com',  @Id OUTPUT;   -- error

 Expected output:

   Success:
   NewCustomerID
   -------------
   6

   CustomerID  CustomerName
   ----------  ------------
   6           Divya            (the spaces were trimmed)

   Errors, in the order of the calls:
   Msg 51001, Customer name is required.
   Msg 51002, City is required.
   Msg 51003, Email is not valid.
   Msg 51004, Email already exists.

   Note: identity values are not rolled back. Run the success test twice and the
   second id is 7. Re-run ShopDB_Reset.sql to start from 6 again.
*/

-- Write your answer below
CREATE OR ALTER PROCEDURE dbo.usp_AddCustomerSafe
    @CustomerName NVARCHAR(100),
    @City NVARCHAR(50),
    @Email VARCHAR(100) = NULL,
    @CustomerID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    SET @CustomerName = TRIM(@CustomerName);

    -- Validate customer name
    IF @CustomerName IS NULL OR @CustomerName = ''
        THROW 51001, 'Customer name is required.', 1;

    -- Validate city
    IF @City IS NULL OR TRIM(@City) = ''
        THROW 51002, 'City is required.', 1;

    -- Validate email format
    IF @Email IS NOT NULL AND @Email NOT LIKE '%@%'
        THROW 51003, 'Email is not valid.', 1;

    -- Check duplicate email
    IF @Email IS NOT NULL AND EXISTS (
        SELECT 1
        FROM dbo.Customer
        WHERE Email = @Email
    )
        THROW 51004, 'Email already exists.', 1;

    -- Insert new customer
    INSERT INTO dbo.Customer (CustomerName, City, Email)
    VALUES (@CustomerName, @City, @Email);

    -- Return the new CustomerID
    SET @CustomerID = SCOPE_IDENTITY();
END
GO

DECLARE @Id INT;
EXEC dbo.usp_AddCustomerSafe
    N'', N'Pune', NULL, @Id OUTPUT;
GO
DECLARE @Id INT;
EXEC dbo.usp_AddCustomerSafe
    N'Zed', N'', NULL, @Id OUTPUT;
GO
DECLARE @Id INT;
EXEC dbo.usp_AddCustomerSafe
    N'Zed', N'Pune', 'zed.mail.com', @Id OUTPUT;
GO
DECLARE @Id INT;
EXEC dbo.usp_AddCustomerSafe
    N'Zed', N'Pune', 'asha@mail.com', @Id OUTPUT;
GO
/* ********************************************************************************
   INTERMEDIATE
   ******************************************************************************** */

/*
 Stored procedure Scenario:
 Q.6 The Scenario: Pricing wants to change a product's price through a procedure. The system must block the update and throw an error if:

   -> The product does not exist:  THROW 51010, 'Product not found.'
   -> The new price is zero or negative:  THROW 51011, 'Price must be positive.'
   -> The new price is more than DOUBLE the current price:  THROW 51012, 'Price increase above 100 percent is not allowed.'
   -> Check in that order. Exactly double is allowed. A price decrease is always allowed.
   -> When the update goes through, return one row: ProductName, OldPrice, NewPrice.

 Procedure : dbo.usp_ChangeProductPrice
 Parameters: @ProductID INT, @NewPrice DECIMAL(10,2)

 Test it with:

   -- Wrap each test in BEGIN TRAN ... ROLLBACK so Mouse stays at 500.
   BEGIN TRAN; EXEC dbo.usp_ChangeProductPrice @ProductID = 2, @NewPrice = 600;    ROLLBACK;
   BEGIN TRAN; EXEC dbo.usp_ChangeProductPrice @ProductID = 2, @NewPrice = 1000;   ROLLBACK;
   BEGIN TRAN; EXEC dbo.usp_ChangeProductPrice @ProductID = 1, @NewPrice = 55000;  ROLLBACK;
   EXEC dbo.usp_ChangeProductPrice @ProductID = 2,  @NewPrice = 1001;   -- error
   EXEC dbo.usp_ChangeProductPrice @ProductID = 2,  @NewPrice = 0;      -- error
   EXEC dbo.usp_ChangeProductPrice @ProductID = 99, @NewPrice = 100;    -- error

 Expected output:

   (2, 600):
   ProductName  OldPrice  NewPrice
   -----------  --------  --------
   Mouse        500.00    600.00

   (2, 1000):
   ProductName  OldPrice  NewPrice
   -----------  --------  --------
   Mouse        500.00    1000.00

   (1, 55000):
   ProductName  OldPrice   NewPrice
   -----------  ---------  --------
   Laptop       60000.00   55000.00

   (2, 1001):  Msg 51012, Price increase above 100 percent is not allowed.
   (2, 0):     Msg 51011, Price must be positive.
   (99, 100):  Msg 51010, Product not found.
*/

-- Write your answer below
CREATE OR ALTER PROCEDURE dbo.usp_ChangeProductPrice
    @ProductID INT,
    @NewPrice DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @OldPrice DECIMAL(10,2);

    -- Check if the product exists
    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Product
        WHERE ProductID = @ProductID
    )
        THROW 51010, 'Product not found.', 1;

    -- Validate the new price
    IF @NewPrice IS NULL OR @NewPrice <= 0
        THROW 51011, 'Price must be positive.', 1;

    -- Get the old price
    SELECT @OldPrice = Price
    FROM dbo.Product
    WHERE ProductID = @ProductID;

    -- Check the price increase
    IF @NewPrice > @OldPrice * 2
        THROW 51012, 'Price increase above 100 percent is not allowed.', 1;

    -- Update the price
    UPDATE dbo.Product
    SET Price = @NewPrice
    WHERE ProductID = @ProductID;

    -- Return the result
    SELECT ProductName, @OldPrice AS OldPrice, Price AS NewPrice
    FROM dbo.Product
    WHERE ProductID = @ProductID;
END
GO

-- Test 1: Normal price increase
BEGIN TRAN;
EXEC dbo.usp_ChangeProductPrice 
    @ProductID = 2, @NewPrice = 600;
ROLLBACK;
GO
-- Test 2: Exactly 100% increase
BEGIN TRAN;
EXEC dbo.usp_ChangeProductPrice 
    @ProductID = 2, @NewPrice = 1000;
ROLLBACK;
GO
-- Test 3: Valid price change
BEGIN TRAN;
EXEC dbo.usp_ChangeProductPrice 
    @ProductID = 1, @NewPrice = 55000;
ROLLBACK;
GO
-- Test 4: Increase above 100%
EXEC dbo.usp_ChangeProductPrice 
    @ProductID = 2, @NewPrice = 1001;
GO
-- Test 5: Invalid price
EXEC dbo.usp_ChangeProductPrice 
    @ProductID = 2, @NewPrice = 0;
GO
-- Test 6: Product does not exist
EXEC dbo.usp_ChangeProductPrice 
    @ProductID = 99, @NewPrice = 100;
GO

/*
 Stored procedure Scenario:
 Q.7 The Scenario: Management wants to run a "what-if" discount simulation. Create a procedure that outputs a PREVIEW of every product's price after a price-based discount. Nothing is updated.

   -> Price of 10000 or more gets a 10 percent discount.
   -> Price of 1000 or more (and below 10000) gets 5 percent.
   -> Anything cheaper gets 2 percent.
   -> The discount AMOUNT is capped at 5000. If the calculated discount is more, use exactly 5000.
   -> Columns: ProductName, Price, DiscountPercent, DiscountAmount, NewPrice. Sort by ProductID.
   -> Example: Laptop 60000 : 10 percent is 6000 : capped at 5000 : new price 55000.

 Procedure : dbo.usp_PriceDiscountPreview
 Parameters: (none)

 Test it with:

   EXEC dbo.usp_PriceDiscountPreview;

 Expected output:

   ProductName  Price     DiscountPercent  DiscountAmount  NewPrice
   -----------  --------  ---------------  --------------  --------
   Laptop       60000.00  10               5000.00         55000.00
   Mouse        500.00    2                10.00           490.00
   Keyboard     1500.00   5                75.00           1425.00
   Monitor      12000.00  10               1200.00         10800.00

   SELECT * FROM dbo.Product afterwards must show the original prices.
*/

-- Write your answer below
CREATE OR ALTER PROCEDURE dbo.usp_PriceDiscountPreview
AS
BEGIN
    SET NOCOUNT ON;

    WITH DiscountRate AS (
        SELECT ProductID, ProductName, Price,
            CASE
                WHEN Price >= 10000 THEN 10
                WHEN Price >= 1000 THEN 5
                ELSE 2
            END AS DiscountPercent
        FROM dbo.Product
    ),
    DiscountCalculation AS (
        SELECT *,
            CAST(
                CASE
                    WHEN Price * DiscountPercent / 100.0 > 5000
                        THEN 5000
                    ELSE Price * DiscountPercent / 100.0
                END AS DECIMAL(10,2)
            ) AS DiscountAmount
        FROM DiscountRate
    )
    SELECT ProductName, Price, DiscountPercent, DiscountAmount,
        Price - DiscountAmount AS NewPrice
    FROM DiscountCalculation
    ORDER BY ProductID;
END
GO
EXEC dbo.usp_PriceDiscountPreview;


/*
 Stored procedure Scenario:
 Q.8 The Scenario: A customer tops up their store-credit wallet. Create a procedure that validates the request, adds a bonus for big top-ups and returns the new balance.

   -> The customer must exist and be active:  THROW 51020, 'Customer not found or not active.'
   -> The amount must be between 100 and 10000 (both included):  THROW 51021, 'Amount must be between 100 and 10000.'
   -> Check in that order.
   -> An amount of 2000 or more earns a 5 percent bonus. Credited amount = amount + bonus.
   -> If the customer already has a wallet row, add the credited amount. If not, create the row with the credited amount.
   -> Hand back the new balance in an OUTPUT parameter.

 Procedure : dbo.usp_TopUpWallet
 Parameters: @CustomerID INT, @Amount DECIMAL(12,2), @NewBalance DECIMAL(12,2) OUTPUT

 Test it with:

   -- Wrap each success test in BEGIN TRAN ... ROLLBACK.
   DECLARE @B DECIMAL(12,2);
   BEGIN TRAN; EXEC dbo.usp_TopUpWallet 1, 2000,  @B OUTPUT; SELECT @B AS NewBalance; ROLLBACK;
   BEGIN TRAN; EXEC dbo.usp_TopUpWallet 1, 500,   @B OUTPUT; SELECT @B AS NewBalance; ROLLBACK;
   BEGIN TRAN; EXEC dbo.usp_TopUpWallet 1, 10000, @B OUTPUT; SELECT @B AS NewBalance; ROLLBACK;
   BEGIN TRAN; EXEC dbo.usp_TopUpWallet 4, 500,   @B OUTPUT; SELECT @B AS NewBalance; ROLLBACK;
   EXEC dbo.usp_TopUpWallet 5,  500, @B OUTPUT;     -- error
   EXEC dbo.usp_TopUpWallet 99, 500, @B OUTPUT;     -- error
   EXEC dbo.usp_TopUpWallet 1,  50,  @B OUTPUT;     -- error

 Expected output:

   (1, 2000):   7100.00    (5000 + 2000 + 100 bonus)
   (1, 500):    5500.00    (no bonus)
   (1, 10000):  15500.00   (5000 + 10000 + 500 bonus)
   (4, 500):    500.00     (customer 4 had no wallet, so the row is created)

   (5, 500):    Msg 51020, Customer not found or not active.
   (99, 500):   Msg 51020, Customer not found or not active.
   (1, 50):     Msg 51021, Amount must be between 100 and 10000.
*/

-- Write your answer below

CREATE OR ALTER PROCEDURE dbo.usp_TopUpWallet
    @CustomerID INT,
    @Amount DECIMAL(12,2),
    @NewBalance DECIMAL(12,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    -- Validate customer
    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Customer
        WHERE CustomerID = @CustomerID AND IsActive = 1
    )
        THROW 51020, 'Customer not found or not active.', 1;

    -- Validate amount
    IF @Amount IS NULL OR @Amount NOT BETWEEN 100 AND 10000
        THROW 51021, 'Amount must be between 100 and 10000.', 1;

    -- Calculate credited amount
    DECLARE @CreditedAmount DECIMAL(12,2);

    SET @CreditedAmount =
        CASE
            WHEN @Amount >= 2000 THEN @Amount * 1.05
            ELSE @Amount
        END;

    -- Update existing wallet or create a new wallet
    IF EXISTS (
        SELECT 1
        FROM dbo.CustomerWallet
        WHERE CustomerID = @CustomerID
    )
    BEGIN
        UPDATE dbo.CustomerWallet
        SET Balance = Balance + @CreditedAmount
        WHERE CustomerID = @CustomerID;
    END
    ELSE
    BEGIN
        INSERT INTO dbo.CustomerWallet (CustomerID, Balance)
        VALUES (@CustomerID, @CreditedAmount);
    END

    -- Return the new balance
    SELECT @NewBalance = Balance
    FROM dbo.CustomerWallet
    WHERE CustomerID = @CustomerID;
END
GO

-- Test 1: Top up with 5% bonus
DECLARE @B DECIMAL(12,2);
BEGIN TRAN;
EXEC dbo.usp_TopUpWallet 1, 2000, @B OUTPUT;
SELECT @B AS NewBalance;
ROLLBACK;
GO
-- Test 2: Top up without bonus
DECLARE @B DECIMAL(12,2);
BEGIN TRAN;
EXEC dbo.usp_TopUpWallet 1, 500, @B OUTPUT;
SELECT @B AS NewBalance;
ROLLBACK;
GO
-- Test 3: Maximum amount
DECLARE @B DECIMAL(12,2);
BEGIN TRAN;
EXEC dbo.usp_TopUpWallet 1, 10000, @B OUTPUT;
SELECT @B AS NewBalance;
ROLLBACK;
GO
-- Test 4: Create a new wallet
DECLARE @B DECIMAL(12,2);
BEGIN TRAN;
EXEC dbo.usp_TopUpWallet 4, 500, @B OUTPUT;
SELECT @B AS NewBalance;
ROLLBACK;
GO
-- Test 5: Inactive customer
DECLARE @B DECIMAL(12,2);
EXEC dbo.usp_TopUpWallet 5, 500, @B OUTPUT;
GO
-- Test 6: Customer does not exist
DECLARE @B DECIMAL(12,2);
EXEC dbo.usp_TopUpWallet 99, 500, @B OUTPUT;
GO
-- Test 7: Invalid amount
DECLARE @B DECIMAL(12,2);
EXEC dbo.usp_TopUpWallet 1, 50, @B OUTPUT;
GO

/*
 Stored procedure Scenario:
 Q.9 The Scenario: Customer service cancels orders. Create a procedure that cancels an order and puts the stock back, as ONE all-or-nothing operation.

   -> The order does not exist:  THROW 51030, 'Order not found.'
   -> The order is already 'Delivered':  THROW 51031, 'Delivered orders cannot be cancelled.'
   -> The order is already 'Cancelled':  THROW 51032, 'Order is already cancelled.'
   -> Check in that order. Any other status ('Placed', 'Shipped') can be cancelled.
   -> When cancelling: add every item's Qty back to the product's StockQty and set the order Status to 'Cancelled'. Use a transaction with TRY...CATCH and XACT_ABORT.

 Procedure : dbo.usp_CancelOrder
 Parameters: @OrderID INT

 Test it with:

   BEGIN TRAN;
       EXEC dbo.usp_CancelOrder @OrderID = 3;
       SELECT OrderID, Status FROM dbo.Orders WHERE OrderID = 3;
       SELECT ProductName, StockQty FROM dbo.Product WHERE ProductID = 2;
       EXEC dbo.usp_CancelOrder @OrderID = 3;      -- second time: error
   ROLLBACK;

   BEGIN TRAN;
       EXEC dbo.usp_CancelOrder @OrderID = 2;
       SELECT ProductName, StockQty FROM dbo.Product WHERE ProductID IN (3, 4) ORDER BY ProductID;
   ROLLBACK;

   EXEC dbo.usp_CancelOrder @OrderID = 1;         -- error
   EXEC dbo.usp_CancelOrder @OrderID = 99;        -- error

 Expected output:

   Cancel order 3:
   OrderID  Status
   -------  ---------
   3        Cancelled

   ProductName  StockQty
   -----------  --------
   Mouse        103          (100 + 3 returned)

   Second cancel of order 3:  Msg 51032, Order is already cancelled.

   Cancel order 2:
   ProductName  StockQty
   -----------  --------
   Keyboard     51
   Monitor      16

   Order 1:   Msg 51031, Delivered orders cannot be cancelled.
   Order 99:  Msg 51030, Order not found.
*/

-- Write your answer below

CREATE OR ALTER PROCEDURE dbo.usp_CancelOrder
    @OrderID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Check whether the order exists
        IF NOT EXISTS (
            SELECT 1
            FROM dbo.Orders WITH (UPDLOCK, HOLDLOCK)
            WHERE OrderID = @OrderID
        )
            THROW 51030, 'Order not found.', 1;

        -- Check whether the order is delivered
        IF EXISTS (
            SELECT 1
            FROM dbo.Orders
            WHERE OrderID = @OrderID AND Status = 'Delivered'
        )
            THROW 51031, 'Delivered orders cannot be cancelled.', 1;

        -- Check whether the order is already cancelled
        IF EXISTS (
            SELECT 1
            FROM dbo.Orders
            WHERE OrderID = @OrderID AND Status = 'Cancelled'
        )
            THROW 51032, 'Order is already cancelled.', 1;

        -- Restore product stock
        WITH OrderQty AS (
            SELECT ProductID, SUM(Qty) AS TotalQty
            FROM dbo.OrderItem
            WHERE OrderID = @OrderID
            GROUP BY ProductID
        )
        UPDATE p
        SET p.StockQty = p.StockQty + o.TotalQty
        FROM dbo.Product AS p
        JOIN OrderQty AS o
            ON p.ProductID = o.ProductID;

        -- Update order status
        UPDATE dbo.Orders
        SET Status = 'Cancelled'
        WHERE OrderID = @OrderID;

        COMMIT TRANSACTION;
    END TRY

    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END
GO

BEGIN TRAN;
       EXEC dbo.usp_CancelOrder @OrderID = 3;
       SELECT OrderID, Status FROM dbo.Orders WHERE OrderID = 3;
       SELECT ProductName, StockQty FROM dbo.Product WHERE ProductID = 2;
       EXEC dbo.usp_CancelOrder @OrderID = 3;      -- second time: error
   ROLLBACK;

   BEGIN TRAN;
       EXEC dbo.usp_CancelOrder @OrderID = 2;
       SELECT ProductName, StockQty FROM dbo.Product WHERE ProductID IN (3, 4) ORDER BY ProductID;
   ROLLBACK;

   EXEC dbo.usp_CancelOrder @OrderID = 1;         -- error
   EXEC dbo.usp_CancelOrder @OrderID = 99;        -- error

/*
 Stored procedure Scenario:

 Q.10 The Scenario: The account page shows a customer statement. Create a procedure that returns TWO result sets: a summary line and the order lines.

   -> The customer does not exist:  THROW 51040, 'Customer not found.'
   -> Result set 1 (exactly one row): CustomerName, City, TotalOrders, TotalSpent, LastOrderDate.
   -> A customer with no orders still gets the row: TotalOrders 0, TotalSpent 0.00, LastOrderDate NULL.
   -> Result set 2: OrderID, OrderDate, ProductName, Qty, UnitPrice, LineTotal (Qty * UnitPrice). Sort by OrderID, then ProductName. No orders means no rows.

 Procedure : dbo.usp_CustomerStatement
 Parameters: @CustomerID INT

 Test it with:

   EXEC dbo.usp_CustomerStatement @CustomerID = 1;
   EXEC dbo.usp_CustomerStatement @CustomerID = 4;
   EXEC dbo.usp_CustomerStatement @CustomerID = 99;

 Expected output:

   Customer 1, result set 1:
   CustomerName  City       TotalOrders  TotalSpent  LastOrderDate
   ------------  ---------  -----------  ----------  -------------
   Asha          Hyderabad  2            62500.00    2026-11-05

   Customer 1, result set 2:
   OrderID  OrderDate   ProductName  Qty  UnitPrice  LineTotal
   -------  ----------  -----------  ---  ---------  ---------
   1        2026-11-01  Laptop       1    60000.00   60000.00
   1        2026-11-01  Mouse        2    500.00     1000.00
   3        2026-11-05  Mouse        3    500.00     1500.00

   Customer 4, result set 1:
   CustomerName  City       TotalOrders  TotalSpent  LastOrderDate
   ------------  ---------  -----------  ----------  -------------
   Karan         Hyderabad  0            0.00        NULL
   Customer 4, result set 2: 0 rows

   Customer 99:  Msg 51040, Customer not found.
*/

-- Write your answer below

CREATE OR ALTER PROCEDURE dbo.usp_CustomerStatement
    @CustomerID INT
AS
BEGIN
    SET NOCOUNT ON;
-- Validate customer
    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Customer
        WHERE CustomerID = @CustomerID
    )
        THROW 51040, 'Customer not found.', 1;

-- Result Set 1: Customer summary
    SELECT
        C.CustomerName,
        C.City,
        COUNT(DISTINCT O.OrderID) AS TotalOrders,
        COALESCE(SUM(OI.Qty * OI.UnitPrice), 0.00) AS TotalSpent,
        MAX(O.OrderDate) AS LastOrderDate
    FROM dbo.Customer AS C
    LEFT JOIN dbo.Orders AS O
        ON C.CustomerID = O.CustomerID
    LEFT JOIN dbo.OrderItem AS OI
        ON O.OrderID = OI.OrderID
    WHERE C.CustomerID = @CustomerID
    GROUP BY C.CustomerID, C.CustomerName, C.City;

-- Result Set 2: Order details
    SELECT
        O.OrderID,
        O.OrderDate,
        P.ProductName,
        OI.Qty,
        OI.UnitPrice,
        OI.Qty * OI.UnitPrice AS LineTotal
    FROM dbo.Orders AS O
    JOIN dbo.OrderItem AS OI
        ON O.OrderID = OI.OrderID
    JOIN dbo.Product AS P
        ON OI.ProductID = P.ProductID
    WHERE O.CustomerID = @CustomerID
    ORDER BY O.OrderID, P.ProductName;

END;

EXEC dbo.usp_CustomerStatement @CustomerID = 1;
EXEC dbo.usp_CustomerStatement @CustomerID = 4;
EXEC dbo.usp_CustomerStatement @CustomerID = 99;
/*
 Stored procedure Scenario:

 Q.11 The Scenario: Marketing wants every active customer labelled with a loyalty tier based on lifetime spend. Create a procedure that returns the list.

   -> Only ACTIVE customers.
   -> TotalSpent of 50000 or more: 'Gold'.
   -> 10000 or more (and below 50000): 'Silver'.
   -> Above 0 (and below 10000): 'Bronze'.
   -> Exactly 0 (no orders): 'No orders'. TotalSpent must show 0.00, not NULL.
   -> Columns: CustomerName, TotalSpent, Tier. Sort by TotalSpent highest first, then CustomerName.

 Procedure : dbo.usp_CustomerTiers
 Parameters: (none)

 Test it with:

   EXEC dbo.usp_CustomerTiers;

 Expected output:

   CustomerName  TotalSpent  Tier
   ------------  ----------  --------
   Asha          62500.00    Gold
   Ravi          13500.00    Silver
   Karan         0.00        No orders
   Meena         0.00        No orders

   (Neha is inactive, so she is not listed.)
*/

-- Write your answer below
CREATE OR ALTER PROCEDURE dbo.usp_CustomerTiers
AS
BEGIN
    SET NOCOUNT ON;

    -- Calculate total spending for active customers
    WITH CustomerSpending AS (
        SELECT
            C.CustomerID,
            C.CustomerName,
            COALESCE(SUM(OI.Qty * OI.UnitPrice), 0.00) AS TotalSpent
        FROM dbo.Customer AS C
        LEFT JOIN dbo.Orders AS O
            ON C.CustomerID = O.CustomerID
        LEFT JOIN dbo.OrderItem AS OI
            ON O.OrderID = OI.OrderID
        WHERE C.IsActive = 1
        GROUP BY C.CustomerID, C.CustomerName
    )
    -- Assign loyalty tiers
    SELECT
        CustomerName,
        TotalSpent,
        CASE
            WHEN TotalSpent >= 50000 THEN 'Gold'
            WHEN TotalSpent >= 10000 THEN 'Silver'
            WHEN TotalSpent > 0 THEN 'Bronze'
            ELSE 'No orders'
        END AS Tier
    FROM CustomerSpending
    ORDER BY TotalSpent DESC, CustomerName ASC;
END
GO
EXEC dbo.usp_CustomerTiers;

/* ********************************************************************************
   ADVANCED
   ******************************************************************************** */

/*
 Stored procedure Scenario:

 Q.12 The Scenario: The warehouse receives a delivery with many products at once. Create a procedure that takes the whole delivery as a table-valued parameter and restocks everything together.

   -> First create the table type:  dbo.RestockList  (ProductID INT NOT NULL PRIMARY KEY, Qty INT NOT NULL).
   -> The list is empty:  THROW 51050, 'Restock list is empty.'
   -> Any line has Qty of zero or less:  THROW 51051, 'Quantities must be positive.'
   -> Any ProductID in the list does not exist:  THROW 51052, 'One or more products do not exist.'  In that case NO stock may change at all.
   -> Check in that order. Otherwise add each Qty to the product's StockQty inside a transaction.
   -> Finish by returning ProductName and StockQty for the products in the delivery, sorted by ProductID.

 Procedure : dbo.usp_RestockProducts
 Parameters: @Items dbo.RestockList READONLY

 Test it with:

   BEGIN TRAN;
       DECLARE @L dbo.RestockList;
       INSERT @L VALUES (2, 50), (4, 10);
       EXEC dbo.usp_RestockProducts @Items = @L;
   ROLLBACK;

   BEGIN TRAN;
       DECLARE @Bad dbo.RestockList;
       INSERT @Bad VALUES (2, 50), (99, 5);
       EXEC dbo.usp_RestockProducts @Items = @Bad;      -- error
   ROLLBACK;
   SELECT ProductName, StockQty FROM dbo.Product WHERE ProductID = 2;   -- must still be 100

   DECLARE @Neg dbo.RestockList;   INSERT @Neg VALUES (2, 0);
   EXEC dbo.usp_RestockProducts @Items = @Neg;          -- error
   DECLARE @Empty dbo.RestockList;
   EXEC dbo.usp_RestockProducts @Items = @Empty;        -- error

 Expected output:

   Delivery (2, 50) and (4, 10):
   ProductName  StockQty
   -----------  --------
   Mouse        150
   Monitor      25

   (2, 50) and (99, 5):  Msg 51052, One or more products do not exist.
   Mouse afterwards:     100   (the valid line was NOT applied either)

   (2, 0):    Msg 51051, Quantities must be positive.
   (empty):   Msg 51050, Restock list is empty.
*/

-- Write your answer below

CREATE TYPE dbo.RestockList AS TABLE
(
    ProductID INT NOT NULL PRIMARY KEY,
    Qty INT NOT NULL
);
GO

CREATE OR ALTER PROCEDURE dbo.usp_RestockProducts
    @Items dbo.RestockList READONLY
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Check whether the list is empty
        IF NOT EXISTS (
            SELECT 1
            FROM @Items
        )
            THROW 51050, 'Restock list is empty.', 1;

        -- Validate quantities
        IF EXISTS (
            SELECT 1
            FROM @Items
            WHERE Qty <= 0
        )
            THROW 51051, 'Quantities must be positive.', 1;

        -- Check whether all products exist
        IF EXISTS (
            SELECT 1
            FROM @Items AS I
            WHERE NOT EXISTS (
                SELECT 1
                FROM dbo.Product AS P WITH (UPDLOCK, HOLDLOCK)
                WHERE P.ProductID = I.ProductID
            )
        )
            THROW 51052, 'One or more products do not exist.', 1;

        -- Update product stock
        UPDATE P
        SET P.StockQty = P.StockQty + I.Qty
        FROM dbo.Product AS P
        JOIN @Items AS I
            ON P.ProductID = I.ProductID;

        -- Return updated products
        SELECT
            P.ProductName,
            P.StockQty
        FROM dbo.Product AS P
        JOIN @Items AS I
            ON P.ProductID = I.ProductID
        ORDER BY P.ProductID;

        COMMIT TRANSACTION;
    END TRY

    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END
GO

BEGIN TRAN;
   DECLARE @L dbo.RestockList;
   INSERT @L VALUES (2, 50), (4, 10);
    EXEC dbo.usp_RestockProducts @Items = @L;
ROLLBACK;
GO

BEGIN TRAN;
    DECLARE @Bad dbo.RestockList;
    INSERT @Bad VALUES (2, 50), (99, 5);
    EXEC dbo.usp_RestockProducts @Items = @Bad;      -- error
ROLLBACK;
SELECT ProductName, StockQty FROM dbo.Product WHERE ProductID = 2;   -- must still be 100

DECLARE @Neg dbo.RestockList;   INSERT @Neg VALUES (2, 0);
EXEC dbo.usp_RestockProducts @Items = @Neg;          -- error
EXEC dbo.usp_RestockProducts @Items = @Empty;        -- error

/*
 Stored procedure Scenario:
 Q.13 The Scenario: Build the full "buy now" operation. A customer pays for an order from their wallet. Create one procedure that checks everything, then takes the stock, creates the order, and charges the wallet as a single transaction. If any step fails, NOTHING may change.

   -> Quantity is zero or less:  THROW 51060, 'Quantity must be positive.'
   -> Customer does not exist or is not active:  THROW 51061, 'Customer not found or not active.'
   -> Product does not exist:  THROW 51062, 'Product not found.'
   -> Not enough stock:  THROW 51063, 'Not enough stock.'
   -> Wallet balance is lower than Qty * Price (a customer with no wallet counts as balance 0):  THROW 51064, 'Insufficient wallet balance.'
   -> Check in exactly that order.
   -> Then, in ONE transaction (with XACT_ABORT): reduce the stock, insert the order with Status 'Placed', insert the order item at the CURRENT product price, and subtract the total from the wallet.
   -> Hand back the new OrderID in an OUTPUT parameter.

 Procedure : dbo.usp_PlaceOrderPaidByWallet
 Parameters: @CustomerID INT, @ProductID INT, @Qty INT, @OrderID INT OUTPUT

 Test it with:

   -- Wrap each test in BEGIN TRAN ... ROLLBACK, and check the state INSIDE the transaction.
   DECLARE @Id INT;
   BEGIN TRAN;
       EXEC dbo.usp_PlaceOrderPaidByWallet 1, 2, 2, @Id OUTPUT;
       SELECT @Id AS OrderID;
       SELECT StockQty FROM dbo.Product WHERE ProductID = 2;
       SELECT Balance  FROM dbo.CustomerWallet WHERE CustomerID = 1;
   ROLLBACK;

   EXEC dbo.usp_PlaceOrderPaidByWallet 3, 1, 1,  @Id OUTPUT;   -- error
   EXEC dbo.usp_PlaceOrderPaidByWallet 4, 2, 1,  @Id OUTPUT;   -- error
   EXEC dbo.usp_PlaceOrderPaidByWallet 1, 4, 20, @Id OUTPUT;   -- error
   EXEC dbo.usp_PlaceOrderPaidByWallet 1, 99, 1, @Id OUTPUT;   -- error
   EXEC dbo.usp_PlaceOrderPaidByWallet 5, 2, 1,  @Id OUTPUT;   -- error
   EXEC dbo.usp_PlaceOrderPaidByWallet 1, 2, 0,  @Id OUTPUT;   -- error

   SELECT COUNT(*) AS Orders FROM dbo.Orders;                  -- still 3 after the failures

 Expected output:

   Customer 1 buys 2 mice (total 1000.00):
   OrderID
   -------
   4

   StockQty (Mouse):  98
   Balance (wallet of customer 1):  4000.00

   Errors, in the order of the calls:
   (3, 1, 1):    Msg 51064, Insufficient wallet balance.   (needs 60000, has 1000)
   (4, 2, 1):    Msg 51064, Insufficient wallet balance.   (no wallet)
   (1, 4, 20):   Msg 51063, Not enough stock.              (Monitor stock is 15)
   (1, 99, 1):   Msg 51062, Product not found.
   (5, 2, 1):    Msg 51061, Customer not found or not active.
   (1, 2, 0):    Msg 51060, Quantity must be positive.

   Orders after all failures:  3

   Note: identity values are not rolled back, so a second run of the success test
   shows OrderID 5. Re-run ShopDB_Reset.sql to start clean.
*/

-- Write your answer below

CREATE OR ALTER PROCEDURE dbo.usp_PlaceOrderPaidByWallet
    @CustomerID INT,
    @ProductID INT,
    @Qty INT,
    @OrderID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Price DECIMAL(19,2);
    DECLARE @StockQty INT;
    DECLARE @Balance DECIMAL(19,2) = 0;
    DECLARE @Total DECIMAL(19,2);

    SET @OrderID = NULL;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 1. Validate quantity
        IF @Qty IS NULL OR @Qty <= 0
            THROW 51060, 'Quantity must be positive.', 1;

        -- 2. Validate customer
        IF NOT EXISTS (
            SELECT 1
            FROM dbo.Customer WITH (HOLDLOCK)
            WHERE CustomerID = @CustomerID
                AND IsActive = 1
        )
            THROW 51061, 'Customer not found or not active.', 1;

        -- 3. Get product price and stock
        SELECT
            @Price = Price,
            @StockQty = StockQty
        FROM dbo.Product WITH (UPDLOCK, HOLDLOCK)
        WHERE ProductID = @ProductID;

        IF @@ROWCOUNT = 0
            THROW 51062, 'Product not found.', 1;

        -- 4. Validate stock
        IF @StockQty < @Qty
            THROW 51063, 'Not enough stock.', 1;

        -- 5. Calculate total and check wallet balance
        SET @Total = @Qty * @Price;

        SELECT @Balance = Balance
        FROM dbo.CustomerWallet WITH (UPDLOCK, HOLDLOCK)
        WHERE CustomerID = @CustomerID;

        IF @Balance < @Total
            THROW 51064, 'Insufficient wallet balance.', 1;

        -- 6. Reduce product stock
        UPDATE dbo.Product
        SET StockQty = StockQty - @Qty
        WHERE ProductID = @ProductID;

        -- 7. Create order
        INSERT INTO dbo.Orders
            (CustomerID, OrderDate, Status)
        VALUES
            (@CustomerID, GETDATE(), 'Placed');

        SET @OrderID = SCOPE_IDENTITY();

        -- 8. Create order item
        INSERT INTO dbo.OrderItem
            (OrderID, ProductID, Qty, UnitPrice)
        VALUES
            (@OrderID, @ProductID, @Qty, @Price);

        -- 9. Deduct wallet balance
        UPDATE dbo.CustomerWallet
        SET Balance = Balance - @Total
        WHERE CustomerID = @CustomerID;

        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @OrderID = NULL;

        THROW;

    END CATCH
END;


 -- Test 1: Successful order
DECLARE @Id INT;
BEGIN TRAN;
    EXEC dbo.usp_PlaceOrderPaidByWallet 1, 2, 2, @Id OUTPUT;

    SELECT @Id AS OrderID;

    SELECT StockQty
    FROM dbo.Product
    WHERE ProductID = 2;

    SELECT Balance
    FROM dbo.CustomerWallet
    WHERE CustomerID = 1;
ROLLBACK;
GO

-- Test 1: Successful order
DECLARE @Id INT;
BEGIN TRAN;
    EXEC dbo.usp_PlaceOrderPaidByWallet 1, 2, 2, @Id OUTPUT;

    SELECT @Id AS OrderID;

    SELECT StockQty
    FROM dbo.Product
    WHERE ProductID = 2;

    SELECT Balance
    FROM dbo.CustomerWallet
    WHERE CustomerID = 1;
ROLLBACK;
GO
-- Test 2: Insufficient wallet balance
DECLARE @Id INT;
EXEC dbo.usp_PlaceOrderPaidByWallet 3, 1, 1, @Id OUTPUT;
GO
-- Test 3: Customer has no wallet
DECLARE @Id INT;
EXEC dbo.usp_PlaceOrderPaidByWallet 4, 2, 1, @Id OUTPUT;
GO
-- Test 4: Insufficient stock
DECLARE @Id INT;
EXEC dbo.usp_PlaceOrderPaidByWallet 1, 4, 20, @Id OUTPUT;
GO
-- Test 5: Product not found
DECLARE @Id INT;
EXEC dbo.usp_PlaceOrderPaidByWallet 1, 99, 1, @Id OUTPUT;
GO
-- Test 6: Inactive customer
DECLARE @Id INT;
EXEC dbo.usp_PlaceOrderPaidByWallet 5, 2, 1, @Id OUTPUT;
GO
-- Test 7: Invalid quantity
DECLARE @Id INT;
EXEC dbo.usp_PlaceOrderPaidByWallet 1, 2, 0, @Id OUTPUT;
GO
-- Check the total number of orders
SELECT COUNT(*) AS Orders
FROM dbo.Orders;
GO

/*
 Stored procedure Scenario:
 Q.14 The Scenario: The order screen has three optional filters. Build the search procedure with DYNAMIC SQL, so each combination of filters gets its own cached plan.

   -> Parameters: @CustomerID INT = NULL, @Status VARCHAR(20) = NULL, @MinTotal DECIMAL(12,2) = NULL.
   -> Use sp_executesql. Every value must travel as a parameter, never glued into the text.
   -> Add a condition only for a filter that has a value. @MinTotal applies to the ORDER TOTAL (Qty * UnitPrice summed per order), so it belongs in a HAVING clause.
   -> Columns: OrderID, CustomerName, OrderDate, Status, OrderTotal. Sort by OrderID.
   -> Add a @ShowSql BIT = 0 parameter that PRINTs the finished text when it is 1.

 Procedure : dbo.usp_SearchOrders
 Parameters: @CustomerID INT = NULL, @Status VARCHAR(20) = NULL, @MinTotal DECIMAL(12,2) = NULL, @ShowSql BIT = 0

 Test it with:

   EXEC dbo.usp_SearchOrders @CustomerID = 1;
   EXEC dbo.usp_SearchOrders @Status = 'Shipped';
   EXEC dbo.usp_SearchOrders @MinTotal = 10000;
   EXEC dbo.usp_SearchOrders @Status = 'Placed', @MinTotal = 1000;
   EXEC dbo.usp_SearchOrders;

 Expected output:

   @CustomerID = 1:
   OrderID  CustomerName  OrderDate   Status     OrderTotal
   -------  ------------  ----------  ---------  ----------
   1        Asha          2026-11-01  Delivered  61000.00
   3        Asha          2026-11-05  Placed     1500.00

   @Status = 'Shipped':
   OrderID  CustomerName  OrderDate   Status   OrderTotal
   -------  ------------  ----------  -------  ----------
   2        Ravi          2026-11-02  Shipped  13500.00

   @MinTotal = 10000:
   OrderID  CustomerName  OrderDate   Status     OrderTotal
   -------  ------------  ----------  ---------  ----------
   1        Asha          2026-11-01  Delivered  61000.00
   2        Ravi          2026-11-02  Shipped    13500.00

   @Status = 'Placed', @MinTotal = 1000:
   OrderID  CustomerName  OrderDate   Status  OrderTotal
   -------  ------------  ----------  ------  ----------
   3        Asha          2026-11-05  Placed  1500.00

   No filters:  3 rows (orders 1, 2, 3)
*/

-- Write your answer below
CREATE OR ALTER PROCEDURE dbo.usp_SearchOrders
    @CustomerID INT = NULL,
    @Status VARCHAR(20) = NULL,
    @MinTotal DECIMAL(12,2) = NULL,
    @ShowSql BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. Define the base SQL
    DECLARE @Sql NVARCHAR(MAX);

    SET @Sql = N'
        SELECT
            O.OrderID,
            C.CustomerName,
            O.OrderDate,
            O.Status,
            COALESCE(SUM(OI.Qty * OI.UnitPrice), 0) AS OrderTotal
        FROM dbo.Orders O
        INNER JOIN dbo.Customer C
            ON O.CustomerID = C.CustomerID
        LEFT JOIN dbo.OrderItem OI
            ON O.OrderID = OI.OrderID
        WHERE 1 = 1';

    -- 2. Add customer filter
    IF @CustomerID IS NOT NULL
        SET @Sql = @Sql + N'
            AND O.CustomerID = @CustomerID';

    -- 3. Add status filter
    IF @Status IS NOT NULL
        SET @Sql = @Sql + N'
            AND O.Status = @Status';

    -- 4. Add GROUP BY
    SET @Sql = @Sql + N'
        GROUP BY
            O.OrderID,
            C.CustomerName,
            O.OrderDate,
            O.Status';

    -- 5. Add minimum order total filter
    IF @MinTotal IS NOT NULL
        SET @Sql = @Sql + N'
        HAVING COALESCE(SUM(OI.Qty * OI.UnitPrice), 0) >= @MinTotal';

    -- 6. Add ORDER BY
    SET @Sql = @Sql + N'
        ORDER BY O.OrderID;';

    -- 7. Print the generated SQL
    IF @ShowSql = 1
        PRINT @Sql;

    -- 8. Execute dynamic SQL
    EXEC sp_executesql
        @Sql,
        N'@CustomerID INT,
          @Status VARCHAR(20),
          @MinTotal DECIMAL(12,2)',
        @CustomerID = @CustomerID,
        @Status = @Status,
        @MinTotal = @MinTotal;
END;

EXEC dbo.usp_SearchOrders @CustomerID = 1;
EXEC dbo.usp_SearchOrders @Status = 'Shipped';
EXEC dbo.usp_SearchOrders @MinTotal = 10000;
EXEC dbo.usp_SearchOrders @Status = 'Placed', @MinTotal = 1000;
EXEC dbo.usp_SearchOrders;

/*
 Stored procedure Scenario:

 Q.15 The Scenario: A nightly job refreshes a product sales summary table. Create the table and a procedure that rebuilds it. Running the procedure twice must never duplicate rows.

   -> First create the table:  dbo.ProductSalesSummary (ProductID INT PRIMARY KEY, UnitsSold INT NOT NULL, Revenue DECIMAL(12,2) NOT NULL).
   -> The procedure empties the table and refills it inside ONE transaction, so a reader never sees a half-filled table.
   -> UnitsSold = total Qty sold per product. Revenue = total Qty * UnitPrice per product.
   -> EVERY product in dbo.Product must appear, even one with no sales (UnitsSold 0, Revenue 0.00).
   -> Use TRY...CATCH with a rollback and THROW.

 Procedure : dbo.usp_RefreshProductSales
 Parameters: (none)

 Test it with:

   EXEC dbo.usp_RefreshProductSales;
   EXEC dbo.usp_RefreshProductSales;           -- run it twice
   SELECT ProductID, UnitsSold, Revenue FROM dbo.ProductSalesSummary ORDER BY ProductID;

   -- A product with no sales must still appear:
   BEGIN TRAN;
       INSERT dbo.Product (ProductName, Price, StockQty) VALUES ('Webcam', 3000, 20);
       EXEC dbo.usp_RefreshProductSales;
       SELECT ProductID, UnitsSold, Revenue FROM dbo.ProductSalesSummary ORDER BY ProductID;
   ROLLBACK;

 Expected output:

   After two runs (4 rows, no duplicates):
   ProductID  UnitsSold  Revenue
   ---------  ---------  --------
   1          1          60000.00
   2          5          2500.00
   3          1          1500.00
   4          1          12000.00

   With the Webcam inside the transaction (5 rows):
   ProductID  UnitsSold  Revenue
   ---------  ---------  --------
   1          1          60000.00
   2          5          2500.00
   3          1          1500.00
   4          1          12000.00
   5          0          0.00

   (Run the Webcam test last. The rolled-back product still uses up an identity value.)
*/

-- Write your answer below

CREATE TABLE dbo.ProductSalesSummary (
    ProductID INT PRIMARY KEY,
    UnitsSold INT NOT NULL,
    Revenue DECIMAL(12,2) NOT NULL
);

CREATE OR ALTER PROCEDURE dbo.usp_RefreshProductSales
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 1. Empty the summary table
        TRUNCATE TABLE dbo.ProductSalesSummary;

        -- 2. Rebuild the summary table
        INSERT INTO dbo.ProductSalesSummary
            (ProductID, UnitsSold, Revenue)
        SELECT
            P.ProductID,
            COALESCE(SUM(OI.Qty), 0) AS UnitsSold,
            COALESCE(SUM(OI.Qty * OI.UnitPrice), 0) AS Revenue
        FROM dbo.Product P
        LEFT JOIN dbo.OrderItem OI
            ON P.ProductID = OI.ProductID
        GROUP BY P.ProductID;

        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH
END;

EXEC dbo.usp_RefreshProductSales;
EXEC dbo.usp_RefreshProductSales;           -- run it twice
SELECT ProductID, UnitsSold, Revenue FROM dbo.ProductSalesSummary ORDER BY ProductID;
   -- A product with no sales must still appear:
   BEGIN TRAN;
       INSERT dbo.Product (ProductName, Price, StockQty) VALUES ('Webcam', 3000, 20);
       EXEC dbo.usp_RefreshProductSales;
       SELECT ProductID, UnitsSold, Revenue FROM dbo.ProductSalesSummary ORDER BY ProductID;
   ROLLBACK;
