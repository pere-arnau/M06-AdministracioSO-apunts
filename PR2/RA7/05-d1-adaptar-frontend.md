[M06](../../README.md) › **Projecte 2 (PR2)** › [RA7 · Guions](README.md)

[← Anterior: c.1](04-c1-interpretar-guio.md) · [Inici](README.md) · [Següent: e.1 →](06-e1-xarxa-publica-privada.md)

# d.1 · Adaptar un guió de consola amb una finestra (frontend)

> **Què has de saber:** Agafar un guió de Microsoft que funciona en mode consola, escriure una finestra de Windows Forms que demana els paràmetres i el crida, i mostrar el resultat a la finestra.

**Què demana la rúbrica:** *Proposta PR2 (nova redacció): cerca un exemple del PowerShell Gallery o d'un repositori GitHub de Microsoft que funcioni en mode consola, indicant-ne l'enllaç, i l'adapta integrant-hi un frontend gràfic.*

### Què és

Un **frontend** és la part que veu l'usuari: una finestra amb caselles i botons. El guió original (el **backend**) no es toca: el frontend només **recull els paràmetres**, crida el guió i n'ensenya el resultat.

Separar-ho té dos avantatges: el guió original continua funcionant igual des de la consola, i quan Microsoft en publiqui una versió nova, només cal substituir el fitxer.

### Com es fa al PR2

Fes servir un guió **diferent** del de la [c.1](04-c1-interpretar-guio.md). Exemple *[FICTÍCIA]*: **Get-WindowsAutopilotInfo**, del PowerShell Gallery (de l'equip de Windows Autopilot de Microsoft). Llegeix el número de sèrie i l'identificador de maquinari de l'equip i els escriu en un CSV. Descarrega'l sense executar-lo, i llegeix-lo com a la c.1:

```powershell
Find-Script -Name Get-WindowsAutopilotInfo | Select-Object Name, Version, Author
Save-Script -Name Get-WindowsAutopilotInfo -Path C:\Revisio
```

A la consola es fa servir així (com a administrador):

```powershell
C:\Revisio\Get-WindowsAutopilotInfo.ps1 -OutputFile C:\Revisio\equip.csv
```

#### El frontend

`Frontend-Autopilot.ps1`:

```powershell
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$guio = 'C:\Revisio\Get-WindowsAutopilotInfo.ps1'

$form = New-Object System.Windows.Forms.Form
$form.Text = 'Informació de maquinari (Autopilot)'
$form.ClientSize = New-Object System.Drawing.Size(460, 300)
$form.StartPosition = 'CenterScreen'

$etFitxer = New-Object System.Windows.Forms.Label
$etFitxer.Text = 'Fitxer de sortida:'; $etFitxer.Location = New-Object System.Drawing.Point(10, 15); $etFitxer.AutoSize = $true
$txtFitxer = New-Object System.Windows.Forms.TextBox
$txtFitxer.Text = 'C:\Revisio\equip.csv'; $txtFitxer.Location = New-Object System.Drawing.Point(130, 12); $txtFitxer.Width = 310

$boto = New-Object System.Windows.Forms.Button
$boto.Text = 'Executa'; $boto.Location = New-Object System.Drawing.Point(10, 45); $boto.Width = 100

$sortida = New-Object System.Windows.Forms.TextBox
$sortida.Multiline = $true; $sortida.ScrollBars = 'Vertical'; $sortida.ReadOnly = $true
$sortida.Location = New-Object System.Drawing.Point(10, 80); $sortida.Size = New-Object System.Drawing.Size(430, 205)

$boto.Add_Click({
    $ErrorActionPreference = 'Stop'     # qualsevol error, cap al catch
    try {
        & $guio -OutputFile $txtFitxer.Text
        $sortida.Text = (Import-Csv $txtFitxer.Text | Format-List | Out-String -Width 120)
    } catch {
        $sortida.Text = "Error: $($_.Exception.Message)"
    }
})

$form.Controls.AddRange(@($etFitxer, $txtFitxer, $boto, $sortida))
[void]$form.ShowDialog()
```

- `& $guio …` **crida** el guió original amb el paràmetre de la casella.
- `$ErrorActionPreference = 'Stop'` fa que qualsevol error del guió arribi al `catch` i es vegi a la finestra.
- `Import-Csv … | Format-List | Out-String -Width 120` converteix el resultat en text per ensenyar-lo a la finestra.
- El guió original necessita permisos d'administrador: obre PowerShell com a administrador.

### Com es comprova

- L'**enllaç** al guió original (diferent del de la c.1) i la prova que funciona a la consola.
- El codi del frontend, explicat (com a la [a.1](02-a1-explicar-ordres.md)).
- Captures de la finestra abans i després d'executar, i el fitxer de sortida.
- Que el guió original **no s'ha modificat**.

### Errors habituals

- Copiar el codi del guió dins del frontend en lloc de cridar-lo.
- No capturar els errors: si el guió falla, la finestra es tanca o no diu res.
- Fer servir `$form.Show()` en lloc de `ShowDialog()`: la finestra es tanca de seguida.


---
[← Anterior: c.1](04-c1-interpretar-guio.md) · [Inici](README.md) · [Següent: e.1 →](06-e1-xarxa-publica-privada.md)
