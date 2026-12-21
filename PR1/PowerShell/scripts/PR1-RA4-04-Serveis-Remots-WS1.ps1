<#
.SYNOPSIS
    Deixa WS1 preparat per a l'administració remota: Escriptori remot amb NLA, PowerShell Remoting (WinRM) i OpenSSH.
.DESCRIPTION
    Passos 2, 4 (part del servidor) i 5 de la demo 4 de la RA4. Mostra l'estat abans i després,
    perquè l'alumnat vegi què ha canviat. Les proves (mstsc, Enter-PSSession, ssh) es fan des de WC1 i UD1.
.EXAMPLE
    .\PR1-RA4-04-Serveis-Remots-WS1.ps1
.NOTES
    PR1 · M06 · RA4 · Demo 4 · v1.0 · 18/12/2026. Contrastat amb la documentació oficial, no provat al laboratori.
    S'executa a WS1 com a administrador del domini. A Windows Server 2025, OpenSSH Server ja ve instal·lat.
#>
#Requires -RunAsAdministrator
param(
    # Shell per defecte en entrar per SSH
    [string] $ShellSSH = "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"
)
$ts = 'HKLM:\System\CurrentControlSet\Control\Terminal Server'
function Estat {
    Get-Service TermService, WinRM, sshd -ErrorAction SilentlyContinue | Format-Table Name, Status, StartType -AutoSize
    Get-NetTCPConnection -State Listen -LocalPort 22, 3389, 5985 -ErrorAction SilentlyContinue |
        Sort-Object LocalPort -Unique | Format-Table LocalPort, OwningProcess -AutoSize
}
Write-Host "`nABANS" -ForegroundColor Yellow; Estat

Write-Host "`n[1/3] Escriptori remot amb NLA" -ForegroundColor Cyan
Set-ItemProperty $ts -Name fDenyTSConnections -Value 0
Set-ItemProperty "$ts\WinStations\RDP-Tcp" -Name UserAuthentication -Value 1
Enable-NetFirewallRule -Name RemoteDesktop-UserMode-In-TCP, RemoteDesktop-UserMode-In-UDP

Write-Host "`n[2/3] PowerShell Remoting (WinRM, port 5985)" -ForegroundColor Cyan
Enable-PSRemoting -Force -WarningAction SilentlyContinue | Out-Null

Write-Host "`n[3/3] OpenSSH Server (port 22) amb PowerShell com a shell" -ForegroundColor Cyan
if (-not (Get-Service sshd -ErrorAction SilentlyContinue)) {
    Add-WindowsCapability -Online -Name 'OpenSSH.Server~~~~0.0.1.0' | Out-Null
}
Set-Service sshd -StartupType Automatic
Start-Service sshd
if (-not (Get-NetFirewallRule -Name OpenSSH-Server-In-TCP -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -Name OpenSSH-Server-In-TCP -DisplayName 'OpenSSH Server (sshd)' -Enabled True `
        -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22 | Out-Null
}
New-ItemProperty -Path 'HKLM:\SOFTWARE\OpenSSH' -Name DefaultShell -Value $ShellSSH -PropertyType String -Force | Out-Null

Write-Host "`nDESPRÉS (el que has de veure: els tres serveis Running/Automatic i els ports 22, 3389 i 5985)" -ForegroundColor Green
Estat
