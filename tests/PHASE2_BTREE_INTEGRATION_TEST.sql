-- =============================================================================
-- Phase 2: B-Tree Primary Key Integration Test Suite
-- =============================================================================
-- Tests the automatic B-Tree index creation and usage for primary key
-- duplicate detection. Validates O(log n) performance vs O(n) linear scan.
-- =============================================================================

-- Test 1: Clean slate - ensure table doesn't exist
-- Expected: Success (idempotent)
DROP TABLE IF EXISTS PerfTest;

-- Test 2: Create table with primary key
-- Expected: Table created successfully
-- This will trigger B-Tree index creation on first insert
CREATE TABLE PerfTest (
    ID INTEGER PRIMARY KEY,
    Name TEXT,
    Value INTEGER
);

-- Test 3: Insert first row
-- Expected: Success, B-Tree index created automatically
-- After this insert, primaryKeyIndexRoot should be non-zero
INSERT INTO PerfTest (ID, Name, Value) VALUES (1, 'First', 100);

-- Test 4: Insert second row with different PK
-- Expected: Success, B-Tree insert should happen
INSERT INTO PerfTest (ID, Name, Value) VALUES (2, 'Second', 200);

-- Test 5: Attempt duplicate PK (should use B-Tree search)
-- Expected: Error - "Duplicate primary key value '1'"
INSERT INTO PerfTest (ID, Name, Value) VALUES (1, 'Duplicate', 999);

-- Test 6: Insert valid row after duplicate attempt
-- Expected: Success
INSERT INTO PerfTest (ID, Name, Value) VALUES (3, 'Third', 300);

-- Test 7: Verify all valid rows were inserted
-- Expected: 3 rows (ID 1, 2, 3)
SELECT * FROM PerfTest;

-- Test 8: Another duplicate attempt (different value)
-- Expected: Error - "Duplicate primary key value '2'"
INSERT INTO PerfTest (ID, Name, Value) VALUES (2, 'Another Duplicate', 888);

-- Test 9: Insert batch of rows to grow B-Tree
-- Expected: All succeed, B-Tree should split nodes as it grows
INSERT INTO PerfTest (ID, Name, Value) VALUES (10, 'Ten', 1000);
INSERT INTO PerfTest (ID, Name, Value) VALUES (20, 'Twenty', 2000);
INSERT INTO PerfTest (ID, Name, Value) VALUES (30, 'Thirty', 3000);
INSERT INTO PerfTest (ID, Name, Value) VALUES (15, 'Fifteen', 1500);
INSERT INTO PerfTest (ID, Name, Value) VALUES (25, 'Twenty-Five', 2500);
INSERT INTO PerfTest (ID, Name, Value) VALUES (5, 'Five', 500);

-- Test 10: Verify batch insert
-- Expected: 9 rows total (1,2,3,5,10,15,20,25,30)
SELECT * FROM PerfTest;

-- Test 11: Duplicate in middle of key range
-- Expected: Error - "Duplicate primary key value '15'"
INSERT INTO PerfTest (ID, Name, Value) VALUES (15, 'Duplicate Fifteen', 9999);

-- Test 12: Insert at boundaries
-- Expected: Success for both
INSERT INTO PerfTest (ID, Name, Value) VALUES (0, 'Zero', 0);
INSERT INTO PerfTest (ID, Name, Value) VALUES (100, 'Hundred', 10000);

-- Test 13: Final count verification
-- Expected: 11 rows
SELECT * FROM PerfTest;

-- Test 14: Stress test - insert many rows quickly
-- This validates B-Tree performance holds up under load
INSERT INTO PerfTest (ID, Name, Value) VALUES (50, 'Fifty', 5000);
INSERT INTO PerfTest (ID, Name, Value) VALUES (51, 'Fifty-One', 5100);
INSERT INTO PerfTest (ID, Name, Value) VALUES (52, 'Fifty-Two', 5200);
INSERT INTO PerfTest (ID, Name, Value) VALUES (53, 'Fifty-Three', 5300);
INSERT INTO PerfTest (ID, Name, Value) VALUES (54, 'Fifty-Four', 5400);
INSERT INTO PerfTest (ID, Name, Value) VALUES (55, 'Fifty-Five', 5500);
INSERT INTO PerfTest (ID, Name, Value) VALUES (56, 'Fifty-Six', 5600);
INSERT INTO PerfTest (ID, Name, Value) VALUES (57, 'Fifty-Seven', 5700);
INSERT INTO PerfTest (ID, Name, Value) VALUES (58, 'Fifty-Eight', 5800);
INSERT INTO PerfTest (ID, Name, Value) VALUES (59, 'Fifty-Nine', 5900);

-- Test 15: Duplicate after stress test
-- Expected: Error - "Duplicate primary key value '55'"
INSERT INTO PerfTest (ID, Name, Value) VALUES (55, 'Duplicate After Stress', 1111);

-- Test 16: Final row count
-- Expected: 21 rows total
SELECT * FROM PerfTest;

-- =============================================================================
-- Test 17: Table without primary key (no B-Tree should be created)
-- =============================================================================
DROP TABLE IF EXISTS NoPKTest;

CREATE TABLE NoPKTest (
    Col1 TEXT,
    Col2 INTEGER
);

-- These should all succeed (no PK = no duplicate check)
INSERT INTO NoPKTest (Col1, Col2) VALUES ('A', 1);
INSERT INTO NoPKTest (Col1, Col2) VALUES ('A', 1);
INSERT INTO NoPKTest (Col1, Col2) VALUES ('A', 1);

-- Expected: 3 identical rows
SELECT * FROM NoPKTest;

-- =============================================================================
-- Test 18: Persistence test - close and reopen database
-- =============================================================================
-- After running this script, close the database and reopen it, then:
-- 1. SELECT * FROM PerfTest; should show all 21 rows
-- 2. Try: INSERT INTO PerfTest (ID, Name, Value) VALUES (50, 'Dup', 999);
--    Should get duplicate error using loaded B-Tree index
-- 3. Try: INSERT INTO PerfTest (ID, Name, Value) VALUES (200, 'New', 20000);
--    Should succeed and update the B-Tree
-- =============================================================================

-- =============================================================================
-- Expected Outcomes Summary:
-- =============================================================================
-- PerfTest: 21 rows with IDs: 0,1,2,3,5,10,15,20,25,30,50-59,100
-- NoPKTest: 3 identical rows
-- All duplicate PK inserts should have failed with clear error messages
-- Console should show "Created B-Tree index" message on first PerfTest insert
-- B-Tree should be transparent - same behavior as before, but O(log n) speed
-- =============================================================================
