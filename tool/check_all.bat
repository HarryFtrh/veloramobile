@echo off
setlocal

echo ========================================================
echo   VELORA MOBILE - FULL QUALITY ^& SECURITY CHECK
echo ========================================================

echo.
echo [1/5] Running Knip-style Dead Code Check...
call dart run tool/knip_check.dart
if errorlevel 1 goto :fail

echo.
echo [2/5] Running Architecture ^& Structure Check...
call dart run tool/arch_check.dart
if errorlevel 1 goto :fail

echo.
echo [3/5] Running Design ^& Security Regression Guard...
call dart run tool/guard_check.dart
if errorlevel 1 goto :fail

echo.
echo [4/5] Running Flutter Analyze...
call flutter analyze
if errorlevel 1 goto :fail

echo.
echo [5/5] Running Flutter Tests...
call flutter test
if errorlevel 1 goto :fail

echo.
echo ========================================================
echo   ALL 5 CHECKS PASSED! READY TO PUSH.
echo ========================================================
exit /b 0

:fail
echo.
echo ========================================================
echo   CHECK FAILED! Periksa output di atas sebelum push.
echo ========================================================
exit /b 1
