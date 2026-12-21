@echo off
cd /d "%~dp0"
echo Iniciando MyHouse... (nao feche esta janela enquanto joga)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0server.ps1"
