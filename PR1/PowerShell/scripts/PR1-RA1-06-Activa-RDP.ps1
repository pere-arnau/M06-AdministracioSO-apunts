<#
.SYNOPSIS
    Activa l'Escriptori remot a WS1 amb NLA, obre el tallafoc i deixa entrar els usuaris indicats.
.DESCRIPTION
    Pas 6 de la demo 6 de la RA1 (i base del pas 2 de la demo 4 de la RA4).
.EXAMPLE
    .\PR1-RA1-06-Activa-RDP.ps1 -Usuaris apuig, bsoler
.NOTES
    PR1 · M06 · RA1 · Demo 6 · v1.0 · 18/12/2026. Contrastat amb la documentació oficial, no provat al laboratori.
    S'executa al DC com a administrador del domini. Al DC, el grup és el del domini «Remote Desktop Users» (Builtin).
#>
#Requires -RunAsAdministrator
[CmdletBinding(SupportsShouldProcess)]
param(
    # Usuaris del domini que podran entrar per Escriptori remot
    [string[]] $Usuaris = @('apuig', 'bsoler')
)
$ts = 'HKLM:\System\CurrentControlSet\Control\Terminal Server'

Write-Host "`n[1/3] Activo l'Escriptori remot amb NLA" -ForegroundColor Cyan
Set-ItemProperty $ts -Name fDenyTSConnections -Value 0                       # 0 = connexions permeses
Set-ItemProperty "$ts\WinStations\RDP-Tcp" -Name UserAuthentication -Value 1  # 1 = NLA obligatòria

Write-Host "`n[2/3] Obro el tallafoc (regles del grup Escriptori remot)" -ForegroundColor Cyan
Enable-NetFirewallRule -Name RemoteDesktop-UserMode-In-TCP, RemoteDesktop-UserMode-In-UDP

Write-Host "`n[3/3] Afegeixo $($Usuaris -join ', ') al grup Usuaris d'Escriptori remot" -ForegroundColor Cyan
# S-1-5-32-555 = Remote Desktop Users, en qualsevol idioma
Add-ADGroupMember -Identity 'S-1-5-32-555' -Members $Usuaris

Write-Host "`nCOMPROVACIÓ (el que has de veure):" -ForegroundColor Green
"fDenyTSConnections = $((Get-ItemProperty $ts).fDenyTSConnections)   (ha de ser 0)"
"UserAuthentication = $((Get-ItemProperty "$ts\WinStations\RDP-Tcp").UserAuthentication)   (ha de ser 1)"
Get-NetFirewallRule -Name RemoteDesktop-UserMode-In-* | Select-Object Name, Enabled
Get-ADGroupMember 'S-1-5-32-555' | Select-Object Name
