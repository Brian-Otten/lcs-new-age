@echo off
node "%~dp0tool\play.mjs" --editor
if errorlevel 1 pause
