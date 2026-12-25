@echo off
setlocal
title SuluClip Discord Bot
cd /d "%~dp0"
if not exist .env goto setup
if not exist dist\index.js goto setup
echo.
echo   The bot is starting. Keep this window open: the bot is online while it is.
echo   To stop it, press Ctrl+C.
echo.
node --env-file=.env dist\index.js
echo.
echo   The bot has stopped.
pause
exit /b 0

:setup
echo.
echo   Run SETUP-WINDOWS.bat first.
echo.
pause
exit /b 1
