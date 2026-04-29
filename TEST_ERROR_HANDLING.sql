-- Test error handling: Duplicate table and duplicate primary keys
-- Run this on a database that already has Users table with data

-- Query 1: Try to create existing table (should fail)
CREATE TABLE Users (Id INT PRIMARY KEY, FirstName VARCHAR(50));

-- Query 2: Try to insert duplicate primary key (should fail)
INSERT INTO Users (Id, FirstName, LastName, Age, Email) VALUES (1, 'Duplicate', 'Test', 99, 'dup@test.com');

-- Query 3: Valid INSERT with new PK (should succeed)
INSERT INTO Users (Id, FirstName, LastName, Age, Email) VALUES (999, 'NewUser', 'Test', 55, 'new@test.com');

-- Query 4: Verify the new row was inserted
SELECT * FROM Users WHERE Id = 999;

-- Query 5: Try another duplicate (should fail)
INSERT INTO Users (Id, FirstName, LastName, Age, Email) VALUES (999, 'Another', 'Dup', 66, 'dup2@test.com');
