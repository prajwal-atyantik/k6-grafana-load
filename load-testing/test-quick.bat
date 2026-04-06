@echo off
cd /d "D:\Atyantic 2025 july\Performance-k6\load-testing"
C:\ProgramData\chocolatey\bin\k6.exe run --vus 3 --duration 1m scripts/load-test.js
