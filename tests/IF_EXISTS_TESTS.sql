-- ========================================
-- IF EXISTS Feature Test
-- ========================================
-- Tests the DROP TABLE IF EXISTS implementation

-- Test 1: Drop non-existent table with IF EXISTS (should succeed)
DROP TABLE IF EXISTS NonExistentTable;

-- Test 2: Create a table
CREATE TABLE TestTable (
    Id INT PRIMARY KEY,
    Name VARCHAR(50)
);

-- Test 3: Drop existing table with IF EXISTS (should succeed)
DROP TABLE IF EXISTS TestTable;

-- Test 4: Drop same table again with IF EXISTS (should succeed, not error)
DROP TABLE IF EXISTS TestTable;

-- Test 5: Try to drop non-existent table WITHOUT IF EXISTS (should error)
-- DROP TABLE NonExistentTable;  -- Uncomment to test error case

-- ========================================
-- Real-world scenario: Idempotent setup script
-- ========================================

-- Clean slate - works every time
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Customers;

-- Create fresh tables
CREATE TABLE Customers (
    CustomerId INT PRIMARY KEY,
    CustomerName VARCHAR(100)
);

CREATE TABLE Orders (
    OrderId INT PRIMARY KEY,
    CustomerId INT,
    OrderDate VARCHAR(20)
);

-- Insert test data
INSERT INTO Customers VALUES (1, 'Acme Corp');
INSERT INTO Customers VALUES (2, 'Wayne Enterprises');

INSERT INTO Orders VALUES (101, 1, '2026-04-29');
INSERT INTO Orders VALUES (102, 2, '2026-04-30');

-- Verify
SELECT * FROM Customers;
SELECT * FROM Orders;

-- ========================================
-- END OF IF EXISTS TESTS
-- ======================================