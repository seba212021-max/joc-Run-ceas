@echo off
title Zori
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Proiect\pachet-acasa\joc.ps1" instaleaza
if errorlevel 1 pause
