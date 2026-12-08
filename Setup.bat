@echo off
cd /d "%~dp0"
call "%~dp0FindR.bat"
if errorlevel 1 goto done
"%RSCRIPT%" setup.R
:done
pause
