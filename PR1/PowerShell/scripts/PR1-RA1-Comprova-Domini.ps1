<#
.SYNOPSIS
    Revisió del domini, sense canviar res: dades del domini i del bosc, SRV, UO, usuaris, grups, equips i les tres cerques de f.1.
.DESCRIPTION
    Serveix per comprovar les demos 1 a 5 de la RA1 i per a la documentació (pots desar la sortida
    amb -Informe). Només fa consultes (Get-...): es pot executar tantes vegades com calgui.
.EXAMPLE
    .\PR1-RA1-Comprova-Domini.ps1
.EXAMPLE
    .\PR1-RA1-Comprova-Domini.ps1 -Informe C:\informes\domini.txt
.NOTES
    PR1 · M06 · RA1 · Demos 1, 3 i 5 · v1.0 · 18/12/2026. Contrastat amb la documentació oficial, no provat al laboratori.
    S'executa al DC (WS1) o a WC1 amb les RSAT.
#>
#Requires -Modules ActiveDirectory
param(
    # Fitxer on es desa una còpia de la sortida (opcional)
    [string] $Informe = ''
)
if ($Informe) { New-Item -ItemType Directory -Force (Split-Path $Informe) | Out-Null; Start-Transcript -Path $Informe | Out-Null }

$dom = Get-ADDomain
function Titol($t) { Write-Host "`n== $t ==" -ForegroundColor Cyan }

Titol 'Domini i bosc'
$dom | Format-List DNSRoot, NetBIOSName, DomainMode, PDCEmulator
Get-ADForest | Format-List ForestMode, SchemaMaster, GlobalCatalogs

Titol 'Registres SRV del domini (els crea Netlogon)'
Resolve-DnsName -Type SRV "_ldap._tcp.dc._msdcs.$($dom.DNSRoot)" -ErrorAction Continue |
    Where-Object Type -eq SRV | Select-Object Name, NameTarget, Port

Titol 'Unitats organitzatives'
Get-ADOrganizationalUnit -Filter * | Select-Object Name, DistinguishedName | Format-Table -AutoSize

Titol 'Usuaris creats per a l''empresa (fora de Users)'
Get-ADUser -Filter * | Where-Object DistinguishedName -notlike '*CN=Users,*' |
    Select-Object Name, SamAccountName, Enabled | Format-Table -AutoSize

Titol 'f.1 (i) Administradors del domini (SID acabat en -512)'
Get-ADGroupMember -Identity "$($dom.DomainSID.Value)-512" | Select-Object Name, SamAccountName

Titol 'f.1 (ii) Grups creats per a l''empresa (UO Grups)'
Get-ADGroup -Filter * -SearchBase "OU=Grups,$($dom.DistinguishedName)" -ErrorAction Continue |
    Select-Object Name, GroupScope | Format-Table -AutoSize

Titol 'f.1 (iii) Equips membres del domini'
Get-ADComputer -Filter * -Properties OperatingSystem, LastLogonDate |
    Select-Object Name, OperatingSystem, LastLogonDate | Format-Table -AutoSize

Titol 'GPO i on estan vinculades'
if (Get-Module -ListAvailable GroupPolicy) {
    Get-GPO -All | Select-Object DisplayName, GpoStatus | Format-Table -AutoSize
}

if ($Informe) { Stop-Transcript | Out-Null; Write-Host "`nInforme desat a $Informe" -ForegroundColor Green }
