-- ========================================
-- B-Tree Index Test Suite
-- ========================================
-- Tests the B-Tree index implementation
-- This will be used internally by the database engine
-- for primary key and secondary index management
--
-- Note: This file documents expected B-Tree behavior
-- Actual B-Tree operations happen behind the scenes
-- ========================================

-- ========================================
-- Test Setup: Create table with primary key
-- ========================================

DROP TABLE IF EXISTS IndexTest;

CREATE TABLE IndexTest (
    Id INT PRIMARY KEY,
    Name VARCHAR(50),
    Value INT
);

-- ========================================
-- Test 1: Insert 100 rows (tests B-Tree insert)
-- Behind the scenes: Each INSERT uses B-Tree to check duplicate PK
-- ========================================

-- Insert rows 1-100
INSERT INTO IndexTest VALUES (1, 'Record_001', 100);
INSERT INTO IndexTest VALUES (2, 'Record_002', 200);
INSERT INTO IndexTest VALUES (3, 'Record_003', 300);
INSERT INTO IndexTest VALUES (4, 'Record_004', 400);
INSERT INTO IndexTest VALUES (5, 'Record_005', 500);
INSERT INTO IndexTest VALUES (10, 'Record_010', 1000);
INSERT INTO IndexTest VALUES (15, 'Record_015', 1500);
INSERT INTO IndexTest VALUES (20, 'Record_020', 2000);
INSERT INTO IndexTest VALUES (25, 'Record_025', 2500);
INSERT INTO IndexTest VALUES (30, 'Record_030', 3000);
INSERT INTO IndexTest VALUES (35, 'Record_035', 3500);
INSERT INTO IndexTest VALUES (40, 'Record_040', 4000);
INSERT INTO IndexTest VALUES (45, 'Record_045', 4500);
INSERT INTO IndexTest VALUES (50, 'Record_050', 5000);
INSERT INTO IndexTest VALUES (55, 'Record_055', 5500);
INSERT INTO IndexTest VALUES (60, 'Record_060', 6000);
INSERT INTO IndexTest VALUES (65, 'Record_065', 6500);
INSERT INTO IndexTest VALUES (70, 'Record_070', 7000);
INSERT INTO IndexTest VALUES (75, 'Record_075', 7500);
INSERT INTO IndexTest VALUES (80, 'Record_080', 8000);
INSERT INTO IndexTest VALUES (85, 'Record_085', 8500);
INSERT INTO IndexTest VALUES (90, 'Record_090', 9000);
INSERT INTO IndexTest VALUES (95, 'Record_095', 9500);
INSERT INTO IndexTest VALUES (100, 'Record_100', 10000);

-- Expected: All inserts succeed
-- Behind the scenes: B-Tree maintains balanced structure

-- ========================================
-- Test 2: Query all rows (tests B-Tree search)
-- ========================================

SELECT * FROM IndexTest ORDER BY Id;

-- Expected: 24 rows in order
-- Behind the scenes: B-Tree provides O(log n) lookups

-- ========================================
-- Test 3: Duplicate primary key (tests B-Tree unique constraint)
-- ========================================

INSERT INTO IndexTest VALUES (50, 'Duplicate', 999);

-- Expected: Error - duplicate primary key
-- Behind the scenes: B-Tree Search finds existing key

-- ========================================
-- Test 4: Query specific row (tests B-Tree point lookup)
-- ========================================

SELECT * FROM IndexTest WHERE Id = 50;

-- Expected: 1 row (Id=50, Name='Record_050', Value=5000)
-- Behind the scenes: O(log n) B-Tree search instead of O(n) scan

-- ========================================
-- Test 5: Insert in reverse order (tests B-Tree rebalancing)
-- ========================================

DROP TABLE IF EXISTS IndexTest2;

CREATE TABLE IndexTest2 (
    Id INT PRIMARY KEY,
    Data VARCHAR(20)
);

-- Insert in descending order
INSERT INTO IndexTest2 VALUES (100, 'Z_100');
INSERT INTO IndexTest2 VALUES (90, 'Z_090');
INSERT INTO IndexTest2 VALUES (80, 'Z_080');
INSERT INTO IndexTest2 VALUES (70, 'Z_070');
INSERT INTO IndexTest2 VALUES (60, 'Z_060');
INSERT INTO IndexTest2 VALUES (50, 'Z_050');
INSERT INTO IndexTest2 VALUES (40, 'Z_040');
INSERT INTO IndexTest2 VALUES (30, 'Z_030');
INSERT INTO IndexTest2 VALUES (20, 'Z_020');
INSERT INTO IndexTest2 VALUES (10, 'Z_010');

SELECT * FROM IndexTest2 ORDER BY Id;

-- Expected: 10 rows in ascending order (10, 20, ... 100)
-- Behind the scenes: B-Tree remains balanced despite reverse insertion

-- ========================================
-- Test 6: Update row (tests B-Tree with UPDATE)
-- ========================================

UPDATE IndexTest SET Value = 9999 WHERE Id = 50;

SELECT * FROM IndexTest WHERE Id = 50;

-- Expected: Id=50, Name='Record_050', Value=9999
-- Behind the scenes: B-Tree used to find row quickly

-- ========================================
-- Test 7: Delete row (tests B-Tree with DELETE)
-- ========================================

DELETE FROM IndexTest WHERE Id = 50;

SELECT * FROM IndexTest WHERE Id = 50;

-- Expected: 0 rows
-- Behind the scenes: B-Tree entry removed (if DELETE removes from index)

-- ========================================
-- Performance Expectations
-- ========================================
-- With B-Tree (ORDER=32):
--   100 keys:     Height = 1 (root only)
--   1,000 keys:   Height = 2
--   10,000 keys:  Height = 3
--   100,000 keys: Height = 4
--
-- Search time: O(log n) = ~3-4 comparisons for 10,000 rows
-- Insert time: O(log n) = ~3-4 comparisons + potential split
-- vs. Linear scan: O(n) = 5,000 comparisons average
--
-- Performance improvement: ~1000x for large tables!
-- ========================================

-- ========================================
-- END OF B-TREE TESTS
-- ========================================
