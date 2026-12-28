@echo off
setlocal
title Among Huss updater
set "REPO=rohcharrot/among-huss-multiplayer"
set "DIR=%~dp0"
set "TMPD=%TEMP%\amonghuss_update_%RANDOM%%RANDOM%"

rem cmd reads this file while it runs, so work from a copy (the update can replace it)
if /i not "%~1"=="run" (
    copy /y "%~f0" "%TEMP%\amonghuss_updater.bat" >nul
    "%TEMP%\amonghuss_updater.bat" run "%~dp0."
)
set "DIR=%~f2"

echo.
echo   AMONG HUSS UPDATER
echo   ------------------
set "GH="
where gh >nul 2>nul && set "GH=gh"
if not defined GH if exist "%ProgramFiles%\GitHub CLI\gh.exe" set "GH=%ProgramFiles%\GitHub CLI\gh.exe"
if not defined GH (
    echo.
    echo   U need GitHub's tool first, because the game is in a private repo.
    echo   Open a terminal, type this, then run Update.bat again:
    echo.
    echo       winget install GitHub.cli
    echo.
    goto :end
)
"%GH%" auth status >nul 2>nul
if errorlevel 1 (
    echo   U need to log in to GitHub once. Follow the steps below.
    echo.
    "%GH%" auth login --web --hostname github.com --git-protocol https
    if errorlevel 1 goto :fail
)

set "NEW="
for /f "delims=" %%v in ('call "%GH%" api "repos/%REPO%/commits/main" --jq .sha 2^>nul') do set "NEW=%%v"
echo %NEW%| "%SystemRoot%\System32\findstr.exe" /r /x "[0-9a-f][0-9a-f]*" >nul
if errorlevel 1 (
    echo.
    echo   Couldnt open the repo. Check ur internet, and make sure u got invited
    echo   and accepted the invite: https://github.com/%REPO%
    goto :fail
)
set "OLD="
if exist "%DIR%\version.txt" set /p OLD=<"%DIR%\version.txt"
if "%OLD%"=="%NEW%" (
    echo   U already have the newest version.
    goto :end
)

:wait
"%SystemRoot%\System32\tasklist.exe" /fi "imagename eq Among Huss.exe" 2>nul | "%SystemRoot%\System32\find.exe" /i "Among Huss.exe" >nul
if not errorlevel 1 (
    echo   Close the game first, then press a key.
    pause >nul
    goto :wait
)

echo   Downloading the new version...
mkdir "%TMPD%" || goto :fail
"%GH%" api "repos/%REPO%/zipball/%NEW%" > "%TMPD%\new.zip"
if errorlevel 1 goto :fail
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; Expand-Archive -LiteralPath $env:TMPD\new.zip -DestinationPath $env:TMPD\new"
if errorlevel 1 goto :fail
set "SRC="
for /d %%d in ("%TMPD%\new\*") do set "SRC=%%d"
if not defined SRC goto :fail
if not exist "%SRC%\data.win" goto :fail

echo   Installing...
rem only adds and replaces the game's own files. nothing gets deleted
robocopy "%SRC%" "%DIR%" /e /r:2 /w:1 /njh /njs /ndl /nfl /np >nul
if errorlevel 8 goto :fail
>"%DIR%\version.txt" echo %NEW%
echo.
echo   DONE! U have the newest version. Ur save is untouched.
goto :end

:fail
echo.
echo   The update didnt work. If it stopped while installing, run this again.

:end
if exist "%TMPD%\new.zip" rmdir /s /q "%TMPD%"
if not defined AMH_NOPAUSE pause
exit 0
