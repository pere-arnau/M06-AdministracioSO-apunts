[M06](../../README.md) › **Projecte 2 (PR2)** › [RA7 · Guions](README.md)

[← Anterior: e.1](06-e1-xarxa-publica-privada.md) · [Inici](README.md) · [Següent: e.3 →](08-e3-alta-usuaris-ad.md)

# e.2 · Guió amb finestra que detecta si ha canviat la MAC de la porta d'enllaç

> **Què has de saber:** Fer un guió amb finestra que trobi la porta d'enllaç i la seva adreça MAC, la compari amb la de l'última comprovació, avisi si ha canviat i escrigui a un fitxer de text la interfície, la MAC, la data i l'hora.

**Què demana la rúbrica:** *Es queda (sense canvis): guió d'administració amb interfície gràfica Windows Forms que comprova si la MAC de la porta d'enllaç ha canviat des de l'última comprovació. Envia a un fitxer de text el nom de la interfície, la MAC, la data i l'hora.*

### Què és

Per sortir a Internet, l'equip envia els paquets a la **porta d'enllaç** (el router o el tallafocs). Per fer-ho, necessita la seva **adreça MAC**, que demana amb el protocol **ARP** i desa a la **taula ARP**.

Un atacant de la mateixa xarxa pot fer un **enverinament ARP** (*ARP spoofing*): respon que la MAC de la porta d'enllaç és la seva. A partir d'aquí, tot el trànsit de la víctima passa per l'atacant. El símptoma que es pot detectar és que **la MAC de la porta d'enllaç canvia**.

El guió fa quatre passos:

1. Troba la porta d'enllaç: la ruta `0.0.0.0/0`.
2. Troba la seva MAC a la taula ARP (abans fa un `ping` perquè hi sigui).
3. La compara amb l'última que va desar.
4. Escriu una línia al registre i avisa si ha canviat.

### Com es fa al PR2

`Comprova-Mac.ps1` (versió interactiva, amb finestra) *[FICTÍCIA]*:

```powershell
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$Registre = Join-Path $HOME 'mac.log'
$Estat    = Join-Path $HOME 'mac-estat.txt'

function Get-MacPortaEnllac {
    $ruta = Get-NetRoute -DestinationPrefix '0.0.0.0/0' | Sort-Object RouteMetric | Select-Object -First 1
    Test-Connection $ruta.NextHop -Count 1 -Quiet | Out-Null      # perquè sigui a la taula ARP
    $vei = Get-NetNeighbor -IPAddress $ruta.NextHop -InterfaceIndex $ruta.ifIndex -ErrorAction Stop
    [pscustomobject]@{
        Interficie = (Get-NetAdapter -InterfaceIndex $ruta.ifIndex).Name
        IP         = $ruta.NextHop
        MAC        = $vei.LinkLayerAddress
    }
}

$form = New-Object System.Windows.Forms.Form
$form.Text = "MAC de la porta d'enllaç"; $form.ClientSize = New-Object System.Drawing.Size(520, 300); $form.StartPosition = 'CenterScreen'
$info = New-Object System.Windows.Forms.Label
$info.Location = New-Object System.Drawing.Point(10, 10); $info.Size = New-Object System.Drawing.Size(500, 60)
$boto = New-Object System.Windows.Forms.Button
$boto.Text = 'Comprova'; $boto.Location = New-Object System.Drawing.Point(10, 75); $boto.Width = 100
$historial = New-Object System.Windows.Forms.TextBox
$historial.Multiline = $true; $historial.ScrollBars = 'Vertical'; $historial.ReadOnly = $true
$historial.Location = New-Object System.Drawing.Point(10, 110); $historial.Size = New-Object System.Drawing.Size(500, 180)

$boto.Add_Click({
    try {
        $pe = Get-MacPortaEnllac
        $anterior = if (Test-Path $Estat) { Get-Content $Estat } else { $null }
        $canvi = $anterior -and ($anterior -ne $pe.MAC)
        $linia = '{0} | {1} | {2} | {3}' -f $pe.Interficie, $pe.MAC, (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $(if ($canvi) { "CANVI (abans $anterior)" } else { 'OK' })
        Add-Content -Path $Registre -Value $linia
        Set-Content -Path $Estat -Value $pe.MAC
        $info.Text = "Interfície: $($pe.Interficie)`nPorta d'enllaç: $($pe.IP)`nMAC: $($pe.MAC)"
        $historial.Text = (Get-Content $Registre -Tail 20) -join "`r`n"
        if ($canvi) { [void][System.Windows.Forms.MessageBox]::Show("La MAC de la porta d'enllaç ha canviat!`nAbans: $anterior`nAra: $($pe.MAC)", 'Avís', 'OK', 'Warning') }
    } catch {
        $info.Text = "Error: $($_.Exception.Message)"
    }
})

$form.Controls.AddRange(@($info, $boto, $historial))
[void]$form.ShowDialog()
```

**Provar un canvi sense atacar ningú.** Escriu una MAC falsa al fitxer d'estat i torna a comprovar:

```powershell
Set-Content (Join-Path $HOME 'mac-estat.txt') '00-11-22-33-44-55'
```

### Com es comprova

- Captures de la finestra amb la interfície, la IP i la MAC de la porta d'enllaç.
- El fitxer de registre amb diverses línies (interfície, MAC, data i hora).
- L'avís de canvi, provocat amb el fitxer d'estat.
- La comprovació fora del guió: `Get-NetNeighbor` o `arp -a`.

### Errors habituals

- Agafar la primera ruta sense mirar la mètrica, quan hi ha dues interfícies (Ethernet i wifi).
- No fer el `ping` abans: la porta d'enllaç pot no ser a la taula ARP.
- Escriure el registre sense data i hora, o sense la interfície.


---
[← Anterior: e.1](06-e1-xarxa-publica-privada.md) · [Inici](README.md) · [Següent: e.3 →](08-e3-alta-usuaris-ad.md)
