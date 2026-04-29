# JOIN Test Results - Session Log

## Test Environment
- **Date**: [Fill in]
- **CQL Engine Version**: Standalone Windows with ImGui
- **Database**: join_test.cqldb
- **Platform**: Windows 10/11, Visual Studio 2026

---

## Test Execution Checklist

### ✅ SECTION 1: Database Setup
- [ ] CREATE TABLE Users (10 columns)
- [ ] INSERT 10 users (IDs 1-10)
- [ ] CREATE TABLE Orders (4 columns)
- [ ] INSERT 8 orders (user IDs: 1,1,2,2,3,5,10,10)
- [ ] Verify: `SELECT * FROM Users` (10 rows)
- [ ] Verify: `SELECT * FROM Orders` (8 rows)

**Expected Results**:
- Users table: 10 rows (Alice, Bob, Charlie, Diana, Eve, Frank, Grace, Henry, Iris, Jack)
- Orders table: 8 rows (some users have multiple orders, some have none)

---

### 🧪 SECTION 2: Basic INNER JOIN Tests

#### Test 1: Basic INNER JOIN (all columns)
```sql
SELECT * FROM Users INNER JOIN Orders ON Users.Id = Orders.UserId;
```
- **Expected**: 8 rows (one per order, with merged user+order data)
- **Status**: [ ] PASS / [ ] FAIL
- **Notes**: 

---

#### Test 2: INNER JOIN with specific columns
```sql
SELECT Users.FirstName, Users.LastName, Orders.Product, Orders.Amount
FROM Users INNER JOIN Orders ON Users.Id = Orders.UserId;
```
- **Expected**: 8 rows (Alice/Widget, Alice/Gadget, Bob/Tool, Bob/Device, Charlie/Component, Eve/Module, Jack/System, Jack/Platform)
- **Status**: [ ] PASS / [ ] FAIL
- **Notes**: 

---

#### Test 3: Simple JOIN syntax (defaults to INNER)
```sql
SELECT Users.FirstName, Orders.Product
FROM Users JOIN Orders ON Users.Id = Orders.UserId;
```
- **Expected**: 8 rows (same as Test 2, but only 2 columns)
- **Status**: [ ] PASS / [ ] FAIL
- **Notes**: 

---

### 🧪 SECTION 3: INNER JOIN with Filters

#### Test 4: INNER JOIN with WHERE clause
```sql
SELECT Users.FirstName, Orders.Product, Orders.Amount
FROM Users INNER JOIN Orders ON Users.Id = Orders.UserId
WHERE Orders.Amount > 20;
```
- **Expected**: 4 rows (Bob/Device/29.99, Eve/Module/45.00, Jack/System/199.99, Jack/Platform/299.99)
- **Status**: [ ] PASS / [ ] FAIL
- **Notes**: 

---

#### Test 5: INNER JOIN with ORDER BY
```sql
SELECT Users.FirstName, Orders.Product, Orders.Amount
FROM Users INNER JOIN Orders ON Users.Id = Orders.UserId
ORDER BY Orders.Amount DESC;
```
- **Expected**: 8 rows ordered by amount descending (Platform/299.99 first, Component/7.50 last)
- **Status**: [ ] PASS / [ ] FAIL
- **Notes**: 

---

#### Test 6: INNER JOIN with LIMIT
```sql
SELECT Users.FirstName, Orders.Product, Orders.Amount
FROM Users INNER JOIN Orders ON Users.Id = Orders.UserId
ORDER BY Orders.Amount DESC
LIMIT 5;
```
- **Expected**: 5 rows (top 5 by amount: Platform, System, Module, Device, Gadget)
- **Status**: [ ] PASS / [ ] FAIL
- **Notes**: 

---

### 🧪 SECTION 4: LEFT JOIN Tests

#### Test 7: Basic LEFT JOIN (shows all users, NULL for users without orders)
```sql
SELECT Users.FirstName, Users.LastName, Orders.Product, Orders.Amount
FROM Users LEFT JOIN Orders ON Users.Id = Orders.UserId;
```
- **Expected**: More than 8 rows (includes users without orders: Diana, Frank, Grace, Henry, Iris)
- **Status**: [ ] PASS / [ ] FAIL
- **Notes**: 

---

#### Test 8: LEFT JOIN with ORDER BY user name
```sql
SELECT Users.FirstName, Users.LastName, Orders.Product, Orders.Amount
FROM Users LEFT JOIN Orders ON Users.Id = Orders.UserId
ORDER BY Users.LastName ASC;
```
- **Expected**: Same as Test 7, sorted alphabetically by LastName
- **Status**: [ ] PASS / [ ] FAIL
- **Notes**: 

---

### 🧪 SECTION 5: Table Aliases

#### Test 9: INNER JOIN with aliases
```sql
SELECT u.FirstName, u.LastName, o.Product, o.Amount
FROM Users AS u INNER JOIN Orders AS o ON u.Id = o.UserId;
```
- **Expected**: 8 rows (same as Test 2)
- **Status**: [ ] PASS / [ ] FAIL
- **Notes**: 

---

#### Test 10: LEFT JOIN with aliases and WHERE
```sql
SELECT u.FirstName, u.Age, o.Product, o.Amount
FROM Users AS u LEFT JOIN Orders AS o ON u.Id = o.UserId
WHERE u.Age > 25;
```
- **Expected**: Subset of users older than 25 (Alice/28, Bob/35, Diana/31, Eve/27, Frank/42, Henry/38, Jack/33)
- **Status**: [ ] PASS / [ ] FAIL
- **Notes**: 

---

#### Test 11: Aliases with WHERE, ORDER BY, and LIMIT
```sql
SELECT u.FirstName, u.Email, o.Product, o.Amount
FROM Users AS u INNER JOIN Orders AS o ON u.Id = o.UserId
WHERE o.Amount > 15
ORDER BY o.Amount DESC
LIMIT 10;
```
- **Expected**: Orders over $15, sorted by amount descending, max 10 rows
- **Status**: [ ] PASS / [ ] FAIL
- **Notes**: 

---

### 🧪 SECTION 6: Pagination

#### Test 12: JOIN with OFFSET for pagination
```sql
SELECT Users.FirstName, Orders.Product, Orders.Amount
FROM Users INNER JOIN Orders ON Users.Id = Orders.UserId
ORDER BY Orders.Amount ASC
LIMIT 3 OFFSET 2;
```
- **Expected**: 3 rows starting from 3rd result (skips first 2 cheapest orders)
- **Status**: [ ] PASS / [ ] FAIL
- **Notes**: 

---

### 🧪 SECTION 7: Complex Queries

#### Test 13: Multiple conditions (AND operator)
```sql
SELECT u.FirstName, u.LastName, u.Age, o.Product, o.Amount
FROM Users AS u INNER JOIN Orders AS o ON u.Id = o.UserId
WHERE u.Age < 30 AND o.Amount > 10
ORDER BY o.Amount DESC
LIMIT 5;
```
- **Expected**: ⚠️ **KNOWN ISSUE** - Complex AND conditions not yet implemented
- **Status**: [ ] PASS / [ ] FAIL (expected FAIL)
- **Notes**: This is test 13/15 mentioned in JOINS_IMPLEMENTATION_COMPLETE.md as "future enhancement"

---

### 🧪 SECTION 8: Edge Cases

#### Test 14: User with multiple orders
```sql
SELECT u.FirstName, o.Product, o.Amount
FROM Users AS u INNER JOIN Orders AS o ON u.Id = o.UserId
WHERE u.Id = 1;
```
- **Expected**: 2 rows (Alice has Widget and Gadget)
- **Status**: [ ] PASS / [ ] FAIL
- **Notes**: 

---

#### Test 15: LEFT JOIN showing users WITHOUT orders
```sql
SELECT u.FirstName, u.LastName, o.Product
FROM Users AS u LEFT JOIN Orders AS o ON u.Id = o.UserId
ORDER BY u.Id;
```
- **Expected**: All 10 users, some with NULL products (Diana/4, Frank/6, Grace/7, Henry/8, Iris/9 have no orders)
- **Status**: [ ] PASS / [ ] FAIL
- **Notes**: 

---

## Summary Statistics

- **Tests Run**: ___ / 15
- **Tests Passed**: ___ / 15
- **Tests Failed**: ___ / 15
- **Pass Rate**: ___%

### Known Issues
1. Test 13: Complex AND conditions not implemented (documented in JOINS_IMPLEMENTATION_COMPLETE.md)
2. Other issues: [Document any additional failures]

### Performance Notes
- Average query time: ___ms
- Slowest query: Test ___ (___ms)
- Memory usage: ___MB

---

## Next Steps
- [ ] Fix complex AND/OR WHERE clause support (Test 13)
- [ ] Add RIGHT JOIN tests
- [ ] Add FULL OUTER JOIN tests
- [ ] Add multi-table joins (3+ tables)
- [ ] Add self-joins
- [ ] Add aggregate functions with JOINs (COUNT, SUM, AVG)
- [ ] Add GROUP BY with JOINs
