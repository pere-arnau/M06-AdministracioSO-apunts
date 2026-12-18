[M06](../../README.md) › **Projecte 2 (PR2)** › [RA7 · Guions](README.md)

[← Anterior: d.1](05-d1-adaptar-frontend.md) · [Inici](README.md) · [Següent: e.2 →](07-e2-mac-porta-enllac.md)

# e.1 · Guió amb finestra per canviar el perfil de xarxa (públic o privat)

> **Què has de saber:** Fer un guió amb finestra (Windows Forms) que mostri les xarxes Ethernet i wifi de l'equip amb el seu perfil i que, amb un botó, canviï la xarxa triada de pública a privada o de privada a pública.

**Què demana la rúbrica:** *Es queda (sense canvis): guió d'administració amb interfície gràfica Windows Forms per canviar la xarxa Ethernet/wifi del portàtil de «public» a «private» i de «private» a «public» (toggle).*

### Què és

Windows dona a cada xarxa connectada un **perfil**, i el tallafocs aplica regles diferents segons el perfil:

| Perfil | Quan es fa servir | Què permet el tallafocs |
|---|---|---|
| **Públic** (*Public*) | Wifi d'un bar, d'una estació | Molt poc: l'equip no es deixa veure ni comparteix res |
| **Privat** (*Private*) | Xarxa de casa o de l'aula, de confiança | Detecció de xarxa i compartició de fitxers |
| **Domini** (*DomainAuthenticated*) | Quan l'equip veu el seu controlador de domini | El que digui la GPO. **No** es pot canviar a mà |

Un **toggle** és un interruptor: si està en un estat, passa a l'altre.

Canviar el perfil és una acció d'administrador: el guió s'ha d'executar **com a administrador**.

### Com es fa al PR2

Al portàtil o al Windows 11 del grup *[FICTÍCIA]*. `Canvia-PerfilXarxa.ps1`:

```powershell
#Requires -RunAsAdministrator
Add-Type -AssemblyName System.Windows.Forms, System.Drawing

$form = New-Object System.Windows.Forms.Form
$form.Text = 'Perfil de xarxa'
$form.ClientSize = New-Object System.Drawing.Size(500, 260)
$form.StartPosition = 'CenterScreen'

$llista = New-Object System.Windows.Forms.ListView
$llista.View = 'Details'; $llista.FullRowSelect = $true; $llista.MultiSelect = $false
$llista.Location = New-Object System.Drawing.Point(10, 10); $llista.Size = New-Object System.Drawing.Size(480, 180)
[void]$llista.Columns.Add('Interfície', 170); [void]$llista.Columns.Add('Xarxa', 170); [void]$llista.Columns.Add('Perfil', 120)

function Update-Llista {
    $llista.Items.Clear()
    foreach ($p in Get-NetConnectionProfile) {
        $fila = New-Object System.Windows.Forms.ListViewItem($p.InterfaceAlias)
        [void]$fila.SubItems.Add($p.Name)
        [void]$fila.SubItems.Add([string]$p.NetworkCategory)
        $fila.Tag = $p.InterfaceIndex
        [void]$llista.Items.Add($fila)
    }
}

$boto = New-Object System.Windows.Forms.Button
$boto.Text = 'Canvia el perfil'; $boto.Location = New-Object System.Drawing.Point(10, 205); $boto.Width = 150
$boto.Add_Click({
    if ($llista.SelectedItems.Count -eq 0) { [void][System.Windows.Forms.MessageBox]::Show('Tria una xarxa de la llista.'); return }
    $index = $llista.SelectedItems[0].Tag
    $actual = (Get-NetConnectionProfile -InterfaceIndex $index).NetworkCategory
    if ($actual -eq 'DomainAuthenticated') { [void][System.Windows.Forms.MessageBox]::Show('És una xarxa de domini: no es pot canviar.'); return }
    $nou = if ($actual -eq 'Public') { 'Private' } else { 'Public' }
    try {
        Set-NetConnectionProfile -InterfaceIndex $index -NetworkCategory $nou -ErrorAction Stop
        Update-Llista
    } catch {
        [void][System.Windows.Forms.MessageBox]::Show("No s'ha pogut canviar: $($_.Exception.Message)")
    }
})

$form.Controls.AddRange(@($llista, $boto))
Update-Llista
[void]$form.ShowDialog()
```

- `#Requires -RunAsAdministrator` fa que el guió no s'executi si no ets administrador (i ho diu).
- `$fila.Tag` desa l'índex de la interfície dins de la fila, per saber quina s'ha triat.
- Si la xarxa és de domini, el guió ho diu en lloc de fallar.

### Com es comprova

- Captures de la finestra abans i després del clic, amb el perfil canviat.
- La mateixa comprovació fora del guió: `Get-NetConnectionProfile` a la consola i *Configuració → Xarxa i Internet*.
- Les dues direccions: de públic a privat i de privat a públic.
- L'explicació del codi ([a.1](02-a1-explicar-ordres.md)).

### Errors habituals

- Executar-lo sense ser administrador: `Access denied` (o el guió no arrenca, amb `#Requires`).
- Intentar canviar una xarxa de domini.
- No refrescar la llista després del canvi: sembla que no ha funcionat.


---
[← Anterior: d.1](05-d1-adaptar-frontend.md) · [Inici](README.md) · [Següent: e.2 →](07-e2-mac-porta-enllac.md)
