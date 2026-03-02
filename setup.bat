@echo off
setlocal EnableDelayedExpansion

echo ==========================================
echo   CNN Training Platform - Setup Script
echo ==========================================
echo.

:: Check if uv is already installed
where uv >nul 2>&1
if %errorlevel% equ 0 (
    echo [OK] uv is already installed
    uv --version
    goto :install_deps
)

echo [*] uv not found. Installing uv...
echo.

:: Check if PowerShell is available
where powershell >nul 2>&1
if %errorlevel% equ 0 (
    echo [*] Installing uv using PowerShell...
    powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
    if %errorlevel% neq 0 (
        echo [ERROR] Failed to install uv via PowerShell
        goto :error
    )
) else (
    echo [ERROR] PowerShell is required to install uv
    echo Please install PowerShell or manually install uv from: https://github.com/astral-sh/uv
    goto :error
)

:: Refresh PATH for this session
for /f "tokens=*" %%a in ('powershell -NoProfile -Command "[Environment]::GetEnvironmentVariable('Path', 'User')"') do set "USER_PATH=%%a"
set "PATH=%USER_PATH%;%PATH%"

:: Verify uv installation
where uv >nul 2>&1
if %errorlevel% neq 0 (
    echo [WARNING] uv was installed but not found in PATH
    echo [*] Trying to find uv in common locations...
    
    if exist "%USERPROFILE%\.cargo\bin\uv.exe" (
        set "PATH=%USERPROFILE%\.cargo\bin;%PATH%"
    ) else if exist "%LOCALAPPDATA%\Programs\uv\uv.exe" (
        set "PATH=%LOCALAPPDATA%\Programs\uv;%PATH%"
    ) else (
        echo [ERROR] Could not find uv executable
        echo Please restart your terminal and run this script again
        goto :error
    )
)

echo.
echo [OK] uv installed successfully!
uv --version

:install_deps
echo.
echo ==========================================
echo   Installing Project Dependencies
echo ==========================================
echo.

:: Check if pyproject.toml exists
if not exist "pyproject.toml" (
    echo [ERROR] pyproject.toml not found in current directory
    echo Please run this script from the project root directory
    goto :error
)

:: Install dependencies using uv
echo [*] Syncing dependencies with uv...
uv sync
if %errorlevel% neq 0 (
    echo [ERROR] Failed to install dependencies
    goto :error
)

echo.
echo ==========================================
echo   Setup Complete!
echo ==========================================
echo.
echo [OK] All dependencies installed successfully!
echo.
echo To activate the virtual environment, run:
echo   .venv\Scripts\activate
echo.
echo Or use uv to run commands directly:
echo   uv run python your_script.py
echo.
goto :end

:error
echo.
echo ==========================================
echo   Setup Failed
echo ==========================================
echo.
exit /b 1

:end
echo Press any key to exit...
pause >nul
endlocal
