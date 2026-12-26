@echo off
setlocal EnableDelayedExpansion
chcp 65001 >nul
title SoundCloud TS to MP3

REM ============================================================
REM   PUT THE PATH TO YOUR sc-sounds FOLDER HERE
REM
REM   How to find it:
REM   1) Open your executor folder (where the executor .exe is).
REM   2) Inside it, open the "workspace" folder.
REM   3) Inside "workspace", find the "sc-sounds" folder.
REM   4) Copy the full path, for example:
REM        C:\Users\Void\Desktop\Executor\workspace\sc-sounds
REM   5) Paste it below between the quotes.
REM
REM   Note: use double backslashes only if you edit this in some
REM   editors; in a normal BAT file use single backslashes.
REM ============================================================
set "INPUT_DIR=C:\path\to\executor\workspace\sc-sounds"
REM ============================================================

echo ============================================
echo   SoundCloud TS to MP3
echo   Folder: %INPUT_DIR%
echo ============================================
echo.

if not exist "%INPUT_DIR%" (
    echo [ERROR] Folder not found: %INPUT_DIR%
    echo.
    echo HOW TO FIX:
    echo   1) Open your executor folder.
    echo   2) Open the "workspace" folder inside it.
    echo   3) Find the "sc-sounds" folder there.
    echo   4) Copy its full path.
    echo   5) Open this BAT in Notepad and paste the path into INPUT_DIR.
    echo.
    echo Example:
    echo   set "INPUT_DIR=C:\Users\Void\Executor\workspace\sc-sounds"
    echo.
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
set "SCRIPT_URL=https://raw.githubusercontent.com/dansi31/SoundCloud/refs/heads/main/to-mp3.py"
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
echo   They will be inside sc-sounds\sc_<id>_segments\.
echo ============================================
pause
