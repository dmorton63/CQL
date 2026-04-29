# Citadel Port - Next Steps and Implementation Plan

## Overview
This document outlines the remaining work to port the Windows CQL Database Engine to Citadel OS as a fully-functional QCSQLService.

**Current Status**: Service layer stubbed, protocol defined, PAL layer complete. Ready to begin core engine porting.

---

## Phase 1: Core Engine Porting (Estimated: 2 weeks)

### Task 1.1: Replace STL Containers

#### std::string Replacement
**Files to modify**: All `.cpp/.h` files using std::string

**Option A: Fixed Character Arrays** (simpler, recommended for Phase 1)
```cpp
// Before (Windows)
std::string tableName;
std::string query = "SELECT * FROM Users";

// After (Citadel)
char tableName[64];
char query[4096];
```

**Option B: Citadel String Class** (if available)
```cpp
// Check if Citadel has QC::String or similar
#include "QCString.h"
QC::String tableName;
QC::String query;
```

**Work Required**:
- Replace `std::string` with `char[]` in all structures
- Replace `.c_str()` calls with direct char* access
- Replace `.length()` with `pstrlen()`
- Replace `.substr()` with manual char* manipulation
- Replace `.find()` with manual searching or Citadel utility
- Replace string concatenation (`+`) with `pstrcpy()`/`pstrcat()`

**Files Affected** (priority order):
1. `SQLParser.h/.cpp` (60+ string usages)
2. `Database.h/.cpp` (40+ string usages)
3. `WhereClauseEvaluator.cpp` (20+ string usages)
4. `Table.h/.cpp` (15+ string usages)
5. `FileManager.cpp` (10+ string usages)

#### std::vector Replacement

**Option A: Fixed Arrays** (simpler for Phase 1)
```cpp
// Before (Windows)
std::vector<std::string> columnNames;
std::vector<CQL::Value> row;

// After (Citadel)
static constexpr QC::usize MaxColumns = 32;
char columnNames[MaxColumns][64];
QC::usize columnCount;
CQL::Value row[MaxColumns];
QC::usize rowSize;
```

**Option B: Citadel Dynamic Array** (if available)
```cpp
// Check if Citadel has QC::Array or similar
#include "QCArray.h"
QC::Array<char[64]> columnNames;
QC::Array<CQL::Value> row;
```

**Work Required**:
- Replace `std::vector<T>` with `T[MaxSize]` + size counter
- Replace `.push_back()` with manual index increment
- Replace `.size()` with size counter variable
- Replace `.empty()` with `size == 0`
- Replace `.clear()` with `size = 0`
- Replace range-based for loops with index-based loops

**Files Affected**:
1. `Database.cpp` (vector<Value>, vector<string>)
2. `SQLParser.cpp` (vector<WhereCondition>)
3. `WhereClauseEvaluator.cpp` (vector<Value>)
4. `PageManager.cpp` (vector<PageHeader>)

#### std::map Replacement

**Option A: Linear Search** (simplest for small datasets)
```cpp
// Before (Windows)
std::map<int, std::vector<char>> resultBuffers;

// After (Citadel)
struct ResultBuffer {
    int key;
    char buffer[8192];
    QC::usize bufferSize;
    bool active;
};
static constexpr QC::usize MaxBuffers = 64;
ResultBuffer resultBuffers[MaxBuffers];
```

**Option B: Citadel Hash Table** (if available)
```cpp
// Check if Citadel has QC::HashMap or similar
#include "QCHashMap.h"
QC::HashMap<int, ResultBuffer> resultBuffers;
```

**Work Required**:
- Replace `std::map<K, V>` with array of structs + linear search
- Replace `.find()` with manual loop
- Replace `.insert()` with finding empty slot
- Replace `.erase()` with marking slot inactive

**Files Affected**:
1. `main.cpp` (resultBuffers map - only used in UI, may not need porting)
2. Any other maps discovered during porting

---

### Task 1.2: File I/O Replacement

**Files to modify**: `FileManager.cpp`, `Database.cpp`

**Replace std::ifstream/ofstream**:
```cpp
// Before (Windows)
std::ifstream file(path, std::ios::binary);
file.seekg(offset);
file.read(buffer, size);

// After (Citadel)
QC::i32 fd = popen(path, P_READ | P_BINARY);
if (fd < 0) return ERROR;
pseek(fd, offset, P_SEEK_SET);
pread(fd, buffer, size);
pclose(fd);
```

**Work Required**:
- Replace all `std::ifstream` with Citadel file handle
- Replace all `std::ofstream` with Citadel file handle
- Replace `.read()` with `pread()`
- Replace `.write()` with `pwrite()`
- Replace `.seekg()` with `pseek()`
- Replace `.tellg()` with `ptell()`
- Add error checking (Windows streams auto-fail, Citadel returns errors)

**Files Affected**:
1. `FileManager.cpp` (CreateFile, OpenFile, CloseFile methods)
2. `Database.cpp` (any direct file access)
3. `PageManager.cpp` (if it does file I/O)

---

### Task 1.3: Memory Operations

**Files to modify**: All files using `new`, `delete`, `malloc`, `free`

**Replace dynamic allocations**:
```cpp
// Before (Windows)
Table* table = new Table();
delete table;

// After (Citadel)
Table* table = (Table*)palloc(sizeof(Table));
pfree(table);
```

**Work Required**:
- Replace `new` with `palloc()`
- Replace `delete` with `pfree()`
- Replace `malloc()` with `palloc()`
- Replace `free()` with `pfree()`
- Add null checks (palloc can fail)

**Files Affected**:
1. `Database.cpp` (dynamic Table* allocations)
2. `PageManager.cpp` (page buffer allocations)
3. Any other files with dynamic memory

---

### Task 1.4: Create Citadel-Specific Files

**Create these new files** (port from Windows versions):

#### QCSQLParser.h/cpp
Port from `SQLParser.h/cpp`:
- Replace `std::string` with `char[]`
- Replace `std::vector` with fixed arrays
- Use Citadel types (`QC::u32`, `QC::i32`, `QC::usize`)
- Keep all parsing logic identical

#### QCSQLDatabase.h/cpp
Port from `Database.h/cpp`:
- Replace STL containers
- Use `QCQL::Engine` for storage (instead of FileManager directly)
- Keep all query execution logic identical (JOINs, WHERE, ORDER BY)

#### QCSQLEvaluator.h/cpp
Port from `WhereClauseEvaluator.h/cpp`:
- Replace `std::string` with `char[]`
- Replace `std::vector` with fixed arrays
- Keep evaluation logic identical (AND/OR, type-aware comparisons)

**Directory Structure**:
```
Citadel/QCQL/
├── include/
│   ├── QCQLEngine.h              (exists)
│   ├── QCQLTypes.h               (exists)
│   ├── QCSQLParser.h             (new - port from SQLParser.h)
│   ├── QCSQLDatabase.h           (new - port from Database.h)
│   ├── QCSQLEvaluator.h          (new - port from WhereClauseEvaluator.h)
│   ├── QCSQLService.h            (exists - stub complete)
│   └── QCSQLServiceProtocol.h    (exists - complete)
└── src/
    ├── QCQLEngine.cpp            (exists)
    ├── QCSQLParser.cpp           (new - port from SQLParser.cpp)
    ├── QCSQLDatabase.cpp         (new - port from Database.cpp)
    ├── QCSQLEvaluator.cpp        (new - port from WhereClauseEvaluator.cpp)
    └── QCSQLService.cpp          (exists - stub complete)
```

---

## Phase 2: Service Integration (Estimated: 1 week)

### Task 2.1: Wire Up Message Handlers

**File**: `QCSQLService.cpp`

**Complete these stub methods**:

#### HandleCreateDatabase
```cpp
void QCSQLService::HandleCreateDatabase(const CreateDatabaseRequest* req, 
                                        CreateDatabaseResponse* resp) {
    // 1. Validate path
    if (req->path[0] == '\0') {
        resp->success = false;
        copyString(resp->errorMessage, "Empty path", MaxErrorLength);
        return;
    }

    // 2. Allocate database handle
    QC::u32 handle = AllocateDatabaseHandle();
    if (handle == INVALID_HANDLE) {
        resp->success = false;
        copyString(resp->errorMessage, "No available handles", MaxErrorLength);
        return;
    }

    // 3. Create Database object
    databases[handle].sqlDb = (QCSQLDatabase*)palloc(sizeof(QCSQLDatabase));
    if (!databases[handle].sqlDb) {
        FreeDatabaseHandle(handle);
        resp->success = false;
        copyString(resp->errorMessage, "Memory allocation failed", MaxErrorLength);
        return;
    }

    // 4. Call Database::Create()
    bool created = databases[handle].sqlDb->Create(req->path);
    if (!created) {
        pfree(databases[handle].sqlDb);
        FreeDatabaseHandle(handle);
        resp->success = false;
        copyString(resp->errorMessage, "Database creation failed", MaxErrorLength);
        return;
    }

    // 5. Success
    copyString(databases[handle].path, req->path, MaxPathLength);
    resp->success = true;
    resp->handle = handle;
    resp->errorMessage[0] = '\0';
}
```

#### HandleExecuteSQL
```cpp
void QCSQLService::HandleExecuteSQL(const ExecuteSQLRequest* req, 
                                    ExecuteSQLResponse* resp) {
    // 1. Validate handle
    if (!ValidateHandle(req->handle)) {
        resp->success = false;
        copyString(resp->errorMessage, "Invalid handle", MaxErrorLength);
        return;
    }

    // 2. Execute query
    char result[MaxResultLength];
    bool success = databases[req->handle].sqlDb->ExecuteQuery(req->sql, result, MaxResultLength);

    // 3. Copy result
    resp->success = success;
    if (success) {
        copyString(resp->result, result, MaxResultLength);
        resp->errorMessage[0] = '\0';
    } else {
        resp->result[0] = '\0';
        copyString(resp->errorMessage, result, MaxErrorLength);  // Error message in result
    }

    // 4. Update statistics
    totalQueries++;
}
```

**Complete all 7 message handlers similarly**.

---

### Task 2.2: Register with QK::Svc::Registry

**File**: `QCSQLService.cpp`

**Implement Initialize()**:
```cpp
bool QCSQLService::Initialize(const ServiceConfig& cfg) {
    config = cfg;

    // 1. Register service with Citadel
    QK::Svc::ServiceDescriptor desc;
    desc.name = config.serviceName;
    desc.version = config.version;
    desc.handler = &QCSQLService::HandleMessage;
    desc.userData = this;

    bool registered = QK::Svc::Registry::Register(desc);
    if (!registered) {
        LogError("Failed to register QCSQL service");
        return false;
    }

    // 2. Initialize QCQL::Engine (if needed)
    // ...

    running = true;
    LogInfo("QCSQL Service initialized");
    return true;
}
```

**Note**: This requires understanding Citadel's actual `QK::Svc::Registry` API. Check Citadel documentation.

---

### Task 2.3: Message Envelope Integration

**Update HandleMessage()**:
```cpp
void QCSQLService::HandleMessage(QK::Msg::Envelope* env, void* userData) {
    QCSQLService* service = static_cast<QCSQLService*>(userData);

    // 1. Extract message type
    MessageType type = getMessageType(env);

    // 2. Allocate response envelope
    QK::Msg::Envelope* responseEnv = QK::Msg::CreateEnvelope();

    // 3. Route to handler (same switch as before)
    switch (type) {
        case MessageType::CreateDatabase: {
            const CreateDatabaseRequest* req = 
                static_cast<const CreateDatabaseRequest*>(env->data);
            CreateDatabaseResponse resp;
            service->HandleCreateDatabase(req, &resp);

            // Copy response to envelope
            responseEnv->dataSize = sizeof(CreateDatabaseResponse);
            responseEnv->data = palloc(responseEnv->dataSize);
            pmemcpy(responseEnv->data, &resp, responseEnv->dataSize);
            break;
        }
        // ... other cases
    }

    // 4. Send response
    QK::Msg::Send(responseEnv, env->sender);

    // 5. Free request envelope
    QK::Msg::FreeEnvelope(env);
}
```

---

## Phase 3: Testing on Citadel (Estimated: 1 week)

### Task 3.1: Build in Citadel Toolchain

**Create CMakeLists.txt** (or equivalent for Citadel build system):
```cmake
# QCQL/CMakeLists.txt

add_library(QCSQLService
    src/QCSQLParser.cpp
    src/QCSQLDatabase.cpp
    src/QCSQLEvaluator.cpp
    src/QCSQLService.cpp
)

target_include_directories(QCSQLService PUBLIC include)
target_link_libraries(QCSQLService PUBLIC QKServiceRegistry QKMsgBus QCQLEngine)
```

**Compile and fix errors**:
1. Build with Citadel compiler (GCC/Clang for x86_64)
2. Fix any missing headers or type mismatches
3. Verify no undefined symbols

---

### Task 3.2: Unit Tests

**Create test client**:
```cpp
// test/QCSQLServiceTest.cpp

#include "QCSQLService.h"
#include "QCSQLServiceProtocol.h"

int main() {
    // 1. Initialize service
    QCQL::Svc::QCSQLService service;
    QCQL::Svc::ServiceConfig config;
    service.Initialize(config);

    // 2. Test CreateDatabase
    QCQL::Svc::CreateDatabaseRequest createReq;
    pstrcpy(createReq.path, "/tmp/test.cql");
    QCQL::Svc::CreateDatabaseResponse createResp;
    service.HandleCreateDatabase(&createReq, &createResp);
    assert(createResp.success);

    // 3. Test ExecuteSQL
    QCQL::Svc::ExecuteSQLRequest sqlReq;
    sqlReq.handle = createResp.handle;
    pstrcpy(sqlReq.sql, "CREATE TABLE Users (Id INT PRIMARY KEY, Name VARCHAR(50))");
    QCQL::Svc::ExecuteSQLResponse sqlResp;
    service.HandleExecuteSQL(&sqlReq, &sqlResp);
    assert(sqlResp.success);

    // 4. Test SELECT
    pstrcpy(sqlReq.sql, "SELECT * FROM Users");
    service.HandleExecuteSQL(&sqlReq, &sqlResp);
    assert(sqlResp.success);

    printf("All tests passed!\n");
    return 0;
}
```

**Run tests**:
```bash
$ cd Citadel/QCQL/test
$ ./QCSQLServiceTest
```

---

### Task 3.3: Integration Tests

**Test with JOIN queries** (port from JOINS_TEST_QUERIES.sql):
```cpp
// Test JOIN functionality
pstrcpy(sqlReq.sql, 
    "SELECT u.FirstName, o.Product "
    "FROM Users AS u INNER JOIN Orders AS o ON u.Id = o.UserId");
service.HandleExecuteSQL(&sqlReq, &sqlResp);
assert(sqlResp.success);
// Verify result contains expected data
```

**Test all 15 JOIN tests from Windows version**.

---

## Phase 4: Documentation (Estimated: 3 days)

### Task 4.1: Update Implementation Docs

**Create CITADEL_QCSQL_COMPLETE.md**:
- Port complete status
- API documentation (message protocol)
- Usage examples (client code)
- Performance characteristics (on Citadel)
- Known limitations

### Task 4.2: Service API Reference

**Create QCSQL_SERVICE_API.md**:
- Message types and structures
- Request/response examples
- Error codes and handling
- Usage patterns (create DB, execute queries, close DB)

### Task 4.3: Developer Guide

**Update CITADEL_PORTING_GUIDE.md**:
- Completed tasks checklist
- Lessons learned during porting
- Performance comparisons (Windows vs Citadel)
- Future optimization opportunities

---

## Timeline Summary

| Phase | Tasks | Duration | Dependencies |
|-------|-------|----------|--------------|
| 1. Core Engine Port | STL replacement, File I/O, Memory ops | 2 weeks | None |
| 2. Service Integration | Message handlers, Registry, Envelopes | 1 week | Phase 1 complete |
| 3. Testing | Build, Unit tests, Integration tests | 1 week | Phase 2 complete |
| 4. Documentation | API docs, User guide, Developer guide | 3 days | Phase 3 complete |

**Total Estimated Time**: ~4.5 weeks (22 working days)

---

## Success Criteria

### Phase 1 Complete When:
- ✅ All source files compile in Citadel toolchain
- ✅ No STL dependencies remain
- ✅ File I/O uses Citadel PAL
- ✅ Memory operations use palloc/pfree

### Phase 2 Complete When:
- ✅ Service registers with QK::Svc::Registry successfully
- ✅ Message handlers process requests and return responses
- ✅ Database handles allocated/freed correctly

### Phase 3 Complete When:
- ✅ All 15 JOIN tests pass on Citadel
- ✅ Basic queries (SELECT, INSERT, UPDATE, DELETE) work
- ✅ No memory leaks or crashes under load

### Phase 4 Complete When:
- ✅ API documentation complete with examples
- ✅ Developer guide includes porting lessons learned
- ✅ User guide explains how to use QCSQL service

---

## Risk Mitigation

### Risk 1: Citadel API Incompatibility
**Mitigation**: Keep PAL layer abstraction, document any Citadel-specific workarounds

### Risk 2: Performance Degradation
**Mitigation**: Profile on Citadel, optimize hot paths (e.g., use Citadel-optimized string ops)

### Risk 3: Memory Constraints
**Mitigation**: Use fixed-size arrays instead of dynamic allocation where possible, set reasonable limits (MaxColumns=32, MaxQueryLength=4KB)

### Risk 4: Message Bus Overhead
**Mitigation**: Batch multiple queries in single message, or implement async query execution

---

## Next Actions (Start Today)

### Immediate Next Steps:
1. **Create QCSQLParser.h** - Copy SQLParser.h, replace std::string with char[64]
2. **Create QCSQLParser.cpp** - Copy SQLParser.cpp, implement char[] versions of parsing functions
3. **Test ParseSelect() on Citadel** - Compile and verify basic SELECT parsing works

### This Week:
1. Complete QCSQLParser.h/cpp porting
2. Start QCSQLDatabase.h/cpp porting
3. Create unit test for QCSQLParser on Citadel

### Next Week:
1. Finish QCSQLDatabase.h/cpp porting
2. Port QCSQLEvaluator.h/cpp
3. Wire up service handlers (Phase 2)

---

## Appendix: Useful Commands

### Build Commands (hypothetical, adjust for actual Citadel build system)
```bash
# Build QCSQL service
$ cd Citadel/QCQL
$ citadel-make build

# Run tests
$ citadel-make test

# Install service
$ citadel-make install
```

### Debugging
```bash
# Attach debugger
$ citadel-gdb QCSQLService

# Enable debug logging
$ export QCSQL_DEBUG=1
$ ./QCSQLService
```

---

**Document Version**: 1.0  
**Last Updated**: April 16, 2026  
**Status**: Ready to Begin Phase 1
