@echo off
setlocal EnableDelayedExpansion
chcp 65001 >nul
title SoundCloud TS to MP3

REM ============================================================
REM   PUT YOUR FOLDER HERE
REM ============================================================
set "INPUT_DIR=C:\path\to\segments"
REM ============================================================

echo ============================================
echo   SoundCloud TS to MP3
echo   Folder: %INPUT_DIR%
echo ============================================
echo.

if not exist "%INPUT_DIR%" (
    echo [ERROR] Folder not found: %INPUT_DIR%
    echo Please change INPUT_DIR at the top of this BAT file.
    pause
    exit /b 1
)

REM ---------- 1) Check Python ----------
set "PY="
where python >nul 2>nul && set "PY=python"
if not defined PY (
    where py >nul 2>nul && set "PY=py"
)
if not defined PY (
    echo [1/4] Python is not installed. I will install it with winget...
    where winget >nul 2>nul
    if errorlevel 1 (
        echo [ERROR] winget is not available.
        echo Please download Python here: https://www.python.org/downloads/
        echo During setup, check "Add Python to PATH".
        pause
        exit /b 1
    )
    winget install -e --id Python.Python.3.12 --accept-source-agreements --accept-package-agreements
    if errorlevel 1 (
        echo [ERROR] winget could not install Python.
        pause
        exit /b 1
    )
    echo Python is installed. Please run this BAT file again.
    pause
    exit /b 0
)
for /f "tokens=*" %%v in ('%PY% --version 2^>^&1') do echo [1/4] Found: %%v

REM ---------- 2) pip + imageio-ffmpeg ----------
echo.
echo [2/4] Installing imageio-ffmpeg (a self-contained ffmpeg)...
%PY% -m pip install --upgrade pip >nul 2>nul
%PY% -m pip install --quiet imageio-ffmpeg
if errorlevel 1 (
    echo [ERROR] pip could not install imageio-ffmpeg.
    pause
    exit /b 1
)
echo imageio-ffmpeg is installed.

REM ---------- 3) Download the script from GitHub ----------
echo.
echo [3/4] Downloading ts2mp3_folder.py from GitHub...
set "SCRIPT_URL=https://raw.githubusercontent.com/dansi31/SoundCloud/refs/heads/main/files/to-mp3.py
set "SCRIPT_FILE=%~dp0ts2mp3_folder.py"

curl -L -s -o "%SCRIPT_FILE%" "%SCRIPT_URL%"
if errorlevel 1 (
    echo [ERROR] Could not download the script from GitHub.
    echo Please check this URL: %SCRIPT_URL%
    pause
    exit /b 1
)
if not exist "%SCRIPT_FILE%" (
    echo [ERROR] The file was not downloaded.
    pause
    exit /b 1
)
echo The script is downloaded.

REM ---------- 4) Run the script ----------
echo.
echo [4/4] Converting all .ts files in %INPUT_DIR% ...
echo.
%PY% "%SCRIPT_FILE%" "%INPUT_DIR%"

echo.
echo ============================================
echo   Done. The MP3 files are next to the .ts files.
echo ============================================
pause
