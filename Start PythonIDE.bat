@echo off
rem Starts PythonIDE. Double-click this file.
cd /d "%~dp0"
where pyw >nul 2>nul
if %errorlevel%==0 (
    start "" pyw -3 start.pyw %*
    exit /b
)
where pythonw >nul 2>nul
if %errorlevel%==0 (
    start "" pythonw start.pyw %*
    exit /b
)
echo PythonIDE cannot start: Python is not installed on this computer.
echo.
echo On Windows 7: install the free Microsoft updates KB3020369, then
echo KB3125574 (download them from www.catalog.update.microsoft.com - X86 for
echo 32-bit, X64 for 64-bit Windows), restart, then run PythonIDE-Setup again.
echo.
echo Otherwise: run PythonIDE-Setup again, or install Python 3.8 or newer
echo from https://www.python.org/downloads/ and tick "Add Python to PATH".
echo.
pause
