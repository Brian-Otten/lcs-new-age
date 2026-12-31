@echo off
node "%~dp0tool\play.mjs" --saves --open
if errorlevel 1 pause
