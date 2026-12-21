<#
.SYNOPSIS
    Prepara la distribució de programari amb GPO: carpeta C:\Software, el .msi, el recurs ocult Software$ i WC1 a la UO Equips.
.DESCRIPTION
    Fa els passos 1 i 3 de la demo 4 de la RA1. La GPO (passos 2, 4 i 5) es fa amb la consola
    gpmc.msc, perquè és on l'alumnat veu el paquet assignat a la configuració de l'equip.
.EXAMPLE
    .\PR1-RA1-04-Comparteix-Software.ps1 -Client WC1
.NOTES
    PR1 · M06 · RA1 · Demo 4 · v1.0 · 18/12/2026. Contrastat amb la documentació oficial, no provat al laboratori.
    S'executa al DC (WS1) com a administrador del domini. Abans, baixa el .msi de 7-Zip (x64) a Baixades.
#>
#Requires -RunAsAdministrator
#Requires -Modules ActiveDirectory
[CmdletBinding(SupportsShouldProcess)]
param(
    [string] $Carpeta = 'C:\Software',
    # El $ final amaga el recurs de la llista de l'Explorador
    [string] $Recurs = 'Software$',
    # Patró del .msi a la carpeta Baixades
    [string] $Msi = '7z*-x64.msi',
    # Nom del client que es mou a la UO Equips (buit = no en mou cap)
    [string] $Client = 'WC1-DEMO'
)

Write-Host "`n[1/3] Carpeta $Carpeta i paquet .msi" -ForegroundColor Cyan
New-Item -Path $Carpeta -ItemType Directory -Force | Out-Null
$f = Get-ChildItem "$env:USERPROFILE\Downloads\$Msi" -ErrorAction SilentlyContinue | Select-Object -First 1
if ($f) { Copy-Item $f.FullName (Join-Path $Carpeta '7z-x64.msi') -Force }
else    { Write-Warning "No trobo $Msi a Baixades: copia'l a mà a $Carpeta\7z-x64.msi" }

Write-Host "`n[2/3] Recurs compartit $Recurs (lectura per als usuaris autenticats)" -ForegroundColor Cyan
if (-not (Get-SmbShare -Name $Recurs -ErrorAction SilentlyContinue)) {
    # S-1-5-11 = Usuaris autenticats (funciona en qualsevol idioma de Windows)
    $autenticats = (New-Object System.Security.Principal.SecurityIdentifier 'S-1-5-11').Translate([System.Security.Principal.NTAccount]).Value
    New-SmbShare -Name $Recurs -Path $Carpeta -ReadAccess $autenticats | Out-Null
} else { Write-Host "    $Recurs ja existeix" }

if ($Client) {
    Write-Host "`n[3/3] Moc $Client a la UO Equips" -ForegroundColor Cyan
    $ou = "OU=Equips,$((Get-ADDomain).DistinguishedName)"
    Get-ADComputer $Client | Move-ADObject -TargetPath $ou
}

Write-Host "`nCOMPROVACIÓ (el que has de veure):" -ForegroundColor Green
Get-SmbShare -Name $Recurs | Format-List Name, Path
Get-SmbShareAccess -Name $Recurs | Select-Object AccountName, AccessRight
Get-ChildItem $Carpeta | Select-Object Name, Length
if ($Client) { Get-ADComputer $Client | Select-Object Name, DistinguishedName }
Write-Host "Ruta per a la GPO (sempre UNC, mai C:\): \\$($env:COMPUTERNAME)\$Recurs\7z-x64.msi" -ForegroundColor Yellow
