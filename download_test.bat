@echo off
chcp 65001 >nul
echo ========================================
echo LED测试项目 - 下载脚本
echo ========================================
echo.

REM 检查.sof文件是否存在
if not exist "output_files\led_test.sof" (
    echo [错误] 未找到编译输出文件: output_files\led_test.sof
    echo 请先运行 compile_test.bat 编译项目
    echo.
    pause
    exit /b 1
)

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
        if exist "%%d:\intelFPGA_lite\18.1\quartus\bin64\quartus_pgm.exe" (
            set QUARTUS_PATH=%%d:\intelFPGA_lite\18.1\quartus\bin64
            goto found
        )
        if exist "%%d:\intelFPGA_lite\20.1\quartus\bin64\quartus_pgm.exe" (
            set QUARTUS_PATH=%%d:\intelFPGA_lite\20.1\quartus\bin64
            goto found
        )
        if exist "%%d:\intelFPGA_lite\21.1\quartus\bin64\quartus_pgm.exe" (
            set QUARTUS_PATH=%%d:\intelFPGA_lite\21.1\quartus\bin64
            goto found
        )
        if exist "%%d:\intelFPGA_lite\22.1\quartus\bin64\quartus_pgm.exe" (
            set QUARTUS_PATH=%%d:\intelFPGA_lite\22.1\quartus\bin64
            goto found
        )
        if exist "%%d:\intelFPGA\18.1\quartus\bin64\quartus_pgm.exe" (
            set QUARTUS_PATH=%%d:\intelFPGA\18.1\quartus\bin64
            goto found
        )
        if exist "%%d:\intelFPGA\20.1\quartus\bin64\quartus_pgm.exe" (
            set QUARTUS_PATH=%%d:\intelFPGA\20.1\quartus\bin64
            goto found
        )
        if exist "%%d:\altera\18.1\quartus\bin64\quartus_pgm.exe" (
            set QUARTUS_PATH=%%d:\altera\18.1\quartus\bin64
            goto found
        )
        if exist "%%d:\quartus\18.1\quartus\bin64\quartus_pgm.exe" (
            set QUARTUS_PATH=%%d:\quartus\18.1\quartus\bin64
            goto found
        )
    )
)

:found
if "%QUARTUS_PATH%"=="" (
    echo.
    echo [错误] 未找到Quartus安装路径！
    echo 请运行 "设置Quartus路径.bat" 手动设置路径
    echo.
    pause
    exit /b 1
)

echo [信息] 找到Quartus路径: %QUARTUS_PATH%
set PATH=%QUARTUS_PATH%;%PATH%

echo.
echo 请确认连线：
echo - GND引脚 连接到 LED负极
echo - L3引脚 连接到 限流电阻 连接到 LED正极
echo.
pause

echo [步骤1] 检测下载器...
quartus_pgm -l

echo.
echo [步骤2] 下载程序到FPGA...
quartus_pgm -c USB-Blaster -m JTAG -o "p;output_files\led_test.sof"

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================
    echo [成功] 下载完成！
    echo ========================================
    echo.
    echo 请观察你的外置LED：
    echo - 应该看到：亮100ms → 灭200ms → 亮100ms → 灭200ms ...
    echo - 总周期：300ms（约每秒闪3.3次）
    echo.
    echo 如果LED不亮：
    echo 1. 检查连线是否正确（GND + L3）
    echo 2. 可能需要反转极性（参考测试说明.txt）
    echo.
    echo 如果LED一直亮或一直不亮：
    echo - 可能LED极性接反了
    echo - 或者需要修改代码中的输出极性
    echo.
) else (
    echo.
    echo [错误] 下载失败！请检查USB连接和驱动
    echo.
)

pause
