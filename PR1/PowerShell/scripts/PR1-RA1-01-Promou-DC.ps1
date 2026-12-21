<#
.SYNOPSIS
    Instal·la AD DS i DNS a WS1, comprova els requisits i el promou a controlador d'un bosc nou.
.DESCRIPTION
    Fa els passos 3, 4 i 5 de la demo 1 de la RA1:
      1. Install-WindowsFeature: rols AD DS i DNS, amb les consoles.
      2. Test-ADDSForestInstallation: assaig de la promoció (no canvia res).
      3. Install-ADDSForest: promoció. Demana la contrasenya DSRM i reinicia sol.
    Si l'assaig dona error, el script s'atura abans de promoure.
.EXAMPLE
    .\PR1-RA1-01-Promou-DC.ps1 -Domini grup3.xxx.yyy -NetBIOS GRUP3
.EXAMPLE
    .\PR1-RA1-01-Promou-DC.ps1 -Domini grup3.xxx.yyy -NetBIOS GRUP3 -NomesAssaig
.NOTES
    PR1 · M06 · RA1 · Demo 1 · v1.0 · 18/12/2026. Contrastat amb la documentació oficial, no provat al laboratori.
    Abans: PR1-RA1-01-Prepara-Servidor.ps1 (IP fixa, DNS i nom). Fes una instantània de la VM.
#>
#Requires -RunAsAdministrator
param(
    # Nom DNS del domini nou
    [string] $Domini = 'demo.xxx.yyy',
    # Nom curt (NetBIOS), en majúscules, 15 caràcters com a màxim
    [ValidateLength(1, 15)] [string] $NetBIOS = 'DEMO',
    # Només fa la instal·lació dels rols i l'assaig; no promou
    [switch] $NomesAssaig
)

Write-Host "`n[1/3] Instal·lo els rols AD DS i DNS" -ForegroundColor Cyan
$r = Install-WindowsFeature AD-Domain-Services, DNS -IncludeManagementTools
$r | Format-List Success, RestartNeeded, ExitCode
if (-not $r.Success) { throw "La instal·lació dels rols ha fallat." }

Write-Host "`n[2/3] Assaig de la promoció (Test-ADDSForestInstallation)" -ForegroundColor Cyan
Write-Host "    Et demanarà la contrasenya del mode de restauració (DSRM). Apunta-la a la documentació." -ForegroundColor Yellow
$dsrm = Read-Host -AsSecureString "Contrasenya DSRM"
$t = Test-ADDSForestInstallation -DomainName $Domini -DomainNetbiosName $NetBIOS -InstallDns `
        -SafeModeAdministratorPassword $dsrm -WarningAction SilentlyContinue
$t | Format-List Status, Message
if ($t.Status -ne 'Success') { throw "L'assaig no ha anat bé: llegeix el missatge de dalt abans de continuar." }
Write-Host "    L'avís de delegació DNS és normal: la delegació es fa a US1 (demo 2)." -ForegroundColor DarkGray
if ($NomesAssaig) { Write-Host "`nNomés assaig: no promoc el servidor."; return }

Write-Host "`n[3/3] Promoció: bosc i domini $Domini ($NetBIOS)" -ForegroundColor Cyan
Write-Host "    El servidor es reiniciarà sol. Després, entra com a $NetBIOS\Administrador i executa PR1-RA1-Comprova-Domini.ps1" -ForegroundColor Yellow
Install-ADDSForest -DomainName $Domini -DomainNetbiosName $NetBIOS -InstallDns -CreateDnsDelegation:$false `
    -SafeModeAdministratorPassword $dsrm -Force
