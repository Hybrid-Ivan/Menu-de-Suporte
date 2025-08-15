@echo off
title Menu de Suporte
color 0A
setlocal enabledelayedexpansion

:: --------------------------------------------------------
:: Verifica se está rodando como administrador
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Solicitando permissao de administrador...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

:: --------------------------------------------------------
:MENU
cls
echo ========================================
echo         MENU DE SUPORTE TECNICO
echo ========================================
echo 1  - Systeminfo
echo 2  - DISM / Restorehealth
echo 3  - Limpar Arquivos Temporarios
echo 4  - Verificar Memoria (Diagnostico)
echo 5  - Limpar Cache DNS
echo 6  - Reiniciar Servicos de Rede
echo 7  - Ver Logs de Eventos
echo 8  - Remover Programas
echo 9  - Reiniciar PC
echo 10 - Analise e Relatorio de Saude
echo 11 - Abrir PowerShell
echo 12 - Verificar e corrigir arquivos SFC
echo 13 - Analise Disco (HDD/SSD)
echo 14 - Atualizar Windows + Programas
echo 0  - Sair
echo ========================================
echo                 Criado por Ivan Munguambe - IT Specialist
echo ========================================
set /p op="Escolha uma opcao: "

if "%op%"=="1" goto SYSINFO
if "%op%"=="2" goto DISM
if "%op%"=="3" goto LIMPARTEMP
if "%op%"=="4" goto MEMTEST
if "%op%"=="5" goto CLEARDNS
if "%op%"=="6" goto REDE
if "%op%"=="7" goto EVENTLOG
if "%op%"=="8" goto REMOVER
if "%op%"=="9" goto REINICIAR
if "%op%"=="10" goto HEALTHREPORT
if "%op%"=="11" goto POWERSHELL
if "%op%"=="12" goto SFC
if "%op%"=="13" goto DISKDIAG
if "%op%"=="14" goto UPDATE_ALL
if "%op%"=="0" exit
goto MENU

:: --------------------------------------------------------
:SYSINFO
cls
systeminfo
pause
goto MENU

:DISM
cls
DISM.exe /Online /Cleanup-image /Restorehealth
pause
goto MENU

:LIMPARTEMP
cls
del /q /f /s "%TEMP%\*"
del /q /f /s "C:\Windows\Temp\*"
echo Arquivos temporarios limpos.
pause
goto MENU

:MEMTEST
cls
mdsched.exe
echo Reinicie o computador para iniciar o teste de memoria.
pause
goto MENU

:CLEARDNS
cls
ipconfig /flushdns
echo Cache DNS limpo.
pause
goto MENU

:REDE
cls
net stop "DHCP Client"
net start "DHCP Client"
net stop "DNS Client"
net start "DNS Client"
net stop "Network Connections"
net start "Network Connections"
echo Servicos de rede reiniciados.
pause
goto MENU

:EVENTLOG
cls
wevtutil qe System /c:10 /f:text
pause
goto MENU

:REMOVER
cls
start appwiz.cpl
pause
goto MENU

:REINICIAR
cls
shutdown /r /t 0
goto MENU

:POWERSHELL
cls
start powershell
pause
goto MENU

:SFC
cls
sfc /scannow
pause
goto MENU

:DISKDIAG
cls
wmic diskdrive get status,model,serialnumber
pause
goto MENU

:UPDATE_ALL
cls
echo *** Atualizando Windows + Programas ***

:: Atualizacao do Windows via PSWindowsUpdate (escopo usuario)
powershell -NoProfile -ExecutionPolicy Bypass -Command "Install-Module PSWindowsUpdate -Scope CurrentUser -Force -Confirm:$false; Import-Module PSWindowsUpdate; Install-WindowsUpdate -AcceptAll -IgnoreReboot"

:: Atualizacao de programas via winget
winget upgrade --all --accept-source-agreements --accept-package-agreements

echo.
echo Todas as atualizacoes concluídas.
pause
goto MENU

:HEALTHREPORT
cls
echo Gerando relatorio de saude do PC...

:: Criar pasta com data/hora
for /f "tokens=1-4 delims=/ " %%a in ('date /t') do set Data=%%d-%%b-%%c
for /f "tokens=1-2 delims=: " %%a in ("%time%") do set Hora=%%a-%%b
set PastaRelatorio=%USERPROFILE%\Documents\Relatorio_PC_%Data%_%Hora%
md "%PastaRelatorio%" >nul 2>&1

:: Gerar relatórios
powercfg /energy /output "%PastaRelatorio%\energy-report.html" /duration 60
systeminfo > "%PastaRelatorio%\systeminfo.txt"
wevtutil qe System /c:10 /f:text > "%PastaRelatorio%\eventos.txt"
wmic diskdrive get status,model,size > "%PastaRelatorio%\disco.txt"
sfc /scannow > "%PastaRelatorio%\sfc.txt"

:: Compactar em ZIP
powershell -Command "Compress-Archive -Path '%PastaRelatorio%\*' -DestinationPath '%PastaRelatorio%.zip' -Force"

echo.
echo Relatorio completo gerado em:
echo %PastaRelatorio%.zip
pause
goto MENU
