@echo off
setlocal enabledelayedexpansion

echo ========================================================
echo Windows 12 ARM64 Driver Installer for Lumia Devices
echo ========================================================
echo.

:: Check for administrative privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo This script requires administrative privileges.
    echo Please run as administrator.
    pause
    exit /b 1
)

:: Detect Windows version
ver | findstr /i "Version 10" >nul
if %errorLevel% equ 0 (
    echo Windows 10 detected.
    set OS_VERSION=10
) else (
    ver | findstr /i "Version 11" >nul
    if %errorLevel% equ 0 (
        echo Windows 11 detected.
        set OS_VERSION=11
    ) else (
        ver | findstr /i "Version 12" >nul
        if %errorLevel% equ 0 (
            echo Windows 12 detected.
            set OS_VERSION=12
        ) else (
            echo Unsupported Windows version.
            echo This installer is designed for Windows 12.
            pause
            exit /b 1
        )
    )
)

:: Detect device model
echo Detecting device model...
wmic csproduct get name | findstr /i "Lumia 950 XL" >nul
if %errorLevel% equ 0 (
    echo Lumia 950 XL detected.
    set DEVICE_MODEL=950xl
) else (
    wmic csproduct get name | findstr /i "Lumia 950" >nul
    if %errorLevel% equ 0 (
        echo Lumia 950 detected.
        set DEVICE_MODEL=950
    ) else (
        wmic csproduct get name | findstr /i "RX-130" >nul
        if %errorLevel% equ 0 (
            echo RX-130 (Hapanero) detected.
            set DEVICE_MODEL=rx130
        ) else (
            echo Unsupported device model.
            echo This installer supports Lumia 950, Lumia 950 XL, and RX-130 (Hapanero).
            pause
            exit /b 1
        )
    )
)

:: Detect installation type
echo.
echo Select installation type:
echo 1. Internal storage installation
echo 2. PE installation
echo 3. SD Card installation
echo.
set /p INSTALL_TYPE="Enter your choice (1-3): "

if "%INSTALL_TYPE%"=="1" (
    set INSTALL_DIR=Internal
) else if "%INSTALL_TYPE%"=="2" (
    set INSTALL_DIR=PE
) else if "%INSTALL_TYPE%"=="3" (
    set INSTALL_DIR=SDCard
) else (
    echo Invalid choice.
    pause
    exit /b 1
)

:: Set driver definition file path
set DRIVER_DEF=definitions\Desktop\ARM64_WIN12\%INSTALL_DIR%\%DEVICE_MODEL%.xml

:: Check if driver definition file exists
if not exist "%DRIVER_DEF%" (
    echo Driver definition file not found: %DRIVER_DEF%
    pause
    exit /b 1
)

echo.
echo Installing Windows 12 ARM64 drivers for %DEVICE_MODEL% (%INSTALL_DIR%)...
echo.

:: Create temporary directory for driver installation
set TEMP_DIR=%TEMP%\Win12Drivers
if exist "%TEMP_DIR%" rmdir /s /q "%TEMP_DIR%"
mkdir "%TEMP_DIR%"

:: Extract driver files
echo Extracting driver files...
xcopy /s /y components "%TEMP_DIR%\components\"

:: Install drivers
echo Installing drivers...
pnputil /add-driver "%TEMP_DIR%\components\ANYSOC\Hardware\HARDWARE.INPUT.SYNAPTICS_RMI4_F12_WIN12\*.inf" /install
pnputil /add-driver "%TEMP_DIR%\components\QC899X\Device\DEVICE.SOC_QC899X.CITYMAN\Drivers\Graphics\DX\*.inf" /install
pnputil /add-driver "%TEMP_DIR%\components\QC899X\Device\DEVICE.SOC_QC899X.CITYMAN\Drivers\Battery\*.inf" /install
pnputil /add-driver "%TEMP_DIR%\components\QC899X\Platform\PLATFORM.SOC_QC899X.WIN12_AI\Source\Drivers\AI\*.inf" /install

:: Clean up
echo Cleaning up...
rmdir /s /q "%TEMP_DIR%"

echo.
echo Windows 12 ARM64 drivers installed successfully!
echo Please restart your device to apply the changes.
echo.

pause
endlocal
exit /b 0

