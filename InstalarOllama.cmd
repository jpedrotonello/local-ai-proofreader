@echo off
rem Baixa o Ollama do site oficial, confere a assinatura, instala e baixa o modelo qwen3:8b.
cd /d "%~dp0"
set "LOG=%~dp0ollama.log"
set "SETUP=%TEMP%\OllamaSetup.exe"
set "OLL=%LOCALAPPDATA%\Programs\Ollama\ollama.exe"
echo INICIO> "%LOG%"
for /f %%F in ('powershell -NoProfile -Command "[int]((Get-PSDrive C).Free/1GB)"') do set "FREE=%%F"
echo ESPACO_LIVRE_GB %FREE%>> "%LOG%"
if %FREE% LSS 20 goto semespaco
if exist "%OLL%" goto modelo

echo Baixando o Ollama...
curl.exe -fL --retry 3 -o "%SETUP%" https://ollama.com/download/OllamaSetup.exe
if errorlevel 1 goto erro
echo BAIXADO>> "%LOG%"
powershell -NoProfile -Command "$s=Get-AuthenticodeSignature $env:SETUP; Add-Content $env:LOG ('ASSINATURA '+$s.Status+' '+$s.SignerCertificate.Subject); if($s.Status -ne 'Valid' -or $s.SignerCertificate.Subject -notmatch 'Ollama'){exit 1}"
if errorlevel 1 goto erro
echo Instalando o Ollama...
"%SETUP%" /VERYSILENT /SUPPRESSMSGBOXES /NORESTART
if errorlevel 1 goto erro
if not exist "%OLL%" goto erro
echo INSTALADO>> "%LOG%"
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
echo BAIXANDO_MODELO>> "%LOG%"
"%OLL%" pull qwen3:8b
if errorlevel 1 goto erro
"%OLL%" list >> "%LOG%" 2>&1
echo CONCLUIDO>> "%LOG%"
exit /b 0

:semespaco
echo ERRO_SEM_ESPACO>> "%LOG%"
echo Ha menos de 20 GB livres no disco C.
pause
exit /b 1
:erro
echo ERRO>> "%LOG%"
echo Algo deu errado. Veja a mensagem acima.
pause
exit /b 1
