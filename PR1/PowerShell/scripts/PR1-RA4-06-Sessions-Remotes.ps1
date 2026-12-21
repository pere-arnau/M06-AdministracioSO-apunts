<#
.SYNOPSIS
    Mostra qui està connectat a l'equip i els últims inicis de sessió remots: qui, quan, de quin tipus i des de quina IP.
.DESCRIPTION
    Passos 5 i 8 de la demo 6 de la RA4 (i pas 7 de la demo 4). Només consulta.
    Tipus d'inici de sessió (esdeveniment 4624): 3 = xarxa (PowerShell Remoting, carpetes), 10 = Escriptori remot.
.EXAMPLE
    .\PR1-RA4-06-Sessions-Remotes.ps1 -Quants 10
.NOTES
    PR1 · M06 · RA4 · Demo 6 · v1.0 · 18/12/2026. Contrastat amb la documentació oficial, no provat al laboratori.
    S'executa a WS1 com a administrador (cal per llegir el registre de Seguretat).
#>
#Requires -RunAsAdministrator
param(
    # Quants inicis de sessió remots es mostren
    [int] $Quants = 8,
    # Tipus que es volen veure (3 = xarxa, 10 = Escriptori remot)
    [int[]] $Tipus = @(3, 10)
)
Write-Host "`n== Sessions obertes ara (qwinsta) ==" -ForegroundColor Cyan
qwinsta

Write-Host "`n== Connexions establertes als ports d'administració ==" -ForegroundColor Cyan
Get-NetTCPConnection -State Established -LocalPort 22, 3389, 5985 -ErrorAction SilentlyContinue |
    Format-Table LocalPort, RemoteAddress -AutoSize

Write-Host "`n== Últims inicis de sessió remots (esdeveniment 4624) ==" -ForegroundColor Cyan
Get-WinEvent -FilterHashtable @{ LogName = 'Security'; Id = 4624 } -MaxEvents 500 |
    Where-Object { $_.Properties[8].Value -in $Tipus } |
    Select-Object -First $Quants TimeCreated,
        @{ n = 'Tipus';  e = { if ($_.Properties[8].Value -eq 10) { '10 RDP' } else { "$($_.Properties[8].Value) xarxa" } } },
        @{ n = 'Usuari'; e = { "$($_.Properties[6].Value)\$($_.Properties[5].Value)" } },
        @{ n = 'Origen'; e = { $_.Properties[18].Value } } |
    Format-Table -AutoSize
