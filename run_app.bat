@echo off
setlocal
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" (
 echo Lancez setup_windows.bat avant la premiere utilisation.
 goto erreur
)
call trouver_r.bat || goto erreur
"%RSCRIPT%" -e "shiny::runApp('app.R', host='127.0.0.1', launch.browser=TRUE)"
if errorlevel 1 goto erreur
exit /b 0
:erreur
pause
exit /b 1
