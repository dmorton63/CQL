# IF EXISTS Implementation for CQL Database

**Date:** April 29, 2026  
**Feature:** DROP TABLE IF EXISTS support  
**Status:** ✅ IMPLEMENTED

---

## Overview

Implemented `DROP TABLE IF EXISTS` syntax to allow idempotent SQL scripts that can run multiple times without errors.

This is a critical feature for production SQL work, allowing scripts to:
- Drop and recreate tables cleanly
- Run repeatedly without manual cleanup
- Match SQL Server / PostgreSQL / MySQL behavior

---

## Syntax

```sql
DROP TABLE IF EXISTS TableName;
```

### Behavior:
- **Table exists:** Drops the table successfully
- **Table doesn't exist:** Returns success with message indicating table doesn't exist (no error)
- **Without IF EXISTS:** Original behavior - returns error if table not found

---

## Implementation Details

### Files Modified:

#### 1. **SQLParser.h**
Added `ifExists` flag to `DropTableCommand` struct:
```cpp
struct DropTableCommand {
    bool valid = false;
    std::string errorMessage;
    std::string tableName;
    bool ifExists = false;  // Support for DROP TABLE IF EXISTS
};
```

#### 2. **SQLParser.cpp** - `ParseDropTable()`
Enhanced parser to detect `IF EXISTS` clause (case-insensitive):
- Searches for "IF EXISTS" after "TABLE" keyword
- Sets `ifExists = true` when detected
- Validates syntax ("IF" must be followed by "EXISTS")
- Supports mixed case: `IF EXISTS`, `if exists`, `If Exists`, etc.

**Parsing logic:**
```cpp
// After "TABLE", look for "IF EXISTS"
if (remainingUpper.find("IF") == 0) {
    // Skip "IF", then look for "EXISTS"
    if (remainingUpper.find("EXISTS") == 0) {
        ifExists = true;
        // Continue parsing table name
    }
}
```

#### 3. **Database.cpp** - `ParseDropTable()`
Updated to handle `ifExists` flag gracefully:
```cpp
bool success = DropTable(cmd.tableName);

if (success) {
    return "Success: Table '" + cmd.tableName + "' dropped";
} else {
    // If IF EXISTS was specified and table doesn't exist, treat as success
    if (cmd.ifExists) {
        return "Success: Table '" + cmd.tableName + "' does not exist (IF EXISTS)";
    } else {
        return "Error: Failed to drop table (check console for details)";
    }
}
```

---

## Testing

### Test Case 1: Drop Existing Table with IF EXISTS
```sql
CREATE TABLE Test (id INT PRIMARY KEY);
DROP TABLE IF EXISTS Test;
```
**Result:** ✅ Success: Table 'Test' dropped

### Test Case 2: Drop Non-Existent Table with IF EXISTS
```sql
DROP TABLE IF EXISTS NonExistent;
```
**Result:** ✅ Success: Table 'NonExistent' does not exist (IF EXISTS)

### Test Case 3: Drop Non-Existent Table without IF EXISTS
```sql
DROP TABLE NonExistent;
```
**Result:** ❌ Error: Failed to drop table (check console for details)

### Test Case 4: Idempotent Script
```sql
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Departments;

CREATE TABLE Departments (...);
CREATE TABLE Employees (...);
```
**Result:** ✅ Works on first run AND subsequent runs

---

## Benefits

### ✅ **Script Reusability**
Test scripts and setup scripts can now run multiple times without manual cleanup.

### ✅ **SQL Standard Compliance**
Matches behavior of:
- SQL Server: `DROP TABLE IF EXISTS`
- PostgreSQL: `DROP TABLE IF EXISTS`
- MySQL: `DROP TABLE IF EXISTS`
- SQLite: `DROP TABLE IF EXISTS`

### ✅ **Production Readiness**
Essential feature for deployment scripts, migrations, and automated testing.

### ✅ **No Breaking Changes**
Backward compatible - existing `DROP TABLE` statements work exactly as before.

---

## Usage in CQL Database

### Before (Required manual cleanup):
```sql
-- Would fail on first run
DROP TABLE Employees;
DROP TABLE Departments;
```

### After (Idempotent):
```sql
-- Works every time
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Departments;
```

---

## Future Enhancements

### Phase 2: CREATE TABLE IF NOT EXISTS
```sql
CREATE TABLE IF NOT EXISTS TableName (...);
```
Prevents errors when creating tables that might already exist.

### Phase 3: Conditional Execution
```sql
IF EXISTS (SELECT * FROM TableName WHERE condition)
BEGIN
    -- Execute statements
END
```
Full SQL Server-style conditional logic.

### Phase 4: Additional IF [NOT] EXISTS Support
- `DROP INDEX IF EXISTS`
- `ALTER TABLE ... DROP COLUMN IF EXISTS`
- `CREATE INDEX IF NOT EXISTS`

---

## Related Files
- `SQLParser.h` - Command structure with `ifExists` flag
- `SQLParser.cpp` - Parser implementation
- `Database.cpp` - Execution logic
- `RIGHT_JOIN_TESTS.sql` - Updated to use IF EXISTS
- `IF_EXISTS_IMPLEMENTATION.md` - This documentation

---

## Build Status
✅ Compiles successfully  
✅ No breaking changes  
✅ Backward compatible  
✅ Ready for production use
