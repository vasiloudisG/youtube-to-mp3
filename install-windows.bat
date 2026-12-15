@echo off
setlocal
cd /d "%~dp0"
title Installing YouTube to MP3
set "APPDIR=%LOCALAPPDATA%\YouTube to MP3"

echo Installing YouTube to MP3...
echo.

call :findpython
if not defined PY (
    echo Installing Python, this takes a few minutes...
    winget install -e --id Python.Python.3.13 --scope user --silent --accept-package-agreements --accept-source-agreements >nul 2>nul
    call :findpython
)
if not defined PY (
    echo Downloading Python from python.org, this takes a few minutes...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol = 3072; $ProgressPreference = 'SilentlyContinue'; Invoke-WebRequest 'https://www.python.org/ftp/python/3.13.17/python-3.13.17-amd64.exe' -OutFile (Join-Path $env:TEMP 'python-3.13-installer.exe') -UseBasicParsing"
    if exist "%TEMP%\python-3.13-installer.exe" start "" /wait "%TEMP%\python-3.13-installer.exe" /quiet InstallAllUsers=0 PrependPath=0 Include_test=0 Include_launcher=0
    call :findpython
)
if not defined PY (
    echo.
    echo Could not install Python automatically.
    echo Please install Python 3.13 from python.org, then run this installer again.
    start https://www.python.org/downloads/
    pause
    exit /b 1
)
echo Using Python: %PY%

echo Copying files...
if not exist "%APPDIR%" mkdir "%APPDIR%"
copy /y "youtube_mp3.py" "%APPDIR%\youtube_mp3.py" >nul
copy /y "requirements.txt" "%APPDIR%\requirements.txt" >nul
copy /y "icon.ico" "%APPDIR%\icon.ico" >nul
copy /y "icon.png" "%APPDIR%\icon.png" >nul

echo Setting up, this takes about a minute...
rem Remove a setup made earlier with a Python that is too old.
if exist "%APPDIR%\.venv\Scripts\python.exe" (
    "%APPDIR%\.venv\Scripts\python.exe" -c "import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)" >nul 2>nul || rmdir /s /q "%APPDIR%\.venv"
)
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
rem Looks for Python 3.11 or newer with tkinter. Older ones (like the
rem Microsoft Store Python 3.8) are skipped: the downloader needs 3.11+.
set "PY="
for %%v in (314 313 312 311) do (
    if not defined PY call :try "%LOCALAPPDATA%\Programs\Python\Python%%v\python.exe"
    if not defined PY call :try "%ProgramFiles%\Python%%v\python.exe"
)
if not defined PY call :trycmd py -3
if not defined PY call :trycmd python
exit /b 0

:try
if exist "%~1" "%~1" -c "import sys, tkinter; sys.exit(0 if sys.version_info >= (3, 11) else 1)" >nul 2>nul && set PY="%~1"
exit /b 0

:trycmd
%* -c "import sys, tkinter; sys.exit(0 if sys.version_info >= (3, 11) else 1)" >nul 2>nul && set "PY=%*"
exit /b 0
