<#
.SYNOPSIS
    Inventari dels serveis del DC: estat, tipus d'inici, procés (PID), dependències i ordre d'arrencada. No canvia res.
.DESCRIPTION
    Fa la part de consulta de la demo 2 de la RA2 (passos 1, 2, 3 i 5) i en desa una còpia per a la
    documentació. Les accions (aturar, engegar, canviar el tipus d'inici, pas 4) es fan a mà, perquè
    l'alumnat vegi el canvi.
.EXAMPLE
    .\PR1-RA2-02-Inventari-Serveis.ps1
.EXAMPLE
    .\PR1-RA2-02-Inventari-Serveis.ps1 -Informe C:\informes\serveis.txt
.NOTES
    PR1 · M06 · RA2 · Demo 2 · v1.0 · 18/12/2026. Contrastat amb la documentació oficial, no provat al laboratori.
#>
param(
    # Serveis que s'inventarien (noms curts)
    [string[]] $Serveis = @('NTDS', 'DNS', 'DHCPServer', 'Netlogon', 'Kdc', 'W32Time', 'TermService'),
    [string] $Informe = ''
)
if ($Informe) { New-Item -ItemType Directory -Force (Split-Path $Informe) | Out-Null; Start-Transcript -Path $Informe | Out-Null }
function Titol($t) { Write-Host "`n== $t ==" -ForegroundColor Cyan }

Titol 'Estat i tipus d''inici'
Get-Service $Serveis -ErrorAction SilentlyContinue | Format-Table Name, DisplayName, Status, StartType -AutoSize

Titol 'Procés de cada servei (PID i executable)'
$filtre = ($Serveis | ForEach-Object { "Name='$_'" }) -join ' OR '
$wmi = Get-CimInstance Win32_Service -Filter $filtre
$wmi | Format-Table Name, State, StartMode, ProcessId, PathName -AutoSize
"Fixa't: serveis diferents poden tenir el MATEIX PID (comparteixen procés, p. ex. lsass.exe)."

Titol 'Dependències'
foreach ($s in Get-Service $Serveis -ErrorAction SilentlyContinue) {
    $req = ($s.RequiredServices  | ForEach-Object Name) -join ', '
    $dep = ($s.DependentServices | ForEach-Object Name) -join ', '
    "{0,-12} depèn de: {1,-35} en depenen: {2}" -f $s.Name, $req, $dep
}

Titol 'Última arrencada i ordre en què s''han engegat'
"Última arrencada: $((Get-CimInstance Win32_OperatingSystem).LastBootUpTime)"
Get-WinEvent -FilterHashtable @{ LogName = 'System'; ProviderName = 'Service Control Manager'; Id = 7036 } -MaxEvents 200 -ErrorAction SilentlyContinue |
    Where-Object Message -match 'DNS|Active Directory|Netlogon|Kerberos|DHCP' |
    Sort-Object TimeCreated | Select-Object -First 15 |
    Format-Table TimeCreated, Message -Wrap

if ($Informe) { Stop-Transcript | Out-Null; Write-Host "`nInforme desat a $Informe" -ForegroundColor Green }
