@echo off
powershell -NoProfile -ExecutionPolicy Bypass -NoExit -Command "& '%~dp0Script 4 Move Unity and Godot.ps1'; & '%~dp0Script 2 CREATE Lockdown.ps1'"
