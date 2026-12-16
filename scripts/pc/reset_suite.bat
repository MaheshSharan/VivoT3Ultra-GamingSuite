@echo off
setlocal
adb get-state >nul 2>&1 || (echo [-] Device not found & pause & exit /b 1)
set "CORE_LOCAL=%~dp0..\..\core"
set "CORE_REMOTE=/data/local/tmp/t3u_suite_core"
echo [*] Pushing core engine if needed...
adb shell su -c "[ -d %CORE_REMOTE%/scripts ] || mkdir -p %CORE_REMOTE%"
adb push "%CORE_LOCAL%\scripts" %CORE_REMOTE%/ >nul
echo [*] Reverting Full Gaming Suite to Stock...
adb shell su -c "chmod -R 755 %CORE_REMOTE%/scripts && sh %CORE_REMOTE%/scripts/thermal_touch.sh reset %CORE_REMOTE% && sh %CORE_REMOTE%/scripts/perf.sh reset %CORE_REMOTE% && rm -rf %CORE_REMOTE%"
echo [+] Reverted to stock.
pause
