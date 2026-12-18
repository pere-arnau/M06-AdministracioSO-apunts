[M06](../../README.md) › **Projecte 2 (PR2)** › [RA7 · Guions](README.md)

[← Anterior: e.3](08-e3-alta-usuaris-ad.md) · [Inici](README.md) · [Següent: e.5 →](10-e5-guio-propi.md)

# e.4 · Guió amb finestra que mostra les dades de l'equip, com un administrador de tasques

> **Què has de saber:** Fer un guió amb finestra, amb pestanyes i llistes amb barres de desplaçament, que mostri les dades importants de l'equip (sistema, maquinari, xarxa, processos i serveis actius) i en desi un resum en un fitxer de text.

**Què demana la rúbrica:** *Es queda (sense canvis): guió d'administració amb interfície gràfica Windows Forms (barres de desplaçament…) que mostra dades importants del PC i en desa un resum en un document de text, similar a un «Task Manager» o «msinfo32», amb dades del PC, de xarxa, serveis actius, etc.*

### Què és

L'**Administrador de tasques** i **msinfo32** ensenyen dades que PowerShell també pot obtenir. Aquí en fas la teva versió: és una manera de practicar molts cmdlets i molts controls alhora.

| Pestanya | D'on surten les dades |
|---|---|
| **Equip** | `Get-CimInstance Win32_OperatingSystem`, `Win32_ComputerSystem`, `Win32_Processor` |
| **Xarxa** | `Get-NetIPAddress`, `Get-NetRoute` (porta d'enllaç), `Get-DnsClientServerAddress` |
| **Processos** | `Get-Process` (ordenats per CPU) |
| **Serveis** | `Get-Service` (només els que estan en marxa) |

**CIM** (*Common Information Model*) és la manera estàndard de preguntar a Windows per l'equip. `Get-CimInstance` substitueix l'antic `Get-WmiObject`.

Controls nous: `TabControl` i `TabPage` (pestanyes) i `ListView` en mode `Details` (una taula amb columnes que posa **barres de desplaçament** soles quan no hi cap tot).

### Com es fa al PR2

`Info-Equip.ps1` *[FICTÍCIA]*:

```powershell
Add-Type -AssemblyName System.Windows.Forms, System.Drawing

function New-Llista {
    $l = New-Object System.Windows.Forms.ListView
    $l.View = 'Details'; $l.FullRowSelect = $true; $l.GridLines = $true; $l.Dock = 'Fill'
    $l
}
function Update-Llista($llista, $dades) {
    $llista.BeginUpdate(); $llista.Items.Clear(); $llista.Columns.Clear()
    $cols = @($dades | Select-Object -First 1 | ForEach-Object { $_.PSObject.Properties.Name })
    foreach ($c in $cols) { [void]$llista.Columns.Add($c, 150) }
    foreach ($d in $dades) {
        $fila = New-Object System.Windows.Forms.ListViewItem([string]$d.($cols[0]))
        foreach ($c in $cols | Select-Object -Skip 1) { [void]$fila.SubItems.Add([string]$d.$c) }
        [void]$llista.Items.Add($fila)
    }
    $llista.EndUpdate()
}
function Get-Dades {
    $so = Get-CimInstance Win32_OperatingSystem; $eq = Get-CimInstance Win32_ComputerSystem
    @{
        Equip = @(
            [pscustomobject]@{ Dada = 'Nom';            Valor = $env:COMPUTERNAME }
            [pscustomobject]@{ Dada = 'Sistema';        Valor = "$($so.Caption) $($so.Version)" }
            [pscustomobject]@{ Dada = 'Fabricant i model'; Valor = "$($eq.Manufacturer) $($eq.Model)" }
            [pscustomobject]@{ Dada = 'Processador';    Valor = (Get-CimInstance Win32_Processor | Select-Object -First 1).Name }
            [pscustomobject]@{ Dada = 'Memòria (GB)';   Valor = [math]::Round($eq.TotalPhysicalMemory / 1GB, 1) }
            [pscustomobject]@{ Dada = 'Engegat des de'; Valor = $so.LastBootUpTime }
        )
        Xarxa = Get-NetIPAddress -AddressFamily IPv4 | Select-Object InterfaceAlias, IPAddress, PrefixLength, PrefixOrigin
        Processos = Get-Process | Sort-Object CPU -Descending | Select-Object -First 50 Name, Id,
            @{ n = 'CPU (s)'; e = { [math]::Round($_.CPU, 1) } }, @{ n = 'Memòria (MB)'; e = { [math]::Round($_.WorkingSet64 / 1MB) } }
        Serveis = Get-Service | Where-Object Status -eq 'Running' | Select-Object Name, DisplayName, StartType
    }
}

$form = New-Object System.Windows.Forms.Form
$form.Text = "Informació de l'equip"; $form.ClientSize = New-Object System.Drawing.Size(700, 450); $form.StartPosition = 'CenterScreen'
$pestanyes = New-Object System.Windows.Forms.TabControl
$pestanyes.Location = New-Object System.Drawing.Point(5, 5); $pestanyes.Size = New-Object System.Drawing.Size(690, 400)
$llistes = @{}
foreach ($nom in 'Equip', 'Xarxa', 'Processos', 'Serveis') {
    $tab = New-Object System.Windows.Forms.TabPage; $tab.Text = $nom
    $llistes[$nom] = New-Llista; $tab.Controls.Add($llistes[$nom]); $pestanyes.TabPages.Add($tab)
}
$btnActualitza = New-Object System.Windows.Forms.Button
$btnActualitza.Text = 'Actualitza'; $btnActualitza.Location = New-Object System.Drawing.Point(5, 412)
$btnDesa = New-Object System.Windows.Forms.Button
$btnDesa.Text = 'Desa el resum'; $btnDesa.Location = New-Object System.Drawing.Point(90, 412); $btnDesa.Width = 110

$script:dades = $null
$btnActualitza.Add_Click({
    $script:dades = Get-Dades
    foreach ($nom in $llistes.Keys) { Update-Llista $llistes[$nom] $script:dades[$nom] }
})
$btnDesa.Add_Click({
    $fitxer = Join-Path ([Environment]::GetFolderPath('Desktop')) "resum-$env:COMPUTERNAME.txt"
    $text = foreach ($nom in 'Equip', 'Xarxa', 'Serveis') { "==== $nom ===="; $script:dades[$nom] | Format-Table -AutoSize | Out-String -Width 200 }
    $text | Set-Content -Path $fitxer -Encoding UTF8
    [void][System.Windows.Forms.MessageBox]::Show("Resum desat a $fitxer")
})

$form.Controls.AddRange(@($pestanyes, $btnActualitza, $btnDesa))
$form.Add_Shown({ $btnActualitza.PerformClick() })
[void]$form.ShowDialog()
```

- `Update-Llista` serveix per a les quatre pestanyes: agafa els noms de les propietats com a columnes.
- `$script:dades` és una variable del guió, compartida entre els dos botons.
- `Add_Shown` omple les dades quan la finestra ja és a la pantalla.

**Per anar més enllà:** un botó que finalitzi el procés triat (`Stop-Process`, amb confirmació) o un `Timer` que actualitzi cada 5 segons.

### Com es comprova

- Captures de cada pestanya, amb una llista prou llarga perquè es vegi la barra de desplaçament.
- El fitxer de resum desat.
- Comparació d'alguna dada amb l'Administrador de tasques o `msinfo32` (per exemple, la memòria o el nombre de serveis).

### Errors habituals

- Posar-ho tot en un sol `TextBox` sense columnes ni pestanyes.
- Fer servir `Get-WmiObject` (antic; no existeix a PowerShell 7).
- Carregar les dades abans de crear la finestra i no poder-les actualitzar.


---
[← Anterior: e.3](08-e3-alta-usuaris-ad.md) · [Inici](README.md) · [Següent: e.5 →](10-e5-guio-propi.md)
