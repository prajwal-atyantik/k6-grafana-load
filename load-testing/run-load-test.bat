@echo off
REM Load Testing Runner Script for Windows

echo ================================
echo K6 Load Testing Runner
echo ================================
echo.

REM Check if K6 is installed
where k6 >nul 2>nul
if %errorlevel% neq 0 (
    echo K6 is not installed. Please run setup-k6-grafana.bat first.
    pause
    exit /b 1
)

REM Check if Docker is running
docker ps >nul 2>nul
if %errorlevel% neq 0 (
    echo Docker is not running. Please start Docker and retry.
    pause
    exit /b 1
)

echo.
echo Select test type:
echo 1. Quick Test (Low load - 10 users)
echo 2. Medium Test (Medium load - 50 users)
echo 3. Full Test (Full load - 100 users)
echo 4. Custom Test
echo.

set /p choice="Enter your choice (1-4): "

if "%choice%"=="1" (
    echo Running Quick Test...
    k6 run --vus 10 --duration 5m --out json=results/result-%date:~-4,4%%date:~-10,2%%date:~-7,2%-%time:~0,2%%time:~3,2%.json scripts/load-test.js
) else if "%choice%"=="2" (
    echo Running Medium Test...
    k6 run --vus 50 --duration 10m --out json=results/result-%date:~-4,4%%date:~-10,2%%date:~-7,2%-%time:~0,2%%time:~3,2%.json scripts/load-test.js
) else if "%choice%"=="3" (
    echo Running Full Test...
    k6 run --out json=results/result-%date:~-4,4%%date:~-10,2%%date:~-7,2%-%time:~0,2%%time:~3,2%.json scripts/load-test.js
) else if "%choice%"=="4" (
    set /p vus="Enter number of virtual users: "
    set /p duration="Enter duration (e.g., 5m, 1h): "
    echo Running Custom Test with %vus% users for %duration%...
    k6 run --vus %vus% --duration %duration% --out json=results/result-%date:~-4,4%%date:~-10,2%%date:~-7,2%-%time:~0,2%%time:~3,2%.json scripts/load-test.js
) else (
    echo Invalid choice.
    pause
    exit /b 1
)

echo.
echo Load test completed!
echo View results in Grafana: http://localhost:3000
echo.
pause
