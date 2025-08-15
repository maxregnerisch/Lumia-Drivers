@echo off
setlocal enabledelayedexpansion

echo ========================================================
echo Windows 12 ARM64 Driver Updater for Lumia Devices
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
ver | findstr /i "Version 12" >nul
if %errorLevel% neq 0 (
    echo This updater is designed for Windows 12 only.
    echo Unsupported Windows version detected.
    pause
    exit /b 1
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
            echo This updater supports Lumia 950, Lumia 950 XL, and RX-130 (Hapanero).
            pause
            exit /b 1
        )
    )
)

:: Check for driver updates
echo.
echo Checking for driver updates...

:: Create temporary directory for driver update
set TEMP_DIR=%TEMP%\Win12DriverUpdate
if exist "%TEMP_DIR%" rmdir /s /q "%TEMP_DIR%"
mkdir "%TEMP_DIR%"

:: Extract driver files
echo Extracting driver files...
xcopy /s /y components "%TEMP_DIR%\components\"

:: Check current driver versions
echo Checking current driver versions...
set UPDATES_AVAILABLE=0

:: Check touch driver version
pnputil /enum-drivers | findstr "SynapticsTouch_win12.inf" | findstr "08/15/2025,12.0.22621.1" >nul
if %errorLevel% neq 0 (
    echo Update available: Enhanced Touch Driver
    set UPDATES_AVAILABLE=1
)

:: Check graphics driver version
pnputil /enum-drivers | findstr "cityman_qcdx_ffu8994_win12.inf" | findstr "08/15/2025,12.0.22621.1" >nul
if %errorLevel% neq 0 (
    echo Update available: Enhanced Graphics Driver
    set UPDATES_AVAILABLE=1
)

:: Check battery driver version
pnputil /enum-drivers | findstr "cityman_qcbattmngr8994_win12.inf" | findstr "08/15/2025,12.0.22621.1" >nul
if %errorLevel% neq 0 (
    echo Update available: Enhanced Battery Driver
    set UPDATES_AVAILABLE=1
)

:: Check AI driver version
pnputil /enum-drivers | findstr "qcai8994_win12.inf" | findstr "08/15/2025,12.0.22621.1" >nul
if %errorLevel% neq 0 (
    echo Update available: Enhanced AI Driver
    set UPDATES_AVAILABLE=1
)

:: Install updates if available
if %UPDATES_AVAILABLE% equ 1 (
    echo.
    echo Updates are available. Do you want to install them?
    echo 1. Yes
    echo 2. No
    echo.
    set /p INSTALL_UPDATES="Enter your choice (1-2): "
    
    if "%INSTALL_UPDATES%"=="1" (
        echo.
        echo Installing driver updates...
        
        :: Backup current drivers
        echo Creating backup of current drivers...
        mkdir "%TEMP_DIR%\backup"
        pnputil /export-driver SynapticsTouch_win12.inf "%TEMP_DIR%\backup"
        pnputil /export-driver cityman_qcdx_ffu8994_win12.inf "%TEMP_DIR%\backup"
        pnputil /export-driver cityman_qcbattmngr8994_win12.inf "%TEMP_DIR%\backup"
        pnputil /export-driver qcai8994_win12.inf "%TEMP_DIR%\backup"
        
        :: Install updated drivers
        echo Installing updated drivers...
        pnputil /add-driver "%TEMP_DIR%\components\ANYSOC\Hardware\HARDWARE.INPUT.SYNAPTICS_RMI4_F12_WIN12\*.inf" /install
        pnputil /add-driver "%TEMP_DIR%\components\QC899X\Device\DEVICE.SOC_QC899X.CITYMAN\Drivers\Graphics\DX\*.inf" /install
        pnputil /add-driver "%TEMP_DIR%\components\QC899X\Device\DEVICE.SOC_QC899X.CITYMAN\Drivers\Battery\*.inf" /install
        pnputil /add-driver "%TEMP_DIR%\components\QC899X\Platform\PLATFORM.SOC_QC899X.WIN12_AI\Source\Drivers\AI\*.inf" /install
        
        echo.
        echo Driver updates installed successfully!
        echo Please restart your device to apply the changes.
    ) else (
        echo.
        echo Update cancelled.
    )
) else (
    echo.
    echo All drivers are up to date!
)

:: Clean up
echo Cleaning up...
rmdir /s /q "%TEMP_DIR%"

echo.
pause
endlocal
exit /b 0

