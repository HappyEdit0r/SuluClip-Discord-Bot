@echo off
setlocal
title SuluClip Discord Bot - setup
cd /d "%~dp0"
echo.
echo   SuluClip Discord Bot - setup for this computer
echo   ------------------------------------------------
echo.
net session >nul 2>&1
if not errorlevel 1 (
  echo   Please don't run this as administrator: the database refuses that.
  echo   Close this window and double-click SETUP-WINDOWS.bat.
  goto bad
)
call :node
if errorlevel 1 (
  echo   This needs Node.js 22.12 or newer. It isn't on this computer.
  where winget >nul 2>&1
  if errorlevel 1 (
    echo   Get "LTS" from https://nodejs.org , install it, and run this again.
    goto bad
  )
  choice /c YN /m "  Install Node.js LTS now"
  if errorlevel 2 goto bad
  winget install --id OpenJS.NodeJS.LTS -e --accept-source-agreements --accept-package-agreements
  set "PATH=%ProgramFiles%\nodejs;%PATH%"
  call :node
  if errorlevel 1 (
    echo   Node.js is installed. Close this window and run SETUP-WINDOWS.bat again.
    goto bad
  )
)
for /f %%v in ('node -v') do echo   Node.js %%v
echo   Getting the parts. This takes a minute or two...
call npm ci --no-audit --no-fund
if errorlevel 1 (
  echo   That didn't work. Is the internet on? Run this again.
  goto bad
)
call npm run build
if errorlevel 1 goto bad
node scripts\make-env.mjs
if errorlevel 1 goto bad
echo.
echo   Checking with Discord...
call npm run --silent check-setup
echo.
echo   When every line says [ok], double-click START-BOT.bat.
echo   Otherwise fix what it says, then run this again.
echo.
pause
exit /b 0

:node
where node >nul 2>&1
if errorlevel 1 exit /b 1
node -e "const [a,b]=process.versions.node.split('.').map(Number);process.exit(a>22||(a===22&&b>=12)?0:1)"
exit /b %errorlevel%

:bad
echo.
pause
exit /b 1
