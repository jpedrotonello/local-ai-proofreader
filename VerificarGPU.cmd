@echo off
rem Recompila o corretor, corrige frases de exemplo com o modelo local e mostra se ele roda na placa de video.
cd /d "%~dp0"
del teste.log gpu.log >nul 2>&1
call Instalar.cmd
if errorlevel 1 exit /b 1
echo Testando, aguarde...
start "" /wait CorretorIngles.exe --teste
"%LOCALAPPDATA%\Programs\Ollama\ollama.exe" ps > gpu.log 2>&1
nvidia-smi --query-gpu=name,memory.used,memory.total --format=csv >> gpu.log 2>&1
echo FIM>> gpu.log
type gpu.log
timeout /t 5
