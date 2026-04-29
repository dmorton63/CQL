-- ========================================
-- RIGHT JOIN Test Suite for CQL Database
-- ========================================
-- Tests the RIGHT JOIN implementation which returns:
-- - All rows from the RIGHT table
-- - Matching rows from the LEFT table
-- - NULL values for left table columns when no match exists
--
-- This is the mirror operation of LEFT JOIN
-- ========================================

-- ========================================
-- Setup: Drop existing tables and recreate
-- This ensures clean test state every time
-- ========================================
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Departments;


-- Create test tables
CREATE TABLE Departments (
    DeptId INT PRIMARY KEY,
    DeptName VARCHAR(50),
    Location VARCHAR(50)
);

CREATE TABLE Employees (
    EmpId INT PRIMARY KEY,
    Name VARCHAR(50),
    DeptId INT,
    Salary REAL
);

-- Insert departments (some with no employees)
INSERT INTO Departments VALUES (1, 'Engineering', 'Building A');
INSERT INTO Departments VALUES (2, 'Sales', 'Building B');
INSERT INTO Departments VALUES (3, 'Marketing', 'Building C');
INSERT INTO Departments VALUES (4, 'HR', 'Building D');
INSERT INTO Departments VALUES (5, 'Finance', 'Building E');

-- Insert employees (some departments have employees, some don't)
-- NOTE: Only 4 employees initially - Eve is added later in Test 8
INSERT INTO Employees VALUES (101, 'Alice Anderson', 1, 75000.00);
INSERT INTO Employees VALUES (102, 'Bob Brown', 1, 80000.00);
INSERT INTO Employees VALUES (103, 'Charlie Clark', 2, 65000.00);
INSERT INTO Employees VALUES (104, 'Diana Davis', 3, 70000.00);
-- Note: No employees in HR (DeptId=4) or Finance (DeptId=5)
-- LIST all Departments before testing:
SELECT * FROM Departments;
GO
-- LIST All Employees before testing...
SELECT * FROM Employees; 
GO
-- ========================================
-- Test 1: Basic RIGHT JOIN
-- Returns all employees with their department info
-- ========================================
SELECT * FROM Departments RIGHT JOIN Employees ON Departments.DeptId = Employees.DeptId;

-- Expected: 4 rows (Eve is added later in Test 8)
-- Engineering: Alice, Bob
-- Sales: Charlie
-- Marketing: Diana

-- ========================================
-- Test 2: RIGHT JOIN with specific columns
-- ========================================
SELECT Employees.Name, Employees.Salary, Departments.DeptName, Departments.Location
FROM Departments RIGHT JOIN Employees ON Departments.DeptId = Employees.DeptId;

-- Expected: 4 rows showing employee names, salaries, and their department info

-- ========================================
-- Test 3: RIGHT JOIN with table aliases
-- ========================================
SELECT e.Name, e.Salary, d.DeptName
FROM Departments AS d RIGHT JOIN Employees AS e ON d.DeptId = e.DeptId;

-- Expected: 4 rows with shorter column names (Eve is added later in Test 8)

-- ========================================
-- Test 4: RIGHT JOIN with WHERE clause
-- Filter employees making over $70,000
-- ========================================
SELECT e.Name, e.Salary, d.DeptName
FROM Departments AS d RIGHT JOIN Employees AS e ON d.DeptId = e.DeptId
WHERE e.Salary > 70000;

-- Expected BEFORE Test 8: 2 rows (Alice: 75000, Bob: 80000)
-- Expected AFTER Test 8: 3 rows (Alice: 75000, Eve: 72000, Bob: 80000)

-- ========================================
-- Test 5: RIGHT JOIN with ORDER BY
-- Sort by salary descending
-- ========================================
SELECT e.Name, e.Salary, d.DeptName
FROM Departments AS d RIGHT JOIN Employees AS e ON d.DeptId = e.DeptId
ORDER BY e.Salary DESC;

-- Expected BEFORE Test 8: 4 rows sorted:
-- Bob: 80000, Alice: 75000, Diana: 70000, Charlie: 65000
-- Expected AFTER Test 8: 5 rows sorted:
-- Bob: 80000, Alice: 75000, Eve: 72000, Diana: 70000, Charlie: 65000

-- ========================================
-- Test 6: RIGHT JOIN with LIMIT
-- Get top 3 highest paid employees
-- NOTE: Results depend on whether Test 8 has run (adds Eve with 72000 salary)
-- ========================================
SELECT e.Name, e.Salary, d.DeptName, d.Location
FROM Departments AS d RIGHT JOIN Employees AS e ON d.DeptId = e.DeptId
ORDER BY e.Salary DESC
LIMIT 3;

-- Expected BEFORE Test 8: 3 rows (Bob 80000, Alice 75000, Diana 70000)
-- Expected AFTER Test 8: 3 rows (Bob 80000, Alice 75000, Eve 72000)

-- ========================================
-- Test 7: Comparison - LEFT vs RIGHT JOIN
-- These should return the SAME results (just table order reversed)
-- ========================================

-- LEFT JOIN: All departments, show employees if exist
SELECT d.DeptName, e.Name, e.Salary
FROM Departments AS d LEFT JOIN Employees AS e ON d.DeptId = e.DeptId;

-- RIGHT JOIN: All employees, show department if exists
-- (Reverse the table order for equivalent result)
SELECT d.DeptName, e.Name, e.Salary
FROM Employees AS e RIGHT JOIN Departments AS d ON e.DeptId = d.DeptId;

-- Note: Both should show 6 rows (5 departments total)
-- Engineering: Alice, Bob (2 rows)
-- Sales: Charlie
-- Marketing: Diana
-- HR: NULL (no employees)
-- Finance: NULL (no employees)

-- ========================================
-- Test 8: RIGHT JOIN showing orphaned employees
-- (Employees with invalid/missing department IDs)
-- ========================================

-- Add an employee with invalid DeptId (99 doesn't exist in Departments)
INSERT INTO Employees VALUES (105, 'Eve Evans', 99, 72000.00);

-- Now query - Eve should show with NULL department
SELECT e.Name, e.Salary, d.DeptName
FROM Departments AS d RIGHT JOIN Employees AS e ON d.DeptId = e.DeptId;

-- Expected: 5 rows total
-- 4 employees with valid departments (Alice, Bob, Charlie, Diana)
-- 1 employee (Eve) with NULL department (orphaned - DeptId=99 doesn't exist)

-- ========================================
-- Test 9: Complex query with multiple features
-- ========================================
SELECT e.EmpId, e.Name, e.Salary, d.DeptName, d.Location
FROM Departments AS d RIGHT JOIN Employees AS e ON d.DeptId = e.DeptId
WHERE e.Salary >= 70000
ORDER BY e.Salary DESC
LIMIT 10;

-- Expected: 4 rows (Bob: 80000, Alice: 75000, Eve: 72000, Diana: 70000)

-- ========================================
-- Test 10: RIGHT JOIN with compound WHERE
-- ========================================
SELECT e.Name, e.Salary, d.DeptName
FROM Departments AS d RIGHT JOIN Employees AS e ON d.DeptId = e.DeptId
WHERE e.Salary > 65000 AND d.Location = 'Building A';

-- Expected: 2 rows (Alice and Bob from Engineering in Building A with salary > 65000)

-- ========================================
-- END OF RIGHT JOIN TESTS
-- ========================================

