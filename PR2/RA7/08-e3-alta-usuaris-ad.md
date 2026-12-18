[M06](../../README.md) › **Projecte 2 (PR2)** › [RA7 · Guions](README.md)

[← Anterior: e.2](07-e2-mac-porta-enllac.md) · [Inici](README.md) · [Següent: e.4 →](09-e4-administrador-tasques.md)

# e.3 · Guió amb finestra per donar d'alta usuaris a l'Active Directory amb delegació d'UO

> **Què has de saber:** Fer un formulari senzill, amb llistes desplegables, que creï usuaris a l'Active Directory dins de la UO delegada, i que el faci servir un tècnic que només té permisos sobre aquella UO.

**Què demana la rúbrica:** *Es queda (sense canvis): guió d'administració amb interfície gràfica Windows Forms que permet donar d'alta usuaris a l'Active Directory, amb delegació d'UO. Formulari simplificat amb llistes desplegables.*

### Què és

A la RA1 (d.3) vas **delegar** l'administració de la UO `Usuaris` al grup `G_Suport`: els seus membres hi poden crear comptes, però no fora. Ara fas l'eina que faran servir: un formulari on només cal omplir el nom i triar opcions de **llistes desplegables**, de manera que no es pugui escriure una UO o un grup equivocat.

Dues idees importants:

- **El guió no dona permisos.** S'executa amb els permisos de qui l'obre. Si l'obre `tecnic1`, podrà crear usuaris a la UO delegada i res més. És la prova que la delegació funciona.
- **Llistes desplegables tancades** (`DropDownList`): l'usuari només pot triar el que hi ha, no escriure-hi. Menys errors.

**Requisits.** El mòdul `ActiveDirectory` de PowerShell: ja hi és al controlador de domini; en un Windows 11 del domini s'instal·la amb les eines RSAT:

```powershell
Add-WindowsCapability -Online -Name Rsat.ActiveDirectory.DS-LDS.Tools~~~~0.0.1.0
```

### Com es fa al PR2

Valors de la RA1 *[FICTÍCIA]*: domini `grupX.xxx.yyy`, UO delegada `OU=Usuaris,OU=GrupX,DC=grupX,DC=xxx,DC=yyy`, grup de tècnics `G_Suport`, tècnic `tecnic1`. `Alta-UsuariAD.ps1`:

```powershell
Import-Module ActiveDirectory
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$ouBase = 'OU=Usuaris,OU=GrupX,DC=grupX,DC=xxx,DC=yyy'
$domini = (Get-ADDomain).DNSRoot

$form = New-Object System.Windows.Forms.Form
$form.Text = "Alta d'usuaris"; $form.ClientSize = New-Object System.Drawing.Size(420, 300); $form.StartPosition = 'CenterScreen'
$y = 15; $controls = @{}
foreach ($camp in 'Nom', 'Cognom', 'Usuari', 'Contrasenya', 'UO', 'Grup') {
    $et = New-Object System.Windows.Forms.Label
    $et.Text = "${camp}:"; $et.Location = New-Object System.Drawing.Point(10, ($y + 3)); $et.AutoSize = $true
    if ($camp -in 'UO', 'Grup') { $c = New-Object System.Windows.Forms.ComboBox; $c.DropDownStyle = 'DropDownList' }
    else { $c = New-Object System.Windows.Forms.TextBox }
    $c.Location = New-Object System.Drawing.Point(110, $y); $c.Width = 290
    $form.Controls.AddRange(@($et, $c)); $controls[$camp] = $c; $y += 35
}
$controls['Contrasenya'].UseSystemPasswordChar = $true
Get-ADOrganizationalUnit -SearchBase $ouBase -Filter * | ForEach-Object { [void]$controls['UO'].Items.Add($_.DistinguishedName) }
[void]$controls['Grup'].Items.Add('(cap)')
Get-ADGroup -SearchBase 'OU=GrupX,DC=grupX,DC=xxx,DC=yyy' -Filter * | ForEach-Object { [void]$controls['Grup'].Items.Add($_.Name) }
$controls['UO'].SelectedIndex = 0; $controls['Grup'].SelectedIndex = 0

# L'usuari es proposa sol: nom.cognom en minúscules
$proposa = { $controls['Usuari'].Text = ("$($controls['Nom'].Text).$($controls['Cognom'].Text)").ToLower() }
$controls['Nom'].Add_TextChanged($proposa); $controls['Cognom'].Add_TextChanged($proposa)

$boto = New-Object System.Windows.Forms.Button
$boto.Text = 'Crea'; $boto.Location = New-Object System.Drawing.Point(110, $y); $boto.Width = 100
$boto.Add_Click({
    $u = $controls['Usuari'].Text
    if (-not $controls['Nom'].Text -or -not $controls['Cognom'].Text -or -not $controls['Contrasenya'].Text) {
        [void][System.Windows.Forms.MessageBox]::Show('Omple el nom, el cognom i la contrasenya.'); return }
    if (Get-ADUser -Filter "SamAccountName -eq '$u'") {
        [void][System.Windows.Forms.MessageBox]::Show("L'usuari $u ja existeix."); return }
    try {
        New-ADUser -Name "$($controls['Nom'].Text) $($controls['Cognom'].Text)" -GivenName $controls['Nom'].Text `
            -Surname $controls['Cognom'].Text -SamAccountName $u -UserPrincipalName "$u@$domini" `
            -Path $controls['UO'].SelectedItem -Enabled $true -ChangePasswordAtLogon $true `
            -AccountPassword (ConvertTo-SecureString $controls['Contrasenya'].Text -AsPlainText -Force) -ErrorAction Stop
        if ($controls['Grup'].SelectedItem -ne '(cap)') { Add-ADGroupMember -Identity $controls['Grup'].SelectedItem -Members $u -ErrorAction Stop }
        [void][System.Windows.Forms.MessageBox]::Show("Usuari $u creat a $($controls['UO'].SelectedItem).")
    } catch {
        [void][System.Windows.Forms.MessageBox]::Show("Error: $($_.Exception.Message)")
    }
})
$form.Controls.Add($boto)
[void]$form.ShowDialog()
```

Obre'l com a tècnic, no com a administrador del domini:

```powershell
runas /user:GRUPX\tecnic1 "powershell -NoProfile -ExecutionPolicy Bypass -File C:\Scripts\Alta-UsuariAD.ps1"
```

> Per afegir l'usuari a un grup, `G_Suport` ha de tenir delegada també la tasca *Modifica la pertinença d'un grup* a la UO on són els grups. Si no, l'usuari es crea però l'alta al grup dona *Access denied*.

### Com es comprova

- Captures del formulari amb les llistes desplegables.
- L'usuari creat: `Get-ADUser nom.cognom -Properties MemberOf` i a `dsa.msc`, dins de la UO triada.
- Que l'ha creat `tecnic1` (no un administrador del domini): la captura del `runas` o `whoami` a la mateixa consola.
- La prova negativa: `tecnic1` no pot crear un usuari fora de la UO delegada (per exemple, a `CN=Users`) i el guió mostra l'error.

### Errors habituals

- Fer la prova amb l'administrador del domini: tot funciona i no es demostra la delegació.
- Caselles de text on hi hauria d'haver llistes (UO i grup escrits a mà).
- No comprovar si l'usuari ja existeix.
- Deixar la contrasenya en un fitxer o al codi.


---
[← Anterior: e.2](07-e2-mac-porta-enllac.md) · [Inici](README.md) · [Següent: e.4 →](09-e4-administrador-tasques.md)
