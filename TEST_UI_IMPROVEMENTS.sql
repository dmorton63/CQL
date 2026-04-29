-- Quick test file for UI improvements
-- Tests multiple queries, Clear button, and Load SQL File button

-- Query 1: Basic SELECT
SELECT FirstName, LastName FROM Users WHERE Age < 30;

-- Query 2: COUNT aggregate
SELECT COUNT(*) FROM Orders;

-- Query 3: Simple JOIN
SELECT u.FirstName, o.Product, o.Amount
FROM Users AS u INNER JOIN Orders AS o ON u.Id = o.UserId
WHERE o.Amount > 20
LIMIT 3;
