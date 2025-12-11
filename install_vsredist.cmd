@echo off
setlocal enabledelayedexpansion

:: Configuration
set "TARGET_NAME_X86=Microsoft Visual C++ 2015-2022 Redistributable (x86)"
set "TARGET_NAME_X64=Microsoft Visual C++ 2015-2022 Redistributable (x64)"
set "INSTALLER_X86=vc_redist.x86.exe"
set "INSTALLER_X64=vc_redist.x64.exe"
set "URL_X86=https://download.microsoft.com/download/2/e/6/2e61cfa4-993b-4dd4-91da-3737cd5cd6e3/vcredist_x86.exe"
set "URL_X64=https://download.microsoft.com/download/0/5/6/056dcda9-d667-4e27-8001-8a0c6971d6b1/vcredist_x64.exe"

:: Visual header
echo.
echo ========================================================
echo   Visual C++ Redistributable Installer
echo   2015-2022 (x86 and x64)
echo ========================================================
echo.

:: Check x86 installation
echo Checking for x86 installation...
call :CheckInstalled "%TARGET_NAME_X86%" X86_INSTALLED
if !X86_INSTALLED!==1 (
    echo [OK] x86 version is already installed.
    set "NEED_X86=0"
) else (
    echo [!] x86 version is NOT installed.
    set "NEED_X86=1"
)
echo.

:: Check x64 installation
echo Checking for x64 installation...
call :CheckInstalled "%TARGET_NAME_X64%" X64_INSTALLED
if !X64_INSTALLED!==1 (
    echo [OK] x64 version is already installed.
    set "NEED_X64=0"
) else (
    echo [!] x64 version is NOT installed.
    set "NEED_X64=1"
)
echo.

:: Exit if both are installed
if !NEED_X86!==0 if !NEED_X64!==0 (
    echo ========================================================
    echo   All Visual C++ Redistributables are already installed.
    echo ========================================================
    echo.
    pause
    exit /b 0
)

:: Install x86 if needed
if !NEED_X86!==1 (
    echo --------------------------------------------------------
    choice /C YN /M "Do you want to install the x86 version"
    if errorlevel 2 (
        echo Skipping x86 installation.
    ) else (
        call :InstallRedist "x86" "%INSTALLER_X86%" "%URL_X86%"
    )
    echo.
)

:: Install x64 if needed
if !NEED_X64!==1 (
    echo --------------------------------------------------------
    choice /C YN /M "Do you want to install the x64 version"
    if errorlevel 2 (
        echo Skipping x64 installation.
    ) else (
        call :InstallRedist "x64" "%INSTALLER_X64%" "%URL_X64%"
    )
    echo.
)

echo.
echo ========================================================
echo   Installation process complete!
echo ========================================================
echo.
pause
exit /b 0

:: ========================================================
:: Function: CheckInstalled
:: Parameters: %1 = Display Name to search for
::             %2 = Variable name to store result (1=found, 0=not found)
:: ========================================================
:CheckInstalled
set "SEARCH_NAME=%~1"
set "RESULT_VAR=%~2"
set "FOUND=0"

:: Check standard uninstall registry
reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall" /s /f "%SEARCH_NAME%" >nul 2>&1
if %errorlevel%==0 set "FOUND=1"

:: Check WOW6432Node for 32-bit apps on 64-bit systems
reg query "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall" /s /f "%SEARCH_NAME%" >nul 2>&1
if %errorlevel%==0 set "FOUND=1"

endlocal & set "%RESULT_VAR%=%FOUND%"
exit /b 0

:: ========================================================
:: Function: InstallRedist
:: ========================================================
:InstallRedist
set "ARCH=%~1"
set "INSTALLER=%~2"
set "URL=%~3"

echo.
echo [*] Installing %ARCH% version...
echo.

:: Check if installer exists locally
if not exist "%INSTALLER%" (
    echo [*] Downloading %ARCH% installer...
    echo     From: %URL%
    echo     To: %INSTALLER%
    echo.
    
    powershell -Command "$ProgressPreference = 'Continue'; Invoke-WebRequest -Uri '%URL%' -OutFile '%INSTALLER%'"
    
    if errorlevel 1 (
        echo [ERROR] Download failed!
        pause
        exit /b 1
    )
    
    if not exist "%INSTALLER%" (
        echo [ERROR] File was not created!
        pause
        exit /b 1
    )
    
    echo [OK] Download complete.
    echo.
)

:: Run installer
echo [*] Launching installer...
echo     Please complete the installation in the window that opens.
echo.

start /wait "" "%INSTALLER%"

echo [OK] Installer closed.

:: Clean up
if exist "%INSTALLER%" (
    del /f /q "%INSTALLER%" >nul 2>&1
)

exit /b 0