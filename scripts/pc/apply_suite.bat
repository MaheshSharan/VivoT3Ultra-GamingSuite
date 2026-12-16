@echo off
setlocal
adb get-state >nul 2>&1 || (echo [-] Device not found & pause & exit /b 1)
set "CORE_LOCAL=%~dp0..\..\core"
set "CORE_REMOTE=/data/local/tmp/t3u_suite_core"
echo [*] Pushing core engine to device...
adb shell su -c "rm -rf %CORE_REMOTE% && mkdir -p %CORE_REMOTE%"
adb push "%CORE_LOCAL%\." %CORE_REMOTE%/ >nul
echo [*] Applying Full Gaming Suite (Performance + Thermal/Touch)...
adb shell su -c "chmod -R 755 %CORE_REMOTE%/scripts && sh %CORE_REMOTE%/scripts/perf.sh apply %CORE_REMOTE% && sh %CORE_REMOTE%/scripts/thermal_touch.sh apply %CORE_REMOTE%"
echo [+] Done.
pause
