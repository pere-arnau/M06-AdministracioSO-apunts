[M06](../../README.md) › **Projecte 2 (PR2)** › [RA7 · Guions](README.md)

[← Anterior: e.4](09-e4-administrador-tasques.md) · [Inici](README.md) · [Següent: f.1 →](11-f1-mac-no-interactiu.md)

# e.5 · Guió d'administració propi amb finestra (exemple: un frontend d'nmap)

> **Què has de saber:** Dissenyar i fer un guió d'administració propi, amb finestra, diferent dels anteriors. L'exemple és un frontend d'nmap que descobreix els equips de la xarxa del grup i desa el resultat en un fitxer.

**Què demana la rúbrica:** *Es queda, amb l'exemple (proposta PR2): guió d'administració propi amb interfície gràfica Windows Forms (pot ser el frontend d'nmap del PR2.3).*

### Què és

Aquesta fila és oberta: tria una tasca d'administració que valgui la pena automatitzar al PR2 i fes-ne un guió amb finestra. Ha de ser **diferent** de les files e.1 a e.4.

Idees: un frontend d'**nmap** (el proposa l'enunciat del PR2.3), un comprovador dels serveis del PR2 (web, correu, DNS) amb un semàfor, un gestor de les còpies del TrueNAS, un generador d'informes de l'AD.

**L'exemple: frontend d'nmap.** `nmap` és una eina que descobreix equips i ports d'una xarxa. Té moltes opcions i la sortida és llarga; un frontend en fa una finestra amb només el que cal. El truc és demanar a nmap la sortida en **XML** (`-oX`), que PowerShell llegeix com a objectes.

> **Només a la teva xarxa.** Escanejar xarxes sense permís pot ser delicte. Escaneja només la xarxa del teu grup al laboratori.

**Requisits.** nmap per a Windows (amb Npcap), del web oficial `nmap.org` o amb `winget install Insecure.Nmap`. Per veure les MAC, s'ha d'executar com a administrador i des de la mateixa xarxa.

### Com es fa al PR2

`Frontend-Nmap.ps1` *[FICTÍCIA]*. Escaneja la xarxa, mostra IP, MAC, fabricant i nom, i ho desa a `dades_asix2_GrupX.txt` (el nom que demana l'enunciat):

```powershell
#Requires -RunAsAdministrator
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$nmap = (Get-Command nmap -ErrorAction SilentlyContinue).Source
if (-not $nmap) { $nmap = "${env:ProgramFiles(x86)}\Nmap\nmap.exe" }

$form = New-Object System.Windows.Forms.Form
$form.Text = 'Equips de la xarxa (nmap)'; $form.ClientSize = New-Object System.Drawing.Size(640, 420); $form.StartPosition = 'CenterScreen'
$txtXarxa = New-Object System.Windows.Forms.TextBox
$txtXarxa.Text = '10.50.X.0/24'; $txtXarxa.Location = New-Object System.Drawing.Point(10, 12); $txtXarxa.Width = 150
$btnEscaneja = New-Object System.Windows.Forms.Button
$btnEscaneja.Text = 'Escaneja'; $btnEscaneja.Location = New-Object System.Drawing.Point(170, 10)
$btnInterficies = New-Object System.Windows.Forms.Button
$btnInterficies.Text = 'Interfícies'; $btnInterficies.Location = New-Object System.Drawing.Point(255, 10)
$llista = New-Object System.Windows.Forms.ListView
$llista.View = 'Details'; $llista.FullRowSelect = $true; $llista.GridLines = $true
$llista.Location = New-Object System.Drawing.Point(10, 45); $llista.Size = New-Object System.Drawing.Size(620, 220)
foreach ($c in 'IP', 'MAC', 'Fabricant', 'Nom') { [void]$llista.Columns.Add($c, 150) }
$text = New-Object System.Windows.Forms.TextBox
$text.Multiline = $true; $text.ScrollBars = 'Both'; $text.WordWrap = $false; $text.ReadOnly = $true; $text.Font = 'Consolas, 9'
$text.Location = New-Object System.Drawing.Point(10, 275); $text.Size = New-Object System.Drawing.Size(620, 135)

$btnEscaneja.Add_Click({
    if ($txtXarxa.Text -notmatch '^\d{1,3}(\.\d{1,3}){3}/\d{1,2}$') { [void][System.Windows.Forms.MessageBox]::Show('Escriu una xarxa com 10.50.1.0/24'); return }
    $form.Cursor = [System.Windows.Forms.Cursors]::WaitCursor; $llista.Items.Clear()
    $xml = Join-Path $env:TEMP 'nmap.xml'
    & $nmap -sn $txtXarxa.Text -oX $xml | Out-Null
    [xml]$r = Get-Content $xml
    $equips = foreach ($h in $r.nmaprun.host) {
        $mac = $h.address | Where-Object addrtype -eq 'mac'
        [pscustomobject]@{
            IP        = ($h.address | Where-Object addrtype -eq 'ipv4').addr
            MAC       = $mac.addr
            Fabricant = $mac.vendor
            Nom       = $h.hostnames.hostname.name
        }
    }
    foreach ($e in $equips) {
        $fila = New-Object System.Windows.Forms.ListViewItem([string]$e.IP)
        foreach ($c in 'MAC', 'Fabricant', 'Nom') { [void]$fila.SubItems.Add([string]$e.$c) }
        [void]$llista.Items.Add($fila)
    }
    $resum = $equips | Format-Table -AutoSize | Out-String -Width 120
    $text.Text = "$(Get-Date)  ·  $($txtXarxa.Text)  ·  $(@($equips).Count) equips`r`n$resum"
    $text.Text | Set-Content (Join-Path $HOME 'dades_asix2_GrupX.txt') -Encoding UTF8
    $form.Cursor = [System.Windows.Forms.Cursors]::Default
})
$btnInterficies.Add_Click({ $text.Text = (& $nmap --iflist | Out-String -Width 120) })

$form.Controls.AddRange(@($txtXarxa, $btnEscaneja, $btnInterficies, $llista, $text))
[void]$form.ShowDialog()
```

- `-sn` només descobreix quins equips responen (no escaneja ports): és ràpid i poc intrusiu.
- `[xml]` converteix el fitxer XML en objectes: `$r.nmaprun.host` són els equips.
- La comprovació de la casella amb `-notmatch` evita passar a nmap qualsevol cosa que s'hi escrigui.
- `--iflist` mostra les interfícies i les rutes de l'equip (tipus, adreces, MAC).

### Com es comprova

- Per què has triat aquesta tasca: quin problema del PR2 resol.
- Captures de la finestra amb resultats i el fitxer de sortida.
- Una comprovació independent (per exemple, `arp -a` o la llista DHCP de l'IPFire per a l'nmap).
- L'explicació del codi ([a.1](02-a1-explicar-ordres.md)) i la documentació ([i.1](14-i1-documentacio.md)).

### Errors habituals

- Un guió que repeteix una de les files e.1 a e.4.
- Escanejar xarxes que no són del grup.
- Passar el text de la casella a una ordre sense comprovar-lo.
- No dir què passa si falta un requisit (nmap no instal·lat).


---
[← Anterior: e.4](09-e4-administrador-tasques.md) · [Inici](README.md) · [Següent: f.1 →](11-f1-mac-no-interactiu.md)
