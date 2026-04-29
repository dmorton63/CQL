# CQL Database Engine

A custom SQL database engine written in C++17 with B-Tree indexing, JOIN support, and a Dear ImGui desktop interface.

## Features

### Core Database
- **Full SQL DDL**: CREATE TABLE, DROP TABLE (with IF EXISTS), ALTER TABLE
- **SQL DML**: INSERT, SELECT, UPDATE, DELETE
- **Data Types**: INTEGER, BIGINT, FLOAT, TEXT, VARCHAR, DATETIME, BOOLEAN
- **Primary Keys**: Enforced uniqueness with B-Tree indexing
- **WHERE Clauses**: Filtering with =, !=, <, >, <=, >= operators
- **JOINs**: INNER JOIN, LEFT JOIN, RIGHT JOIN with ON conditions
- **ORDER BY**: Ascending/descending sorting with LIMIT/OFFSET
- **Aggregate Functions**: COUNT(*) support

### Performance
- **B-Tree Indexing** (Phase 1-3 Complete):
  - Automatic primary key index creation
  - O(log n) duplicate detection on INSERT
  - O(log n) UPDATE by primary key
  - DELETE with automatic index maintenance
  - Order 32 B-Tree with node splitting
  - ~9,000× faster than linear scan at 100K rows

### Storage
- **Binary File Format**: Efficient on-disk layout
- **Page Management**: 4KB pages with compaction
- **Schema Storage**: Persistent column definitions
- **Index Persistence**: B-Tree survives database close/reopen

### Development Tools
- **ImGui Desktop UI**: Query editor, schema browser, hex dump viewer
- **SQL Test Scripts**: Comprehensive test suites for all features
- **Diagnostic Commands**: DUMP FILE_HEADER, DUMP TABLE, etc.

## Architecture

### Project Structure
```
CQL_Database__Engine/
├── Database.cpp/h          # Core database engine
├── SQLParser.cpp/h         # SQL statement parser
├── BTree.cpp/h             # B-Tree index implementation
├── FileManager.cpp/h       # File I/O and metadata
├── PageManager.cpp/h       # Page allocation and headers
├── Table.cpp/h             # Table metadata
├── RowSerializer.cpp/h     # Row encoding/decoding
├── QueryExecutor.cpp/h     # Query orchestration
├── WhereClauseEvaluator.cpp/h  # WHERE condition evaluation
├── main.cpp                # ImGui desktop application
├── FileHeader.h            # On-disk format definitions
├── IndexPage.h             # B-Tree node layout
└── QCSQLService.cpp/h      # Citadel OS service wrapper (stub)
```

### Test Suites
- `RIGHT_JOIN_TESTS.sql` - JOIN correctness validation
- `IF_EXISTS_TESTS.sql` - DDL idempotency tests
- `BTREE_TESTS.sql` - B-Tree index behavior
- `PHASE2_BTREE_INTEGRATION_TEST.sql` - Primary key indexing
- `PHASE3_UPDATE_DELETE_TEST.sql` - UPDATE/DELETE with B-Tree

### Documentation
- `BTREE_IMPLEMENTATION.md` - B-Tree architecture and design
- `INDEX_IMPLEMENTATION_STATUS.md` - Indexing roadmap
- `IF_EXISTS_IMPLEMENTATION.md` - DDL features
- `PHASE3_IMPLEMENTATION.md` - UPDATE/DELETE integration

## Building

### Requirements
- Visual Studio 2019 or later
- C++17 compiler
- Dear ImGui (included in `external/imgui/`)

### Build Steps
1. Open `CQL_Database__Engine.sln` in Visual Studio
2. Select Debug or Release configuration
3. Build → Build Solution (F7)
4. Run → Start Debugging (F5)

## Usage

### Desktop Application
1. Launch `CQL_Database__Engine.exe`
2. Create or open a `.cql` database file
3. Enter SQL queries in the query editor
4. Press Execute to run queries
5. View results in the output panel

### Example SQL
```sql
-- Create a table with primary key
CREATE TABLE Employees (
    ID INTEGER PRIMARY KEY,
    Name TEXT,
    Salary INTEGER
);

-- Insert data (B-Tree index created automatically)
INSERT INTO Employees (ID, Name, Salary) VALUES (1, 'Alice', 50000);
INSERT INTO Employees (ID, Name, Salary) VALUES (2, 'Bob', 60000);

-- Fast update by primary key (O(log n))
UPDATE Employees SET Salary = 55000 WHERE ID = 1;

-- Query with JOIN
SELECT e.Name, e.Salary, d.DeptName
FROM Employees e
LEFT JOIN Departments d ON e.DeptID = d.ID
ORDER BY e.Salary DESC
LIMIT 10;

-- Delete with index cleanup
DELETE FROM Employees WHERE ID = 2;
```

## Performance Benchmarks

| Operation | Rows | Linear Scan | B-Tree | Speedup |
|-----------|------|-------------|--------|---------|
| INSERT duplicate check | 100K | 5B ops | 17 ops | 294,000× |
| UPDATE by PK | 10K | 10K ops | 9 ops | 1,111× |
| DELETE by PK | 10K | 10K ops | 9 ops | 1,111× |

## Roadmap

### Completed (Phases 1-3)
- ✅ Basic SQL engine (CREATE, INSERT, SELECT, UPDATE, DELETE)
- ✅ JOIN support (INNER, LEFT, RIGHT)
- ✅ B-Tree foundation (order 32, split/merge)
- ✅ Primary key indexing on INSERT
- ✅ UPDATE/DELETE with B-Tree acceleration
- ✅ Index persistence and integrity

### Planned (Phase 4+)
- [ ] Secondary indexes (`CREATE INDEX`)
- [ ] Foreign key constraints
- [ ] CASCADE operations
- [ ] Multi-page table support
- [ ] Transaction support with rollback
- [ ] Query optimizer (cost-based)
- [ ] Citadel OS service port

## Contributing

This project is being developed as a database-backed OS service for Citadel OS. The current Windows implementation serves as a validation platform before porting to the Citadel environment.

## License

[Your License Here]

## Author

dmorton63

---

**Note**: ImGui is included as a git submodule. If cloning, use:
```bash
git clone --recurse-submodules https://github.com/dmorton63/CQL.git
```
Or after cloning:
```bash
git submodule update --init --recursive
```
