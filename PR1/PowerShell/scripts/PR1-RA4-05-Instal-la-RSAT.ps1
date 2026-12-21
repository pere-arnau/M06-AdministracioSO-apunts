<#
.SYNOPSIS
    Instal·la a WC1 (Windows 11) les RSAT que calen al PR1 i comprova que els mòduls hi són.
.DESCRIPTION
    Passos 2, 3 i 4 de la demo 5 de la RA4. Les RSAT es baixen de Windows Update:
    WC1 ha de tenir Internet (adaptador NAT). Cada una pot trigar uns minuts.
.EXAMPLE
    .\PR1-RA4-05-Instal-la-RSAT.ps1
.NOTES
    PR1 · M06 · RA4 · Demo 5 · v1.0 · 18/12/2026. Contrastat amb la documentació oficial, no provat al laboratori.
    S'executa a WC1 com a administrador (local o del domini). Windows 11 Pro o Enterprise.
#>
#Requires -RunAsAdministrator
param(
    [string[]] $Eines = @(
        'Rsat.ActiveDirectory.DS-LDS.Tools~~~~0.0.1.0',   # dsa.msc i mòdul ActiveDirectory
        'Rsat.Dns.Tools~~~~0.0.1.0',                      # dnsmgmt.msc i mòdul DnsServer
        'Rsat.GroupPolicy.Management.Tools~~~~0.0.1.0',   # gpmc.msc i mòdul GroupPolicy
        'Rsat.ServerManager.Tools~~~~0.0.1.0'             # Server Manager
    )
)
Write-Host "`n[1/3] Estat actual" -ForegroundColor Cyan
Get-WindowsCapability -Online -Name 'Rsat*' | Where-Object Name -in $Eines | Format-Table Name, State -AutoSize

Write-Host "`n[2/3] Instal·lació (pot trigar)" -ForegroundColor Cyan
foreach ($e in $Eines) {
    if ((Get-WindowsCapability -Online -Name $e).State -eq 'Installed') { Write-Host "    $e ja hi és"; continue }
    Write-Host "    Instal·lant $e ..."
    Add-WindowsCapability -Online -Name $e | Out-Null
}

Write-Host "`n[3/3] COMPROVACIÓ (el que has de veure: Installed i els tres mòduls)" -ForegroundColor Green
Get-WindowsCapability -Online -Name 'Rsat*' | Where-Object State -eq Installed | Select-Object Name
Get-Module -ListAvailable ActiveDirectory, DnsServer, GroupPolicy | Select-Object Name, Version
