@echo off
rem gets the newest version if there is one, then starts the game
if exist "%~dp0Update.bat" "%~dp0Update.bat" play
start "" /d "%~dp0." "%~dp0Among Huss.exe"
