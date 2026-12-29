@echo off
rem Compiles CorretorIngles.cs with the compiler that ships with Windows and opens the program.
cd /d "%~dp0"
set "CSC=%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if not exist "%CSC%" (
  echo Could not find the .NET Framework compiler at %CSC%
  pause
  exit /b 1
)
taskkill /f /im CorretorIngles.exe >nul 2>&1
timeout /t 1 /nobreak >nul
"%CSC%" /nologo /codepage:65001 /target:winexe /out:CorretorIngles.exe /r:System.Web.Extensions.dll /r:System.Windows.Forms.dll /r:System.Drawing.dll CorretorIngles.cs > compilacao.log 2>&1
if errorlevel 1 (
  type compilacao.log
  pause
  exit /b 1
)
start "" "%~dp0CorretorIngles.exe"
