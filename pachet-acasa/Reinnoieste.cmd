@echo off
title Zori
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Proiect\pachet-acasa\joc.ps1" reinnoieste
if errorlevel 1 pause
