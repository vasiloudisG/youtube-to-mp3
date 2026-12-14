@echo off
setlocal
cd /d "%~dp0"
title Installing YouTube to MP3
set "APPDIR=%LOCALAPPDATA%\YouTube to MP3"

echo Installing YouTube to MP3...
echo.

call :findpython
if not defined PY (
    echo Python is not installed. Installing it now, this can take a few minutes...
    winget install -e --id Python.Python.3.13 --scope user --silent --accept-package-agreements --accept-source-agreements
    call :findpython
)
if not defined PY (
    echo.
    echo Could not install Python automatically.
    echo Please install it from python.org, tick "Add python.exe to PATH",
    echo then run this installer again.
    start https://www.python.org/downloads/
    pause
    exit /b 1
)

echo Copying files...
if not exist "%APPDIR%" mkdir "%APPDIR%"
copy /y "youtube_mp3.py" "%APPDIR%\youtube_mp3.py" >nul
copy /y "requirements.txt" "%APPDIR%\requirements.txt" >nul
copy /y "icon.ico" "%APPDIR%\icon.ico" >nul
copy /y "icon.png" "%APPDIR%\icon.png" >nul

echo Setting up, this takes about a minute...
if not exist "%APPDIR%\.venv\Scripts\pythonw.exe" %PY% -m venv "%APPDIR%\.venv"
"%APPDIR%\.venv\Scripts\python.exe" -m pip install -q --disable-pip-version-check -U -r "%APPDIR%\requirements.txt"
if errorlevel 1 (
    echo.
    echo Setup failed. Check the internet connection and run this installer again.
    pause
    exit /b 1
)

echo Creating the desktop icon...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0make_shortcut.ps1" -AppDir "%APPDIR%"
if errorlevel 1 (
    echo Could not create the desktop icon.
    pause
    exit /b 1
)

echo.
echo All done! Use the "YouTube to MP3" icon on the desktop.
pause
exit /b 0

:findpython
set "PY="
py -3 -c "import tkinter" >nul 2>nul && set "PY=py -3"
if not defined PY python -c "import tkinter" >nul 2>nul && set "PY=python"
for %%v in (314 313 312 311 310) do (
    if not defined PY if exist "%LOCALAPPDATA%\Programs\Python\Python%%v\python.exe" set PY="%LOCALAPPDATA%\Programs\Python\Python%%v\python.exe"
)
exit /b 0
