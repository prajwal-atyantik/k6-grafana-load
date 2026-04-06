@echo off
cd /d "D:\Atyantic 2025 july\Performance-k6\load-testing"
echo.
echo ====================================
echo K6 Load Test - Production Ready
echo ====================================
echo.
echo Target: https://shop.se.com/pro/us/en
echo Max Users: 100
echo Duration: ~8 minutes
echo.
pause
C:\ProgramData\chocolatey\bin\k6.exe run --vus 10 --duration 8m scripts/load-test.js
pause
