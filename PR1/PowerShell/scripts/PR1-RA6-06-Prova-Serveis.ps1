<#
.SYNOPSIS
    Prova des de WC1 tots els serveis de l'escenari (ping, DNS, ports, SMB, HTTP) i en fa una taula OK / FALLA.
.DESCRIPTION
    Pas 4 de la demo 1 i pas 3 de la demo 6 de la RA6. Només fa proves: no canvia res.
    La taula es pot desar en CSV per a la documentació (-Csv).
.EXAMPLE
    .\PR1-RA6-06-Prova-Serveis.ps1
.EXAMPLE
    .\PR1-RA6-06-Prova-Serveis.ps1 -Grup 3 -Csv C:\informes\proves.csv
.NOTES
    PR1 · M06 · RA6 · Demos 1 i 6 · v1.0 · 18/12/2026. Contrastat amb la documentació oficial, no provat al laboratori.
    S'executa a WC1 amb un usuari del domini.
#>
param(
    [ValidateRange(0, 9)] [int] $Grup = 0,
    [string] $ZonaUS1 = 'xxx.yyy',
    [string] $Domini = 'demo.xxx.yyy',
    [string] $Csv = ''
)
$net = "192.168.6$Grup"
# Cada prova: què es prova i un bloc que retorna $true o $false
$proves = @(
    @{ Prova = "US1 respon (ping $net.11)";          Fes = { Test-Connection "$net.11" -Count 1 -Quiet } },
    @{ Prova = "DNS resol us1.$ZonaUS1";              Fes = { [bool](Resolve-DnsName "us1.$ZonaUS1" -ErrorAction SilentlyContinue) } },
    @{ Prova = "DNS resol $Domini";                   Fes = { [bool](Resolve-DnsName $Domini -ErrorAction SilentlyContinue) } },
    @{ Prova = "US1 SSH (port 22)";                   Fes = { (Test-NetConnection "us1.$ZonaUS1" -Port 22 -WarningAction SilentlyContinue).TcpTestSucceeded } },
    @{ Prova = "WS1 SMB (port 445)";                  Fes = { (Test-NetConnection "ws1.$Domini" -Port 445 -WarningAction SilentlyContinue).TcpTestSucceeded } },
    @{ Prova = 'Software$ es pot llegir';             Fes = { Test-Path '\\ws1\Software$' } },
    @{ Prova = "SYSVOL del domini";                   Fes = { Test-Path "\\$Domini\SYSVOL" } },
    @{ Prova = 'Carpeta de VirtualBox';               Fes = { Test-Path '\\VBOXSVR\compartida' } },
    @{ Prova = "HTTP d'arrencada (US4, $net.14)";     Fes = { try { (Invoke-WebRequest "http://$net.14/" -UseBasicParsing -TimeoutSec 5).StatusCode -eq 200 } catch { $false } } }
)
$res = foreach ($p in $proves) {
    $ok = try { [bool](& $p.Fes) } catch { $false }
    [pscustomobject]@{ Prova = $p.Prova; Resultat = $(if ($ok) { 'OK' } else { 'FALLA' }) }
}
$res | Format-Table -AutoSize
"{0} de {1} proves correctes." -f @($res | Where-Object Resultat -eq 'OK').Count, $res.Count
if ($Csv) { $res | Export-Csv $Csv -NoTypeInformation -Encoding UTF8; "Desat a $Csv" }
