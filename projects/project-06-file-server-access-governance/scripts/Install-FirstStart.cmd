@echo off
rem Runs during Windows setup. Makes a one-time startup service: scheduled tasks wait until the first sign-in, services do not.
sc.exe create P06First start= auto DisplayName= "P06 First start" binPath= "C:\Windows\System32\cmd.exe /c start /b powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\Q032\Start-P06Guest.ps1"
