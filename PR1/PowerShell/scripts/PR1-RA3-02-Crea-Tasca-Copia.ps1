<#
.SYNOPSIS
    Crea el guió de còpia de la configuració i la tasca programada que l'executa (o ho esborra tot amb -Esborra).
.DESCRIPTION
    Pas 1 i pas 5 de la demo 2 de la RA3:
      1. C:\Scripts\copia-config.ps1: desa els serveis en marxa (CSV) i la configuració IP (TXT) a C:\Copies.
      2. Tasca \PR1\CopiaConfig: cada dia a l'hora indicada, amb el compte SYSTEM.
      3. L'executa una vegada i mostra el resultat (0 = correcte) i els fitxers creats.
    La tasca la pots veure també a taskschd.msc, carpeta PR1.
.EXAMPLE
    .\PR1-RA3-02-Crea-Tasca-Copia.ps1 -Hora 19:30
.EXAMPLE
    .\PR1-RA3-02-Crea-Tasca-Copia.ps1 -Esborra
.NOTES
    PR1 · M06 · RA3 · Demo 2 · v1.0 · 18/12/2026. Contrastat amb la documentació oficial, no provat al laboratori.
#>
#Requires -RunAsAdministrator
param(
    [string] $Hora = '19:30',
    [string] $Nom = 'CopiaConfig',
    [string] $Guio = 'C:\Scripts\copia-config.ps1',
    [string] $Desti = 'C:\Copies',
    # Esborra la tasca, el guió i les còpies
    [switch] $Esborra
)

if ($Esborra) {
    Get-ScheduledTask -TaskPath '\PR1\' -ErrorAction SilentlyContinue | Unregister-ScheduledTask -Confirm:$false
    Remove-Item -Recurse -Force (Split-Path $Guio), $Desti -ErrorAction SilentlyContinue
    Write-Host "Tasques de \PR1\, $(Split-Path $Guio) i $Desti esborrats." -ForegroundColor Yellow
    return
}

Write-Host "`n[1/3] Guió $Guio" -ForegroundColor Cyan
New-Item -ItemType Directory -Force (Split-Path $Guio), $Desti | Out-Null
Set-Content -Path $Guio -Encoding UTF8 -Value @"
`$d = Get-Date -Format "yyyy-MM-dd_HHmm"
Get-Service | Where-Object Status -eq Running | Select-Object Name, StartType | Export-Csv "$Desti\serveis_`$d.csv" -NoTypeInformation
ipconfig /all > "$Desti\xarxa_`$d.txt"
"@
Get-Content $Guio

Write-Host "`n[2/3] Tasca \PR1\$Nom cada dia a les $Hora (compte SYSTEM)" -ForegroundColor Cyan
$accio = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -ExecutionPolicy Bypass -File $Guio"
$quan  = New-ScheduledTaskTrigger -Daily -At $Hora
Register-ScheduledTask -TaskName $Nom -TaskPath '\PR1\' -Action $accio -Trigger $quan -User 'SYSTEM' -RunLevel Highest -Force | Out-Null

Write-Host "`n[3/3] L'executo ara per provar-la" -ForegroundColor Cyan
Start-ScheduledTask -TaskPath '\PR1\' -TaskName $Nom
Start-Sleep -Seconds 8
Write-Host "`nCOMPROVACIÓ (el que has de veure): LastTaskResult = 0 i dos fitxers nous" -ForegroundColor Green
Get-ScheduledTask -TaskPath '\PR1\' -TaskName $Nom | Get-ScheduledTaskInfo | Select-Object TaskName, LastRunTime, LastTaskResult, NextRunTime
Get-ChildItem $Desti | Select-Object Name, LastWriteTime
