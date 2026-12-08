@echo off
set "RSCRIPT="
for /f "delims=" %%I in ('where Rscript.exe 2^>nul') do if not defined RSCRIPT set "RSCRIPT=%%I"
if not defined RSCRIPT for /f "delims=" %%D in ('dir /b /ad /o-n "%ProgramFiles%\R\R-*" 2^>nul') do if not defined RSCRIPT if exist "%ProgramFiles%\R\%%D\bin\Rscript.exe" set "RSCRIPT=%ProgramFiles%\R\%%D\bin\Rscript.exe"
if not defined RSCRIPT (
 echo Rscript.exe not found. Contact your administrator.
 exit /b 1
)
exit /b 0
