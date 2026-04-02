@echo off
REM 智慧旅游 - 快速同步脚本
REM 使用方式: sync.bat

echo ========== 代码同步 ==========
echo 项目: tourist-app
echo 服务器: 49.234.51.136
echo.

REM 检查并自动修复配置
powershell -ExecutionPolicy Bypass -File "C:\Users\Administrator\tourist-admin\scripts\sync-check.ps1" -AutoFix -Verbose

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ✅ 同步检测通过
) else (
    echo.
    echo ⚠️ 存在异常，请检查日志
)

pause
