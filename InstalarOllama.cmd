@echo off
rem Downloads Ollama from the official site, checks its signature, installs it and pulls the qwen3:8b model.
cd /d "%~dp0"
set "LOG=%~dp0ollama.log"
set "SETUP=%TEMP%\OllamaSetup.exe"
set "OLL=%LOCALAPPDATA%\Programs\Ollama\ollama.exe"
echo START> "%LOG%"
for /f %%F in ('powershell -NoProfile -Command "[int]((Get-PSDrive C).Free/1GB)"') do set "FREE=%%F"
echo FREE_SPACE_GB %FREE%>> "%LOG%"
if %FREE% LSS 20 goto semespaco
if exist "%OLL%" goto modelo

echo Downloading Ollama...
curl.exe -fL --retry 3 -o "%SETUP%" https://ollama.com/download/OllamaSetup.exe
if errorlevel 1 goto erro
echo DOWNLOADED>> "%LOG%"
powershell -NoProfile -Command "$s=Get-AuthenticodeSignature $env:SETUP; Add-Content $env:LOG ('SIGNATURE '+$s.Status+' '+$s.SignerCertificate.Subject); if($s.Status -ne 'Valid' -or $s.SignerCertificate.Subject -notmatch 'Ollama'){exit 1}"
if errorlevel 1 goto erro
echo Installing Ollama...
"%SETUP%" /VERYSILENT /SUPPRESSMSGBOXES /NORESTART
if errorlevel 1 goto erro
if not exist "%OLL%" goto erro
echo INSTALLED>> "%LOG%"
del "%SETUP%"

:modelo
"%OLL%" list >nul 2>&1
if errorlevel 1 start "" "%LOCALAPPDATA%\Programs\Ollama\ollama app.exe"
set /a N=0
:espera
"%OLL%" list >nul 2>&1
if not errorlevel 1 goto baixar
set /a N+=1
if %N% GEQ 30 goto erro
timeout /t 2 /nobreak >nul
goto espera
:baixar
echo PULLING_MODEL>> "%LOG%"
"%OLL%" pull qwen3:8b
if errorlevel 1 goto erro
"%OLL%" list >> "%LOG%" 2>&1
echo DONE>> "%LOG%"
exit /b 0

:semespaco
echo ERROR_NO_SPACE>> "%LOG%"
echo Less than 20 GB free on drive C.
pause
exit /b 1
:erro
echo ERROR>> "%LOG%"
echo Something went wrong. See the message above.
pause
exit /b 1
