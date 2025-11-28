@echo off
chcp 65001 >nul
echo ========================================
echo LED测试项目 - 编译脚本
echo 功能：亮100ms 灭200ms
echo ========================================
echo.

REM 先尝试从配置文件读取路径
set QUARTUS_PATH=
if exist "quartus_path.txt" (
    set /p QUARTUS_PATH=<quartus_path.txt
    echo [信息] 从配置文件读取Quartus路径
)

REM 如果配置文件中没有，则自动搜索
if "%QUARTUS_PATH%"=="" (
    echo [信息] 正在自动搜索Quartus安装路径...
    
    for %%d in (C D E F) do (
        if exist "%%d:\intelFPGA_lite\18.1\quartus\bin64\quartus_sh.exe" (
            set QUARTUS_PATH=%%d:\intelFPGA_lite\18.1\quartus\bin64
            goto found
        )
        if exist "%%d:\intelFPGA_lite\20.1\quartus\bin64\quartus_sh.exe" (
            set QUARTUS_PATH=%%d:\intelFPGA_lite\20.1\quartus\bin64
            goto found
        )
        if exist "%%d:\intelFPGA_lite\21.1\quartus\bin64\quartus_sh.exe" (
            set QUARTUS_PATH=%%d:\intelFPGA_lite\21.1\quartus\bin64
            goto found
        )
        if exist "%%d:\intelFPGA_lite\22.1\quartus\bin64\quartus_sh.exe" (
            set QUARTUS_PATH=%%d:\intelFPGA_lite\22.1\quartus\bin64
            goto found
        )
        if exist "%%d:\intelFPGA\18.1\quartus\bin64\quartus_sh.exe" (
            set QUARTUS_PATH=%%d:\intelFPGA\18.1\quartus\bin64
            goto found
        )
        if exist "%%d:\intelFPGA\20.1\quartus\bin64\quartus_sh.exe" (
            set QUARTUS_PATH=%%d:\intelFPGA\20.1\quartus\bin64
            goto found
        )
        if exist "%%d:\altera\18.1\quartus\bin64\quartus_sh.exe" (
            set QUARTUS_PATH=%%d:\altera\18.1\quartus\bin64
            goto found
        )
        if exist "%%d:\quartus\18.1\quartus\bin64\quartus_sh.exe" (
            set QUARTUS_PATH=%%d:\quartus\18.1\quartus\bin64
            goto found
        )
    )
)

:found
if "%QUARTUS_PATH%"=="" (
    echo.
    echo ========================================
    echo [错误] 未找到Quartus安装路径！
    echo ========================================
    echo.
    echo 解决方法：
    echo 1. 运行 "查找Quartus路径.bat" 查找Quartus位置
    echo 2. 运行 "设置Quartus路径.bat" 手动设置路径
    echo 3. 或者直接编辑本脚本，在第10行设置路径
    echo.
    echo 示例：set QUARTUS_PATH=C:\intelFPGA_lite\20.1\quartus\bin64
    echo.
    pause
    exit /b 1
)

REM 验证路径
if not exist "%QUARTUS_PATH%\quartus_sh.exe" (
    echo [错误] 路径无效: %QUARTUS_PATH%
    echo 找不到 quartus_sh.exe
    echo.
    echo 请运行 "设置Quartus路径.bat" 重新设置
    echo.
    pause
    exit /b 1
)

echo [信息] 找到Quartus路径: %QUARTUS_PATH%
echo.

REM 添加Quartus到PATH
set PATH=%QUARTUS_PATH%;%PATH%

echo [步骤1] 清理旧的编译文件...
if exist "output_files" rmdir /s /q output_files 2>nul
if exist "db" rmdir /s /q db 2>nul
if exist "incremental_db" rmdir /s /q incremental_db 2>nul

echo [步骤2] 开始编译测试项目...
echo.
quartus_sh --flow compile led_test

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================
    echo [成功] 编译完成！
    echo ========================================
    echo.
    echo 输出文件: output_files\led_test.sof
    echo.
    echo 下一步操作：
    echo 1. 确保已连接：GND + L3引脚 到外置LED
    echo 2. 运行 download_test.bat 下载到FPGA
    echo 3. 观察LED：应该 亮100ms 灭200ms 循环
    echo.
) else (
    echo.
    echo ========================================
    echo [错误] 编译失败！
    echo ========================================
    echo 请检查错误信息
    echo.
)

pause
