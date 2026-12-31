@echo off
node "%~dp0tool\play.mjs" --editor --open
if errorlevel 1 pause
