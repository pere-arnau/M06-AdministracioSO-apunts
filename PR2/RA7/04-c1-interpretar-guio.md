[M06](../../README.md) › **Projecte 2 (PR2)** › [RA7 · Guions](README.md)

[← Anterior: b.1](03-b1-depuracio.md) · [Inici](README.md) · [Següent: d.1 →](05-d1-adaptar-frontend.md)

# c.1 · Interpretar un guió de configuració del sistema publicat per Microsoft

> **Què has de saber:** Trobar un guió de configuració del sistema al PowerShell Gallery o en un repositori GitHub de Microsoft, descarregar-lo sense executar-lo, llegir-lo i explicar què fa i què canvia al sistema, pas a pas.

**Què demana la rúbrica:** *Proposta PR2 (nova redacció): cerca un exemple de guió de configuració del sistema del PowerShell Gallery o d'un repositori GitHub de Microsoft, indicant-ne l'enllaç, i n'explica el funcionament.*

### Què és

Un administrador fa servir molts guions que no ha escrit. Abans d'executar-ne un, l'ha de **llegir**: què fa, què **canvia** al sistema i si és de fiar.

On buscar:

| Lloc | Què hi ha | Compte amb… |
|---|---|---|
| **PowerShell Gallery** (`powershellgallery.com`) | Mòduls i guions publicats per Microsoft i per la comunitat | No tot és de Microsoft: mira qui en són els **propietaris** |
| **GitHub de Microsoft** (`github.com/microsoft`, `github.com/PowerShell`, `github.com/MicrosoftDocs`) | Guions i exemples oficials | Mira que el repositori sigui de l'organització oficial |

**Llegir abans d'executar.** Moltes pàgines proposen executar un guió directament des d'Internet (`Invoke-Expression` amb `Invoke-RestMethod`). Així s'executa codi que no has vist. Primer, **descarrega'l** i llegeix-lo.

> Per a la c.1 i la d.1 tria **dos guions diferents**: aquí un que **configura** el sistema (instal·la, canvia una opció); a la [d.1](05-d1-adaptar-frontend.md), un de consola al qual posaràs una finestra.

### Com es fa al PR2

Exemple *[FICTÍCIA]*: el guió **install-powershell.ps1** del repositori oficial de PowerShell a GitHub (`github.com/PowerShell/PowerShell`, carpeta `tools`). Instal·la PowerShell 7 i, si es demana, el posa al `PATH`. És el que necessitaràs a la [g.1](12-g1-pwsh-windows-linux.md).

#### 1. Trobar-lo i comprovar-ne l'origen

Al repositori, mira que l'organització sigui **PowerShell** (de Microsoft), la llicència (MIT) i la data de l'últim canvi del fitxer. Apunta l'**enllaç**.

#### 2. Descarregar-lo sense executar-lo

```powershell
New-Item -ItemType Directory C:\Revisio -Force
Invoke-WebRequest https://raw.githubusercontent.com/PowerShell/PowerShell/master/tools/install-powershell.ps1 -OutFile C:\Revisio\install-powershell.ps1
Get-AuthenticodeSignature C:\Revisio\install-powershell.ps1 | Select-Object Status
Get-Help C:\Revisio\install-powershell.ps1 -Full
```

`Get-AuthenticodeSignature` diu si està **signat digitalment** (aquest no ho està: per això cal llegir-lo). Com que porta ajuda basada en comentaris, `Get-Help` ja t'explica els paràmetres.

#### 3. Llegir-lo per parts

Obre'l amb VS Code i busca aquestes parts (són a gairebé tots els guions ben fets):

| Part | Com es reconeix | Què hi has de mirar |
|---|---|---|
| Ajuda | Bloc `<# .SYNOPSIS … .EXAMPLE … #>` al principi | Què diu l'autor que fa i exemples d'ús |
| Paràmetres | `[CmdletBinding()]` i `param( … )` | Què es pot triar: `-Destination`, `-Preview`, `-UseMSI`, `-AddToPath`… |
| Funcions | `function Nom { … }` | Peces reutilitzables (per exemple, la que afegeix una carpeta al `PATH`) |
| Cos | El que ve després | Les ordres que **canvien** coses |

En aquest guió, les ordres que canvien el sistema són les que **descarreguen** el paquet (`Invoke-WebRequest`), l'**instal·len** (`msiexec` amb `-UseMSI`, o descomprimir-lo a la carpeta de destinació) i **modifiquen el `PATH`** de l'usuari al registre (amb `-AddToPath`). Abans, llegeix d'un fitxer de GitHub (`metadata.json`) quina és l'última versió.

Busca-les amb Ctrl+F: `Invoke-WebRequest`, `msiexec`, `SetValue`, `Remove-Item`.

### Com es comprova

- L'**enllaç** al guió i qui el publica.
- L'explicació per parts: què fa cada bloc, quins paràmetres té, què **canvia** al sistema i què només **llegeix**.
- Si està signat, i com ho has comprovat.
- Si l'executes, en una màquina de proves i dient amb quins paràmetres.

### Errors habituals

- Triar un guió de qualsevol web, no del Gallery ni de GitHub de Microsoft.
- Executar-lo amb `Invoke-Expression` directament des d'Internet abans de llegir-lo.
- Explicar-lo copiant la descripció del web, sense haver mirat el codi.
- Fer servir el mateix guió que a la d.1.


---
[← Anterior: b.1](03-b1-depuracio.md) · [Inici](README.md) · [Següent: d.1 →](05-d1-adaptar-frontend.md)
