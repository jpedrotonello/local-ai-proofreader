@echo off
rem Recompiles the proofreader, corrects sample sentences with the local model and shows whether it runs on the GPU.
cd /d "%~dp0"
del teste.log gpu.log >nul 2>&1
call Instalar.cmd
if errorlevel 1 exit /b 1
echo Testing, please wait...
start "" /wait CorretorIngles.exe --teste
"%LOCALAPPDATA%\Programs\Ollama\ollama.exe" ps > gpu.log 2>&1
nvidia-smi --query-gpu=name,memory.used,memory.total --format=csv >> gpu.log 2>&1
echo DONE>> gpu.log
type gpu.log
timeout /t 5
