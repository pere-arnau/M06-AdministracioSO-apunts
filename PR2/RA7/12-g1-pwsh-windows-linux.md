[M06](../../README.md) › **Projecte 2 (PR2)** › [RA7 · Guions](README.md)

[← Anterior: f.1](11-f1-mac-no-interactiu.md) · [Inici](README.md) · [Següent: h.1 →](13-h1-ajuda-cmdlets.md)

# g.1 · Implantar el mateix guió a Windows i a Linux amb PowerShell 7

> **Què has de saber:** Instal·lar PowerShell 7 (pwsh) a Windows i a l'Ubuntu del PR2, i fer que un mateix guió funcioni als dos sistemes, decidint què és portable i què depèn del sistema.

**Què demana la rúbrica:** *Al PR2: implanta el mateix guió a Windows i a Linux (PowerShell 7, `pwsh`).*

### Què és

Hi ha dues versions de PowerShell:

| | **Windows PowerShell 5.1** | **PowerShell 7** |
|---|---|---|
| Programa | `powershell.exe` | `pwsh` |
| Sistemes | Només Windows (ja ve instal·lat) | Windows, Linux i macOS |
| Base | .NET Framework | .NET (multiplataforma) |
| Codi | Tancat, ja no evoluciona | Obert (GitHub de Microsoft), versions noves |

Amb `pwsh`, un guió pot funcionar a **sistemes lliures i propietaris**. Però no tot és portable:

| Funciona als dos | Només a Windows |
|---|---|
| `Get-Process`, `Get-ChildItem`, `Get-Content`, `Test-Connection`, `ConvertFrom-Json`, `Invoke-RestMethod` | Windows Forms, `Get-Service`, `Get-NetIPAddress`, `Get-CimInstance`, el mòdul `ActiveDirectory` |

Per decidir-ho dins del guió, PowerShell 7 té les variables `$IsWindows`, `$IsLinux` i `$IsMacOS`. A Linux, quan no hi ha cmdlet, es crida l'ordre del sistema (per exemple, `ip -j`, que dona JSON) i es converteix en objectes.

### Com es fa al PR2

#### 1. Instal·lar PowerShell 7

**Windows** (portàtil o Windows 11 del grup):

```powershell
winget install --id Microsoft.PowerShell --source winget
```

**Ubuntu** (Desktop o Server del PR2), des del repositori de Microsoft:

```bash
sudo apt-get update && sudo apt-get install -y wget
source /etc/os-release
wget -q https://packages.microsoft.com/config/ubuntu/$VERSION_ID/packages-microsoft-prod.deb
sudo dpkg -i packages-microsoft-prod.deb && rm packages-microsoft-prod.deb
sudo apt-get update && sudo apt-get install -y powershell
pwsh -Version
```

#### 2. Un guió que funciona als dos

`Get-InfoEquip.ps1` *[FICTÍCIA]* (una versió sense finestra de la [e.4](09-e4-administrador-tasques.md)):

```powershell
#!/usr/bin/env pwsh
[CmdletBinding()]
param([string]$Sortida = (Join-Path $HOME 'resum-equip.txt'))

if ($IsWindows) {
    $so  = (Get-CimInstance Win32_OperatingSystem).Caption
    $ips = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object IPAddress -ne '127.0.0.1').IPAddress
} else {
    $so  = ((Get-Content /etc/os-release | Where-Object { $_ -like 'PRETTY_NAME=*' }) -replace 'PRETTY_NAME=|"', '')
    $ips = (ip -j -4 addr | ConvertFrom-Json).addr_info.local | Where-Object { $_ -ne '127.0.0.1' }
}
$top = Get-Process | Sort-Object CPU -Descending | Select-Object -First 5 Name, Id, @{ n = 'CPU (s)'; e = { [math]::Round($_.CPU, 1) } }

$resum = @"
Equip:      $([Environment]::MachineName)
Sistema:    $so
PowerShell: $($PSVersionTable.PSVersion)
Adreces IP: $($ips -join ', ')
Processos amb més CPU:
$($top | Format-Table -AutoSize | Out-String -Width 120)
"@
$resum | Tee-Object -FilePath $Sortida
```

#### 3. Executar-lo

```powershell
pwsh -File .\Get-InfoEquip.ps1                       # Windows
```

```bash
chmod +x Get-InfoEquip.ps1 && ./Get-InfoEquip.ps1    # Linux (gràcies a la primera línia, #!)
```

> **Final de línia.** Si escrius el guió a Windows i el copies a Linux, desa'l amb finals de línia **LF** (a VS Code, cantonada de baix a la dreta). Amb `CRLF`, la línia `#!` no funciona a Linux: `/usr/bin/env: 'pwsh\r': No such file or directory`.

> **Codificació.** Aquest fitxer es desa en **UTF-8 sense BOM**. El BOM és una marca invisible al principi del fitxer: Windows PowerShell 5.1 la necessita per llegir bé els accents, però a Linux no deixa reconèixer la línia `#!`. Com que aquest guió s'executa sempre amb `pwsh`, no li cal.

> **Si hi afegeixes l'ajuda** ([i.1](14-i1-documentacio.md)), deixa **una línia en blanc** entre `#!/usr/bin/env pwsh` i `<#`. Si van enganxats, `Get-Help` no la troba.

### Com es comprova

- `pwsh -Version` als dos sistemes.
- El mateix fitxer executat a Windows i a Linux, amb les dues sortides. Per demostrar que és **el mateix**, compara'n l'empremta: `Get-FileHash` a Windows i `sha256sum` a Linux donen el mateix número.
- L'explicació de què és portable i què no, i com ho resol el guió (`$IsWindows`).

### Errors habituals

- Fer servir Windows Forms o `Get-Service` i esperar que funcioni a Linux.
- Executar el guió amb `powershell.exe` (5.1) a Windows: `$IsWindows` no existeix i val buit.
- Finals de línia `CRLF`, o BOM, a Linux.


---
[← Anterior: f.1](11-f1-mac-no-interactiu.md) · [Inici](README.md) · [Següent: h.1 →](13-h1-ajuda-cmdlets.md)
