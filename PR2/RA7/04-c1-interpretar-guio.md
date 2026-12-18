[M06](../../README.md) › **Projecte 2 (PR2)** › [RA7 · Guions](README.md)

[← Anterior: b.1](03-b1-depuracio.md) · [Inici](README.md) · [Següent: d.1 →](05-d1-adaptar-frontend.md)

# c.1 · Interpretar un guió de configuració del sistema publicat per Microsoft

> **Què has de saber:** Trobar un guió de configuració del sistema al PowerShell Gallery o en un repositori GitHub de Microsoft, descarregar-lo sense executar-lo, llegir-lo i explicar què fa, pas a pas.

**Què demana la rúbrica:** *Proposta PR2 (nova redacció): cerca un exemple de guió de configuració del sistema del PowerShell Gallery o d'un repositori GitHub de Microsoft, indicant-ne l'enllaç, i n'explica el funcionament.*

### Què és

Un administrador fa servir molts guions que no ha escrit. Abans d'executar-ne un, l'ha de **llegir**: què fa, què canvia al sistema i si és de fiar.

On buscar:

| Lloc | Què hi ha | Compte amb… |
|---|---|---|
| **PowerShell Gallery** (`powershellgallery.com`) | Mòduls i guions publicats per Microsoft i per la comunitat | No tot és de Microsoft: mira qui en són els **propietaris** |
| **GitHub de Microsoft** (`github.com/microsoft`, `github.com/PowerShell`, `github.com/MicrosoftDocs`) | Guions i exemples oficials | Mira que el repositori sigui de l'organització oficial |

**Llegir abans d'executar.** `Install-Script` instal·la i deixa el guió a punt per executar. Per llegir-lo primer, fes servir `Save-Script`, que només el **descarrega**.

### Com es fa al PR2

Exemple *[FICTÍCIA]*: el guió **Get-WindowsAutopilotInfo** del PowerShell Gallery (de l'equip de Windows Autopilot de Microsoft), que llegeix el número de sèrie i l'identificador de maquinari d'un equip.

#### 1. Trobar-lo i comprovar-ne l'origen

```powershell
Find-Script -Name Get-WindowsAutopilotInfo | Select-Object Name, Version, Author, CompanyName, ProjectUri
```

Al web del Gallery, mira la pestanya **Owners** i la data de l'última versió. Apunta l'**enllaç**.

#### 2. Descarregar-lo sense executar-lo

```powershell
New-Item -ItemType Directory C:\Revisio -Force
Save-Script -Name Get-WindowsAutopilotInfo -Path C:\Revisio
Get-AuthenticodeSignature C:\Revisio\Get-WindowsAutopilotInfo.ps1 | Select-Object Status, SignerCertificate
```

`Get-AuthenticodeSignature` diu si el guió està **signat digitalment** i per qui.

#### 3. Llegir-lo per parts

Obre'l amb VS Code i busca aquestes parts (són a gairebé tots els guions ben fets):

| Part | Com es reconeix | Què hi has de mirar |
|---|---|---|
| Ajuda | Bloc `<# .SYNOPSIS … .EXAMPLE … #>` al principi | Què diu l'autor que fa i exemples d'ús |
| Paràmetres | `param( … )` o `[CmdletBinding()]` | Què es pot triar en executar-lo |
| Funcions | `function Nom { … }` | Peces reutilitzables |
| Cos | El que ve després | Les ordres que canvien coses: `Set-`, `New-`, `Remove-`, `Install-` |

Per a aquest guió, per exemple: llegeix el número de sèrie amb `Get-CimInstance Win32_BIOS` i l'identificador de maquinari d'una classe CIM de gestió de dispositius, i ho escriu en un fitxer CSV amb `-OutputFile`.

Pots veure l'ajuda sense obrir el fitxer:

```powershell
Get-Help C:\Revisio\Get-WindowsAutopilotInfo.ps1 -Full
```

### Com es comprova

- L'**enllaç** al guió i qui el publica.
- L'explicació per parts: què fa cada bloc, quins paràmetres té, què **canvia** al sistema (i què només **llegeix**).
- Si està signat, i com ho has comprovat.

### Errors habituals

- Triar un guió de qualsevol web, no del Gallery ni de GitHub de Microsoft.
- Executar-lo abans de llegir-lo.
- Explicar-lo copiant la descripció del web, sense haver mirat el codi.


---
[← Anterior: b.1](03-b1-depuracio.md) · [Inici](README.md) · [Següent: d.1 →](05-d1-adaptar-frontend.md)
