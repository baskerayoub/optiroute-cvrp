@echo off
setlocal
cd /d "%~dp0"
set "PYTHONUTF8=1"
set "PIP_DISABLE_PIP_VERSION_CHECK=1"
set "PY=python"
python -c "import sys;assert sys.version_info >= (3,12)" >nul 2>&1
if errorlevel 1 set "PY=py -3.14"
%PY% -c "import sys,struct;assert sys.version_info >= (3,12) and struct.calcsize('P') == 8" >nul 2>&1
if errorlevel 1 (
 echo Installez Python 3.14 64 bits avec son option PATH.
 goto erreur
)
if not exist ".venv\Scripts\python.exe" %PY% -m venv .venv
if not exist ".venv\Scripts\python.exe" goto erreur
set "EXE=.venv\Scripts\python.exe"
"%EXE%" -m pip install -r requirements.txt || goto erreur
call trouver_r.bat || goto erreur
"%RSCRIPT%" install_packages.R || goto erreur
"%EXE%" python\download_data.py || goto erreur
"%EXE%" -m python.data_parser || goto erreur
"%EXE%" -m pytest tests -q || goto erreur
"%RSCRIPT%" tests\test_integration.R || goto erreur
echo Installation terminee. Lancez run_app.bat.
if /i not "%~1"=="--auto" pause
exit /b 0
:erreur
echo Verification interrompue. Consultez le README et les messages precedents.
if /i not "%~1"=="--auto" pause
exit /b 1
