<#
.SYNOPSIS
    Prepara WS1 abans de promoure'l: IP fixa i DNS a la Host-Only, i nom definitiu.
.DESCRIPTION
    Fa el pas 2 de la demo 1 de la RA1:
      1. Busca l'adaptador de la Host-Only (o fa servir el que li diguis).
      2. Hi posa la IP fixa 192.168.6X.10/24 i el DNS apuntant a si mateix.
      3. Canvia el nom de l'equip i reinicia.
    Canvia NOMÉS els paràmetres del principi. Prova-ho primer amb -WhatIf.
.EXAMPLE
    .\PR1-RA1-01-Prepara-Servidor.ps1 -Grup 3 -NomEquip WS1 -WhatIf
.EXAMPLE
    .\PR1-RA1-01-Prepara-Servidor.ps1 -Grup 3 -NomEquip WS1 -Adaptador "Ethernet 2"
.NOTES
    PR1 · M06 · RA1 · Demo 1 · v1.0 · 18/12/2026. Contrastat amb la documentació oficial, no provat al laboratori.
    S'executa a WS1, en un PowerShell com a administrador.
#>
#Requires -RunAsAdministrator
[CmdletBinding(SupportsShouldProcess)]
param(
    # Número de grup (X). La Host-Only és 192.168.6X.0
    [ValidateRange(0, 9)] [int] $Grup = 0,
    # Nom definitiu del servidor
    [string] $NomEquip = 'WS1-DEMO',
    # Nom de l'adaptador de la Host-Only (columna Name de Get-NetAdapter). Buit = el busca sol
    [string] $Adaptador = '',
    # Màscara en bits (de 22 a 25 segons l'esquema)
    [ValidateRange(22, 25)] [int] $Prefix = 24
)

$ip = "192.168.6$Grup.10"

Write-Host "`n[1/3] Busco l'adaptador de la Host-Only" -ForegroundColor Cyan
if (-not $Adaptador) {
    # La Host-Only de VirtualBox és la que NO té porta d'enllaç (la NAT sí que en té)
    $candidats = Get-NetIPConfiguration | Where-Object { -not $_.IPv4DefaultGateway }
    if (@($candidats).Count -ne 1) {
        Get-NetAdapter | Format-Table Name, InterfaceDescription, Status, MacAddress
        throw "No sé quin adaptador és la Host-Only. Torna-ho a executar amb -Adaptador ""<nom>"" (columna Name)."
    }
    $Adaptador = $candidats.InterfaceAlias
}
Write-Host "    Adaptador: $Adaptador"

Write-Host "`n[2/3] IP fixa $ip/$Prefix i DNS $ip" -ForegroundColor Cyan
# Si tenia DHCP, el desactivem i esborrem l'adreça que tenia
Set-NetIPInterface -InterfaceAlias $Adaptador -Dhcp Disabled
Get-NetIPAddress -InterfaceAlias $Adaptador -AddressFamily IPv4 -ErrorAction SilentlyContinue |
    Remove-NetIPAddress -Confirm:$false -ErrorAction SilentlyContinue
New-NetIPAddress -InterfaceAlias $Adaptador -IPAddress $ip -PrefixLength $Prefix | Out-Null
# El DNS apunta a si mateix: serà el servidor DNS del domini
Set-DnsClientServerAddress -InterfaceAlias $Adaptador -ServerAddresses $ip
Get-NetIPConfiguration -InterfaceAlias $Adaptador | Format-List InterfaceAlias, IPv4Address, DNSServer

Write-Host "`n[3/3] Nom de l'equip: $env:COMPUTERNAME -> $NomEquip" -ForegroundColor Cyan
if ($env:COMPUTERNAME -ne $NomEquip) {
    Write-Host "    L'equip es reiniciarà. Després comprova-ho amb: hostname ; Get-NetIPConfiguration" -ForegroundColor Yellow
    Rename-Computer -NewName $NomEquip -Restart
} else {
    Write-Host "    Ja es diu ${NomEquip}: no cal reiniciar."
}
