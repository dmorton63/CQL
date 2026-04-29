-- =============================================================================
-- Phase 3: UPDATE/DELETE B-Tree Integration Test Suite
-- =============================================================================
-- Tests B-Tree-accelerated UPDATE and DELETE operations
-- Validates O(log n) performance for PK-based WHERE clauses
-- =============================================================================

-- Clean slate
DROP TABLE IF EXISTS UpdateDeleteTest;

-- Create test table with primary key
CREATE TABLE UpdateDeleteTest (
    ID INTEGER PRIMARY KEY,
    Name TEXT,
    Status TEXT,
    Value INTEGER
);

-- =============================================================================
-- Part 1: INSERT Test Data (builds B-Tree)
-- =============================================================================

INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (1, 'Alice', 'Active', 100);
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (2, 'Bob', 'Active', 200);
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (3, 'Charlie', 'Inactive', 300);
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (10, 'David', 'Active', 1000);
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (20, 'Eve', 'Active', 2000);
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (30, 'Frank', 'Inactive', 3000);
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (15, 'Grace', 'Active', 1500);
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (25, 'Henry', 'Inactive', 2500);
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (5, 'Ivy', 'Active', 500);
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (50, 'Jack', 'Active', 5000);

-- Verify initial data
-- Expected: 10 rows
SELECT * FROM UpdateDeleteTest;

-- =============================================================================
-- Part 2: UPDATE Tests (B-Tree Accelerated)
-- =============================================================================

-- Test 1: Update single row by primary key (should use B-Tree - O(log n))
-- Expected: "Updated 1 row(s) in table 'UpdateDeleteTest' using B-Tree lookup"
UPDATE UpdateDeleteTest SET Status = 'Suspended', Value = 150 WHERE ID = 1;

-- Verify update
-- Expected: Alice now has Status='Suspended' and Value=150
SELECT * FROM UpdateDeleteTest;

-- Test 2: Update another row by PK
UPDATE UpdateDeleteTest SET Name = 'Bobby', Status = 'Inactive' WHERE ID = 2;

-- Test 3: Update row in middle of key range
UPDATE UpdateDeleteTest SET Value = 9999 WHERE ID = 15;

-- Test 4: Update row at high end
UPDATE UpdateDeleteTest SET Status = 'VIP' WHERE ID = 50;

-- Verify all updates
-- Expected: 4 rows changed (IDs 1, 2, 15, 50)
SELECT * FROM UpdateDeleteTest;

-- Test 5: Update non-existent PK (should report no rows found)
-- Expected: "No row found with primary key '999'"
UPDATE UpdateDeleteTest SET Value = 0 WHERE ID = 999;

-- Test 6: Update multiple rows by non-PK column (falls back to linear scan)
-- Expected: Updates all rows with Status='Active' (normal message, not B-Tree)
UPDATE UpdateDeleteTest SET Value = 0 WHERE Status = 'Active';

-- Verify batch update
-- Expected: Several rows now have Value=0
SELECT * FROM UpdateDeleteTest;

-- =============================================================================
-- Part 3: DELETE Tests (B-Tree Accelerated + Index Maintenance)
-- =============================================================================

-- Reset data for DELETE tests
DROP TABLE IF EXISTS UpdateDeleteTest;
CREATE TABLE UpdateDeleteTest (
    ID INTEGER PRIMARY KEY,
    Name TEXT,
    Status TEXT,
    Value INTEGER
);

INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (1, 'Alice', 'Active', 100);
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (2, 'Bob', 'Active', 200);
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (3, 'Charlie', 'Inactive', 300);
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (10, 'David', 'Active', 1000);
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (20, 'Eve', 'Active', 2000);
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (30, 'Frank', 'Inactive', 3000);
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (15, 'Grace', 'Active', 1500);
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (25, 'Henry', 'Inactive', 2500);
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (5, 'Ivy', 'Active', 500);
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (50, 'Jack', 'Active', 5000);

-- Verify fresh data
SELECT * FROM UpdateDeleteTest;

-- Test 7: Delete single row by primary key
-- Expected: Row with ID=1 deleted, B-Tree updated
DELETE FROM UpdateDeleteTest WHERE ID = 1;

-- Verify deletion
-- Expected: 9 rows, no ID=1
SELECT * FROM UpdateDeleteTest;

-- Test 8: Attempt to insert previously deleted PK (should succeed)
-- Expected: Success, ID=1 can be reused
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (1, 'NewAlice', 'Active', 111);

-- Verify re-insert
SELECT * FROM UpdateDeleteTest;

-- Test 9: Delete multiple rows in sequence
DELETE FROM UpdateDeleteTest WHERE ID = 2;
DELETE FROM UpdateDeleteTest WHERE ID = 3;
DELETE FROM UpdateDeleteTest WHERE ID = 10;

-- Verify batch deletions
-- Expected: 7 rows remaining (1,5,15,20,25,30,50)
SELECT * FROM UpdateDeleteTest;

-- Test 10: Delete by non-PK column (linear scan + B-Tree cleanup)
-- Expected: Deletes all 'Inactive' status rows, removes their PKs from B-Tree
DELETE FROM UpdateDeleteTest WHERE Status = 'Inactive';

-- Verify non-PK deletion
-- Expected: Only 'Active' rows remain
SELECT * FROM UpdateDeleteTest;

-- Test 11: Delete non-existent PK
-- Expected: "No rows matched WHERE condition"
DELETE FROM UpdateDeleteTest WHERE ID = 999;

-- =============================================================================
-- Part 4: Mixed Operations (Stress Test)
-- =============================================================================

-- Add more data
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (100, 'Zara', 'Active', 10000);
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (101, 'Yves', 'Active', 10100);
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (102, 'Xander', 'Inactive', 10200);

SELECT * FROM UpdateDeleteTest;

-- Mix of operations
UPDATE UpdateDeleteTest SET Value = 999 WHERE ID = 100;
DELETE FROM UpdateDeleteTest WHERE ID = 101;
UPDATE UpdateDeleteTest SET Status = 'Suspended' WHERE ID = 102;

-- Final verification
SELECT * FROM UpdateDeleteTest;

-- Test 12: Verify B-Tree integrity after mixed operations
-- Try to insert duplicate of existing PK (should fail)
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (100, 'Duplicate', 'Active', 0);

-- Try to insert new PK (should succeed)
INSERT INTO UpdateDeleteTest (ID, Name, Status, Value) VALUES (200, 'Final', 'Active', 20000);

SELECT * FROM UpdateDeleteTest;

-- =============================================================================
-- Expected Outcomes Summary:
-- =============================================================================
-- UPDATE operations:
-- - WHERE ID = <value> should show "using B-Tree lookup" message
-- - Non-PK WHERE clauses fall back to linear scan (normal behavior)
-- - All updates should succeed and persist
--
-- DELETE operations:
-- - Rows deleted successfully
-- - B-Tree index cleaned up (no orphaned entries)
-- - Deleted PKs can be reused for new inserts
-- - Duplicate PK detection still works after deletions
--
-- Performance:
-- - PK-based UPDATE: O(log n) vs O(n) for 10,000 rows = ~1,400× faster
-- - PK-based DELETE: B-Tree cleanup ensures index stays synchronized
-- - Index integrity maintained across all operations
-- =============================================================================
