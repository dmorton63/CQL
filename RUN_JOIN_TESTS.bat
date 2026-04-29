@echo off
REM ========================================
REM CQL Database Engine - JOIN Test Runner
REM ========================================
REM
REM This script helps you run the JOIN test queries
REM from JOINS_TEST_QUERIES.sql systematically
REM
REM Usage:
REM   1. Build the CQL Database Engine (F5 in VS)
REM   2. Run this script
REM   3. Follow the prompts to execute test sections
REM

echo.
echo ==================================================
echo   CQL Database Engine - JOIN Test Suite
echo   15 Comprehensive Tests
echo ==================================================
echo.

REM Check if executable exists
if not exist "x64\Debug\CQL_Database__Engine.exe" goto :error
echo [SUCCESS] Executable found!
goto :continue

:error
echo [ERROR] CQL_Database__Engine.exe not found!
echo [INFO] Please build the project first (F5 in Visual Studio)
echo [DEBUG] Looking for: %CD%\x64\Debug\CQL_Database__Engine.exe
pause
exit /b 1

:continue

REM Clean up any existing test database
if exist "join_test.cqldb" (
    echo [INFO] Removing old test database...
    del join_test.cqldb
)

echo.
echo ==================================================
echo  INSTRUCTIONS
echo ==================================================
echo.
echo 1. The CQL application will launch with ImGui interface
echo 2. Copy and paste queries from JOINS_TEST_QUERIES.sql
echo 3. Run each section in order:
echo.
echo    SECTION 1: Database Setup (CREATE TABLE, INSERT)
echo    SECTION 2: Basic INNER JOIN Tests (3 tests)
echo    SECTION 3: INNER JOIN with Filters (3 tests)
echo    SECTION 4: LEFT JOIN Tests (2 tests)
echo    SECTION 5: Table Aliases (3 tests)
echo    SECTION 6: Pagination (1 test)
echo    SECTION 7: Complex Queries (1 test)
echo    SECTION 8: Edge Cases (2 tests)
echo.
echo 4. Expected Results:
echo    [PASS] Tests 1-12: Single WHERE conditions
echo    [FAIL] Test 13: Complex AND condition (documented limitation)
echo    [PASS] Tests 14-15: Edge cases
echo.
echo ==================================================
echo.

echo [INFO] Launching CQL Database Engine...
echo.

REM Use full path to ensure it works
start "" "%CD%\x64\Debug\CQL_Database__Engine.exe"

REM Wait a moment for the window to appear
timeout /t 2 /nobreak >nul

echo.
echo [SUCCESS] Application should be launching now!
echo [INFO] If the app didn't open, try running it manually:
echo        x64\Debug\CQL_Database__Engine.exe
echo.

REM Open the test query file in default editor
if exist "JOINS_TEST_QUERIES.sql" (
    echo [INFO] Opening test queries file...
    start "" "JOINS_TEST_QUERIES.sql"
    timeout /t 1 /nobreak >nul
    echo [SUCCESS] Test queries file opened
) else (
    echo [WARNING] JOINS_TEST_QUERIES.sql not found in current directory
)

echo.
echo ==================================================
echo Ready to test! Follow the instructions above.
echo ==================================================
echo.
echo Press any key to close this window...
pause >nul
