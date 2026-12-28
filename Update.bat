@echo off
setlocal
title Among Huss updater
set "REPO=rohcharrot/among-huss-multiplayer"
set "TMPD=%TEMP%\amonghuss_update_%RANDOM%%RANDOM%"
set "CURL=%SystemRoot%\System32\curl.exe"

rem cmd reads this file while it runs, so work from a copy (the update can replace it)
if /i not "%~1"=="run" (
    copy /y "%~f0" "%TEMP%\amonghuss_updater.bat" >nul
    "%TEMP%\amonghuss_updater.bat" run "%~dp0." %1
)
set "DIR=%~f2"
set "PLAY="
if /i "%~3"=="play" set "PLAY=1"

echo.
echo   AMONG HUSS UPDATER
echo   ------------------
echo   Checking for a new version...
mkdir "%TMPD%" || goto :fail

rem github sends /releases/latest on to /releases/tag/v1.2.3
"%CURL%" -s -m 10 -o nul -w "%%{redirect_url}\r\n" "https://github.com/%REPO%/releases/latest" > "%TMPD%\url.txt"
"%SystemRoot%\System32\findstr.exe" /r /x "https://github.com/%REPO%/releases/tag/v[0-9][0-9.]*" "%TMPD%\url.txt" >nul
if errorlevel 1 (
    echo   Couldnt check for updates. Is the internet on?
    goto :fail
)
set "URL="
set /p URL=<"%TMPD%\url.txt"
set "NEW=%URL:*/releases/tag/=%"
set "OLD="
if exist "%DIR%\version.txt" set /p OLD=<"%DIR%\version.txt"
if "%OLD%"=="%NEW%" (
    echo   U have the newest version, %NEW%.
    goto :end
)

:wait
"%SystemRoot%\System32\tasklist.exe" /fi "imagename eq Among Huss.exe" 2>nul | "%SystemRoot%\System32\find.exe" /i "Among Huss.exe" >nul
if not errorlevel 1 (
    echo   %NEW% is out! Close the game first, then press a key.
    pause >nul
    goto :wait
)

echo   Downloading %NEW%...
"%CURL%" -L --fail -# --retry 2 -o "%TMPD%\new.zip" "https://github.com/%REPO%/releases/download/%NEW%/among-huss-multiplayer.zip"
if errorlevel 1 goto :fail
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'; Expand-Archive -LiteralPath $env:TMPD\new.zip -DestinationPath $env:TMPD\new"
if errorlevel 1 goto :fail
set "SRC=%TMPD%\new\among-huss-multiplayer"
if not exist "%SRC%\data.win" goto :fail
if not exist "%SRC%\Among Huss.exe" goto :fail

echo   Installing...
rem only adds and replaces the game's own files. nothing gets deleted
robocopy "%SRC%" "%DIR%" /e /r:2 /w:1 /xf version.txt /njh /njs /ndl /nfl /np >nul
if errorlevel 8 (
    echo   Some files couldnt be replaced. Close the game and run Update.bat again.
    set "PLAY="
    goto :fail
)
>"%DIR%\version.txt" echo %NEW%
echo.
echo   DONE! U have %NEW% now. Ur save is untouched.
goto :end

:fail
echo.
echo   The update didnt work this time.
if defined PLAY echo   Starting the version u have.

:end
if exist "%TMPD%" rmdir /s /q "%TMPD%"
if defined PLAY (
    start "" /d "%DIR%" "%DIR%\Among Huss.exe"
) else (
    if not defined AMH_NOPAUSE pause
)
exit 0
