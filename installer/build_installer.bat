@echo off
setlocal
cd /d "%~dp0"
set LOG=%~dp0build_log.txt
echo Log Lens build %date% %time% > "%LOG%"
call :main >> "%LOG%" 2>&1
set RC=%errorlevel%
echo.
if not "%RC%"=="0" (echo BUILD FAILED - send build_log.txt) else (echo DONE - installer is in Output\)
pause
exit /b %RC%

:main
if not exist log_lens.py (echo log_lens.py missing & exit /b 1)
call :findpy
if not defined PYEXE (
    where winget >nul 2>nul
    if not errorlevel 1 (
        call :say "No suitable Python (64-bit 3.9-3.13) - installing Python 3.12 with winget..."
        winget install -e --id Python.Python.3.12 --silent --accept-package-agreements --accept-source-agreements
        call :findpy
    )
)
if not defined PYEXE (
    call :say "ERROR: need 64-bit Python 3.9-3.13. Install Python 3.12 (64-bit) from python.org, then run this again."
    python --version
    exit /b 1
)
call :say "Using Python: %PYEXE%"
%PYEXE% --version
call :say "[1/5] Creating a clean build environment + installing PySide6 6.8.3 (2-5 min)..."
if exist venv rmdir /s /q venv
%PYEXE% -m venv venv || exit /b 1
venv\Scripts\python -m pip install --upgrade pip
venv\Scripts\python -m pip install PySide6==6.8.3 pyinstaller || exit /b 1
call :say "[2/5] Checking that Qt loads on this PC..."
venv\Scripts\python -c "from PySide6 import QtCore, QtWidgets; print('Qt', QtCore.qVersion())"
if errorlevel 1 (
    call :say "Qt cannot load on this PC. Install the Microsoft Visual C++ Redistributable x64 from https://aka.ms/vs/17/release/vc_redist.x64.exe then run this again."
    exit /b 1
)
call :say "[3/5] Cleaning old build..."
if exist build rmdir /s /q build
if exist dist rmdir /s /q dist
call :say "[4/5] Building LogLens.exe with PyInstaller (1-5 min)..."
venv\Scripts\python -m PyInstaller --noconfirm log_lens.spec || exit /b 1
if not exist dist\LogLens\LogLens.exe (echo LogLens.exe not produced & exit /b 1)
call :say "[5/5] Compiling installer with Inno Setup..."
call :findiscc
if not defined ISCC (
    where winget >nul 2>nul
    if not errorlevel 1 (
        call :say "Inno Setup not found - installing it with winget..."
        winget install -e --id JRSoftware.InnoSetup --silent --accept-package-agreements --accept-source-agreements
        call :findiscc
    )
)
if not defined ISCC (echo Inno Setup 6 not found. Install from https://jrsoftware.org/isdl.php or run the app from dist\LogLens\LogLens.exe & exit /b 2)
"%ISCC%" installer.iss || exit /b 1
dir Output
exit /b 0

:say
echo %~1
echo %~1>con
exit /b 0

:findiscc
set "ISCC="
for %%P in ("%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe" "%ProgramFiles%\Inno Setup 6\ISCC.exe" "%LocalAppData%\Programs\Inno Setup 6\ISCC.exe") do if exist %%P set "ISCC=%%~P"
exit /b 0

:findpy
set "PYEXE="
for %%V in (3.12 3.13 3.11 3.10 3.9) do if not defined PYEXE (
    py -%%V-64 -c "import struct;assert struct.calcsize('P')==8" >nul 2>nul
    if not errorlevel 1 set "PYEXE=py -%%V-64"
)
if not defined PYEXE for %%D in ("%LocalAppData%\Programs\Python\Python312\python.exe" "%LocalAppData%\Programs\Python\Python313\python.exe" "%LocalAppData%\Programs\Python\Python311\python.exe" "%ProgramFiles%\Python312\python.exe" "%ProgramFiles%\Python313\python.exe") do if not defined PYEXE if exist %%D (
    %%D -c "import struct;assert struct.calcsize('P')==8" >nul 2>nul
    if not errorlevel 1 set "PYEXE=%%~D"
)
if not defined PYEXE (
    python -c "import struct,sys;sys.exit(0 if struct.calcsize('P')==8 and (3,9)<=sys.version_info[:2]<=(3,13) else 1)" >nul 2>nul
    if not errorlevel 1 set "PYEXE=python"
)
exit /b 0
