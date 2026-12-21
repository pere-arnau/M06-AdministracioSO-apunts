<#
.SYNOPSIS
    Deixa el recurs Software$ de WS1 amb el mínim privilegi (compartició i NTFS) i mostra els permisos abans i després.
.DESCRIPTION
    Pas 3 de la demo 4 de la RA6:
      - Compartició: Usuaris autenticats = Lectura, Administradors = Control total, Everyone fora.
      - NTFS: Usuaris autenticats = Lectura i execució, heretat per fitxers i subcarpetes.
    Es fan servir SID perquè funcioni amb Windows en català, castellà o anglès.
.EXAMPLE
    .\PR1-RA6-04-Ajusta-Software.ps1 -WhatIf
.NOTES
    PR1 · M06 · RA6 · Demo 4 · v1.0 · 18/12/2026. Contrastat amb la documentació oficial, no provat al laboratori.
    S'executa a WS1 com a administrador. El recurs es crea a la demo 4 de la RA1 (o amb PR1-RA1-04-Comparteix-Software.ps1).
#>
#Requires -RunAsAdministrator
[CmdletBinding(SupportsShouldProcess)]
param(
    [string] $Recurs = 'Software$'
)
function Nom($sid) { (New-Object System.Security.Principal.SecurityIdentifier $sid).Translate([System.Security.Principal.NTAccount]).Value }
$autenticats = Nom 'S-1-5-11'       # Usuaris autenticats
$admins      = Nom 'S-1-5-32-544'   # Administradors
$tothom      = Nom 'S-1-1-0'        # Everyone / Tothom
$carpeta = (Get-SmbShare -Name $Recurs).Path

function Mostra {
    Get-SmbShareAccess -Name $Recurs | Format-Table AccountName, AccessControlType, AccessRight -AutoSize
    icacls $carpeta
}
Write-Host "`nABANS" -ForegroundColor Yellow; Mostra

Write-Host "`n[1/2] Permisos de compartició" -ForegroundColor Cyan
Grant-SmbShareAccess  -Name $Recurs -AccountName $autenticats -AccessRight Read -Force | Out-Null
Grant-SmbShareAccess  -Name $Recurs -AccountName $admins      -AccessRight Full -Force | Out-Null
if (Get-SmbShareAccess -Name $Recurs | Where-Object AccountName -eq $tothom) {
    Revoke-SmbShareAccess -Name $Recurs -AccountName $tothom -Force | Out-Null
}

Write-Host "`n[2/2] Permisos NTFS de $carpeta" -ForegroundColor Cyan
if ($PSCmdlet.ShouldProcess($carpeta, 'icacls /grant *S-1-5-11:(OI)(CI)RX')) {
    icacls $carpeta /grant '*S-1-5-11:(OI)(CI)RX' | Out-Null
}

Write-Host "`nDESPRÉS (el que has de veure: autenticats Read, administradors Full, sense Everyone)" -ForegroundColor Green
Mostra
