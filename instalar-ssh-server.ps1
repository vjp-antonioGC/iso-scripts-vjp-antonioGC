#Requires -RunAsAdministrator
<#
.SYNOPSIS
Instala, configura y habilita el servicio Servidor SSH en Windows.

.DESCRIPTION
Este script instala el componente OpenSSH Server en Windows, habilita el servicio,
configura su inicio automático y ajusta la regla de firewall correspondiente.
Debe ejecutarse con privilegios de administrador.

.PARAMETER Ninguno
No requiere parámetros.

.EXAMPLE
PS C:\> .\instalar-ssh-server.ps1
Instala y habilita el servidor SSH en el sistema.

.NOTES
Autor: Antonio
Repositorio: iso-scripts
Requisitos: Windows 10/11 o Windows Server con soporte para OpenSSH.
#>

Write-Host "=== Instalación y configuración del servidor SSH ===" -ForegroundColor Cyan

# 1. Comprobar si el componente OpenSSH Server está instalado
$sshCapability = Get-WindowsCapability -Online | Where-Object { $_.Name -like 'OpenSSH.Server*' }

if ($sshCapability.State -eq 'Installed') {
    Write-Host "OpenSSH Server ya está instalado." -ForegroundColor Yellow
} else {
    Write-Host "Instalando OpenSSH Server..." -ForegroundColor Green
    Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0
}

# 2. Iniciar y habilitar el servicio sshd
Write-Host "Configurando el servicio sshd..." -ForegroundColor Green
Set-Service -Name sshd -StartupType Automatic
Start-Service -Name sshd

# 3. (Opcional pero recomendado) Iniciar y habilitar el servicio de agente SSH
if (Get-Service -Name ssh-agent -ErrorAction SilentlyContinue) {
    Write-Host "Habilitando el servicio ssh-agent..." -ForegroundColor Green
    Set-Service -Name ssh-agent -StartupType Automatic
    Start-Service -Name ssh-agent
}

# 4. Configurar firewall
Write-Host "Configurando regla de firewall para SSH..." -ForegroundColor Green
if (-not (Get-NetFirewallRule -Name "OpenSSH-Server-In-TCP" -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -Name "OpenSSH-Server-In-TCP" `
        -DisplayName "OpenSSH Server (sshd)" `
        -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22
} else {
    Write-Host "La regla de firewall ya existe." -ForegroundColor Yellow
}

Write-Host "=== Instalación y configuración completadas ===" -ForegroundColor Cyan
