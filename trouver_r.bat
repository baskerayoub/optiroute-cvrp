@echo off
set "LC_ALL=French_France.UTF-8"
set "LANG=fr_FR.UTF-8"
set "RSCRIPT="
for %%F in (Rscript.exe) do set "RSCRIPT=%%~$PATH:F"
if defined RSCRIPT exit /b 0
for /d %%D in ("%ProgramFiles%\R\R-*" "%LOCALAPPDATA%\Programs\R\R-*") do if exist "%%~fD\bin\Rscript.exe" set "RSCRIPT=%%~fD\bin\Rscript.exe"
if defined RSCRIPT exit /b 0
echo Rscript introuvable. Installez R 64 bits ou ajoutez son dossier bin au PATH.
exit /b 1
