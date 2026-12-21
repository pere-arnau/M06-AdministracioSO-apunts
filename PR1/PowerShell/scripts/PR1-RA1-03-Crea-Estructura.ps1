<#
.SYNOPSIS
    Crea l'estructura del domini de la demo 3 de la RA1: UO, usuaris, grups AGDLP, carpeta amb permís i GPO.
.DESCRIPTION
    Fa els passos 2 a 6 de la demo 3 de la RA1. Cada bloc comprova si l'objecte ja existeix,
    així el pots tornar a executar sense errors. Els usuaris són a la llista $Usuaris: canvia-la
    pels del teu grup (un per membre, amb les vostres inicials).
.EXAMPLE
    .\PR1-RA1-03-Crea-Estructura.ps1 -WhatIf
    Assaig: diu què crearia. Els passos que depenen d'objectes encara no creats (membres dels grups) poden donar error en l'assaig: és normal.
.EXAMPLE
    .\PR1-RA1-03-Crea-Estructura.ps1
.NOTES
    PR1 · M06 · RA1 · Demo 3 · v1.0 · 18/12/2026. Contrastat amb la documentació oficial, no provat al laboratori.
    S'executa al DC (WS1) com a administrador del domini.
#>
#Requires -RunAsAdministrator
#Requires -Modules ActiveDirectory, GroupPolicy
[CmdletBinding(SupportsShouldProcess)]
param(
    # Les tres UO que es creen a l'arrel del domini
    [string[]] $UO = @('Equips', 'Personal', 'Grups'),
    # Usuaris: nom complet i nom d'inici de sessió (SamAccountName)
    [hashtable[]] $Usuaris = @(
        @{ Nom = 'Anna Puig';  Sam = 'apuig'  },
        @{ Nom = 'Biel Soler'; Sam = 'bsoler' }
    ),
    # AGDLP: grup global (A -> G) i grup de domini local (DL -> P)
    [string] $GrupGlobal = 'GG_Tecnics',
    [string] $GrupLocal  = 'DL_Dades_RW',
    # Carpeta que rep el permís (la P d'AGDLP)
    [string] $Carpeta = 'C:\Dades',
    # GPO que es crea i es vincula a la UO Personal
    [string] $GPO = 'GPO_Personal'
)

$dom  = Get-ADDomain
$arrel = $dom.DistinguishedName          # p. ex. DC=demo,DC=xxx,DC=yyy
$upn  = $dom.DNSRoot                     # p. ex. demo.xxx.yyy
Write-Host "Domini: $upn ($arrel)" -ForegroundColor DarkGray

Write-Host "`n[1/5] Unitats organitzatives" -ForegroundColor Cyan
foreach ($u in $UO) {
    if (Get-ADOrganizationalUnit -Filter "Name -eq '$u'" -SearchBase $arrel -SearchScope OneLevel) {
        Write-Host "    $u ja existeix"
    } else {
        New-ADOrganizationalUnit -Name $u -Path $arrel
        Write-Host "    $u creada"
    }
}

Write-Host "`n[2/5] Usuaris a OU=Personal (la contrasenya no queda escrita enlloc)" -ForegroundColor Cyan
$pw = Read-Host -AsSecureString "Contrasenya inicial dels usuaris"
foreach ($u in $Usuaris) {
    if (Get-ADUser -Filter "SamAccountName -eq '$($u.Sam)'") { Write-Host "    $($u.Sam) ja existeix"; continue }
    New-ADUser -Name $u.Nom -SamAccountName $u.Sam -UserPrincipalName "$($u.Sam)@$upn" `
        -Path "OU=Personal,$arrel" -AccountPassword $pw -Enabled $true
    Write-Host "    $($u.Sam) creat"
}

Write-Host "`n[3/5] Grups i AGDLP: usuaris -> $GrupGlobal -> $GrupLocal" -ForegroundColor Cyan
if (-not (Get-ADGroup -Filter "Name -eq '$GrupGlobal'")) {
    New-ADGroup -Name $GrupGlobal -GroupScope Global -GroupCategory Security -Path "OU=Grups,$arrel"
}
if (-not (Get-ADGroup -Filter "Name -eq '$GrupLocal'")) {
    New-ADGroup -Name $GrupLocal -GroupScope DomainLocal -GroupCategory Security -Path "OU=Grups,$arrel"
}
Add-ADGroupMember -Identity $GrupGlobal -Members ($Usuaris | ForEach-Object { $_.Sam })
Add-ADGroupMember -Identity $GrupLocal  -Members $GrupGlobal

Write-Host "`n[4/5] Carpeta $Carpeta amb permís Modificar per a $GrupLocal" -ForegroundColor Cyan
New-Item -Path $Carpeta -ItemType Directory -Force | Out-Null
if ($PSCmdlet.ShouldProcess($Carpeta, "icacls /grant $($dom.NetBIOSName)\${GrupLocal}:(OI)(CI)M")) {
    icacls $Carpeta /grant "$($dom.NetBIOSName)\${GrupLocal}:(OI)(CI)M" | Out-Null
}

Write-Host "`n[5/5] GPO $GPO vinculada a OU=Personal" -ForegroundColor Cyan
if (-not (Get-GPO -Name $GPO -ErrorAction SilentlyContinue)) {
    New-GPO -Name $GPO | New-GPLink -Target "OU=Personal,$arrel" | Out-Null
} else { Write-Host "    $GPO ja existeix" }

Write-Host "`nCOMPROVACIÓ (el que has de veure):" -ForegroundColor Green
Get-ADOrganizationalUnit -Filter * -SearchBase $arrel -SearchScope OneLevel | Select-Object Name
Get-ADUser -Filter * -SearchBase "OU=Personal,$arrel" | Select-Object Name, SamAccountName, Enabled
Get-ADGroupMember $GrupLocal | Select-Object Name, ObjectClass
icacls $Carpeta
