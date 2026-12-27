@echo off
chcp 65001 >nul
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" (
  echo Создаю виртуальное окружение .venv...
  python -m venv .venv
  .venv\Scripts\python.exe -m pip install -r requirements.txt
)
echo Запускаю FinWise Telegram AI Bot...
.venv\Scripts\python.exe bot.py
pause
