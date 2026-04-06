@echo off
REM Testing script for progressive load testing
REM Usage: test-progression.bat [vus] [duration]

setlocal enabledelayedexpansion
set VUS=%1
set DURATION=%2
set TIMESTAMP=%date:~-4,4%%date:~-10,2%%date:~-7,2%-%time:~0,2%%time:~3,2%

if "%VUS%"=="" (
    echo Load Testing Progression Script
    echo.
    echo Usage: test-progression.bat [vus] [duration]
    echo Examples:
    echo   test-progression.bat 30 5m
    echo   test-progression.bat 50 10m
    echo   test-progression.bat 75 10m
    echo   test-progression.bat 100 15m
    echo.
    exit /b
)

if "%DURATION%"=="" (
    set DURATION=5m
)

echo ========================================
echo Load Test: %VUS% VUs for %DURATION%
echo ========================================
echo.

set RESULT_FILE=load-testing\results\test-%VUS%vu-%TIMESTAMP%.json
set REPORT_FILE=load-testing\results\report-%VUS%vu-%TIMESTAMP%.html

echo Running k6 test...
call k6 run load-testing\scripts\load-test.js --vus %VUS% --duration %DURATION% --out json=%RESULT_FILE%

if errorlevel 1 (
    echo Test failed!
    exit /b 1
)

echo.
echo Generating client report...
call node client-report.js %RESULT_FILE% %REPORT_FILE%

echo.
echo ========================================
echo ✓ Test Complete!
echo Report: %REPORT_FILE%
echo ========================================
echo.
start %REPORT_FILE%

REM Extract key metrics for comparison
echo.
echo Metrics Summary:
echo Result file: %RESULT_FILE%
