# RIGHT JOIN Test Suite Documentation Corrections

**Date:** April 29, 2026  
**Issue:** Expected results in comments didn't match actual query output

## Summary of Corrections Made

All test expectations have been updated to reflect actual query behavior. The main issue was that **Test 8 adds Eve Evans** (salary: 72000) to the database, which affects all subsequent test results.

---

## Detailed Changes

### ✅ Test 1: Basic RIGHT JOIN
**Before:** Expected 5 rows (incorrectly mentioned Eve)  
**After:** Expected 4 rows (Eve added later in Test 8)  
**Reason:** Eve doesn't exist until Test 8

### ✅ Test 2: RIGHT JOIN with specific columns
**Before:** Expected 5 rows  
**After:** Expected 4 rows  
**Reason:** Eve doesn't exist until Test 8

### ✅ Test 3: RIGHT JOIN with table aliases
**Before:** Expected 5 rows (including Eve with NULL department)  
**After:** Expected 4 rows (Eve added later in Test 8)  
**Reason:** Eve doesn't exist until Test 8

### ✅ Test 4: RIGHT JOIN with WHERE clause (`WHERE e.Salary > 70000`)
**Before:** Expected 2 rows (Alice: 75000, Bob: 80000)  
**After:** 
- BEFORE Test 8: 2 rows (Alice, Bob)
- AFTER Test 8: 3 rows (Alice, Bob, Eve)  
**Reason:** Eve (72000) also matches the WHERE condition

### ✅ Test 5: RIGHT JOIN with ORDER BY
**Before:** Expected 4 rows (Bob, Alice, Diana, Charlie)  
**After:**
- BEFORE Test 8: 4 rows
- AFTER Test 8: 5 rows (Bob: 80000, Alice: 75000, **Eve: 72000**, Diana: 70000, Charlie: 65000)  
**Reason:** Eve's salary (72000) places her between Alice and Diana

### ✅ Test 6: RIGHT JOIN with LIMIT 3
**Before:** Expected (Bob 80000, Alice 75000, Diana 70000)  
**After:**
- BEFORE Test 8: 3 rows (Bob, Alice, Diana)
- AFTER Test 8: 3 rows (Bob, Alice, **Eve**)  
**Reason:** Eve's salary (72000) is higher than Diana's (70000), so LIMIT 3 excludes Diana

### ✅ Test 7: LEFT vs RIGHT JOIN comparison
**Before:** "Both should show 5 departments"  
**After:** "Both should show 6 rows (5 departments total)"  
**Reason:** Engineering department has 2 employees (Alice and Bob), so it appears twice in results

### ✅ Test 9: Complex query (`WHERE e.Salary >= 70000`)
**Before:** Expected 3 rows (Diana, Eve, Alice) or (Eve, Alice, Bob) depending on filter  
**After:** Expected 4 rows (Bob: 80000, Alice: 75000, Eve: 72000, Diana: 70000)  
**Reason:** All 4 employees match `Salary >= 70000` - Bob(80k), Alice(75k), Eve(72k), Diana(70k)

---

## Test Execution Order Impact

The test file is designed to run **sequentially**, and Test 8 permanently modifies the database state:

1. **Tests 1-7:** Run with 4 employees (Alice, Bob, Charlie, Diana)
2. **Test 8:** Adds Eve Evans (EmpId: 105, DeptId: 99, Salary: 72000)
3. **Tests 9-10:** Run with 5 employees (including Eve with NULL department)

If you run the file multiple times, Eve will already exist from the previous run, causing:
- Test 8's INSERT to fail (duplicate primary key)
- Tests 1-7 to return 5 rows instead of 4

To get consistent results, **drop and recreate tables** before each full test run.

---

## Validation Status

✅ All test expectations now match actual query output  
✅ Documentation clearly indicates BEFORE/AFTER Test 8 behavior  
✅ Comments explain why row counts change (Eve's addition and salary ranking)  
✅ Test 7 correctly notes 6 rows (not 5 departments) due to Engineering having 2 employees

---

## Related Files
- `RIGHT_JOIN_TESTS.sql` - Corrected test suite
- `RIGHT_JOIN_DOCUMENTATION.md` - Implementation guide
- `RIGHT_JOIN_CORRECTION.md` - Earlier orphaned record correction
- `JOINS_IMPLEMENTATION_COMPLETE.md` - Overall JOIN feature status
