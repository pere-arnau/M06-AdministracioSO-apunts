<#
.SYNOPSIS
    Configura la xarxa de WC1, comprova que troba el domini i l'hi uneix.
.DESCRIPTION
    Fa els passos 1, 2 i 3 de la demo 5 de la RA1:
      1. IP fixa 192.168.6X.20/24 a la Host-Only i DNS = el DC (192.168.6X.10).
      2. Comprova que resol el domini i que arriba al port LDAP (389) del DC. Si no, s'atura.
      3. Uneix l'equip al domini (demana la contrasenya de l'administrador del domini) i reinicia.
.EXAMPLE
    .\PR1-RA1-05-Uneix-Client.ps1 -Grup 3 -Domini grup3.xxx.yyy -Usuari GRUP3\Administrador
.NOTES
    PR1 · M06 · RA1 · Demo 5 · v1.0 · 18/12/2026. Contrastat amb la documentació oficial, no provat al laboratori.
    S'executa a WC1 (Windows 11 Pro o Enterprise; la Home no es pot unir a un domini), com a administrador local.
#>
#Requires -RunAsAdministrator
[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateRange(0, 9)] [int] $Grup = 0,
    [string] $Domini = 'demo.xxx.yyy',
    [string] $Usuari = 'DEMO\Administrador',
    # Últim número de la IP del client (WC1 = 20)
    [int] $Final = 20,
    # Nom de l'adaptador de la Host-Only. Buit = el que no té porta d'enllaç
    [string] $Adaptador = '',
    [ValidateRange(22, 25)] [int] $Prefix = 24
)
$ip = "192.168.6$Grup.$Final"; $dc = "192.168.6$Grup.10"

Write-Host "`n[1/3] Xarxa: $ip/$Prefix, DNS $dc" -ForegroundColor Cyan
if (-not $Adaptador) {
    $c = Get-NetIPConfiguration | Where-Object { -not $_.IPv4DefaultGateway }
    if (@($c).Count -ne 1) { Get-NetAdapter | Format-Table Name, Status, MacAddress; throw "Indica l'adaptador amb -Adaptador ""<nom>""." }
    $Adaptador = $c.InterfaceAlias
}
Set-NetIPInterface -InterfaceAlias $Adaptador -Dhcp Disabled
Get-NetIPAddress -InterfaceAlias $Adaptador -AddressFamily IPv4 -ErrorAction SilentlyContinue | Remove-NetIPAddress -Confirm:$false -ErrorAction SilentlyContinue
New-NetIPAddress -InterfaceAlias $Adaptador -IPAddress $ip -PrefixLength $Prefix | Out-Null
Set-DnsClientServerAddress -InterfaceAlias $Adaptador -ServerAddresses $dc

Write-Host "`n[2/3] Troba el domini?" -ForegroundColor Cyan
$dns  = Resolve-DnsName $Domini -ErrorAction SilentlyContinue
$ldap = Test-NetConnection $dc -Port 389 -WarningAction SilentlyContinue
"    DNS resol $Domini : $([bool]$dns)"
"    Port 389 (LDAP) del DC obert : $($ldap.TcpTestSucceeded)"
if (-not $dns -or -not $ldap.TcpTestSucceeded) { throw "El client no troba el domini: revisa el DNS de l'adaptador i que WS1 estigui engegat." }

Write-Host "`n[3/3] Unió al domini $Domini (reinicia en acabar)" -ForegroundColor Cyan
Add-Computer -DomainName $Domini -Credential $Usuari -Restart
