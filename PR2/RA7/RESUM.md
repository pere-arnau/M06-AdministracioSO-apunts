[M06](../../README.md) › **Projecte 2 (PR2)** › [RA7 · Guions](README.md)

# Resum · PR2 · RA7 · Guions d'administració

[Inici](README.md)

Aquest resum recull el que has de saber i fer a la RA7 del PR2. Tens la teoria a la pàgina de [teoria](01-teoria-guions-pr2.md) i el detall de cada apartat a la [wiki](README.md).

## La idea en un paràgraf

Un guió fa una tasca **sempre igual** i deixa constància de com es fa. PowerShell treballa amb **objectes** (cmdlets Verb-Nom, canonada, `Get-Member`). Amb **Windows Forms** hi poses una finestra: controls, **esdeveniments** (`Add_Click`) i `ShowDialog()`. Per a una tasca programada, el guió ha de ser **no interactiu**: paràmetres, registre i codi de sortida. Abans d'executar un guió d'altri, **llegeix-lo**. I documenta'ls tots perquè un altre els pugui fer servir.

## Conceptes clau

| Concepte | En una frase |
|---|---|
| Cmdlet | Ordre de PowerShell amb la forma Verb-Nom: `Get-Process` |
| Objecte i propietat | El que retorna un cmdlet: no és text, sinó dades amb nom (`Name`, `Id`, `CPU`) |
| Canonada (`\|`) | Passa els objectes d'una ordre a la següent |
| Esdeveniment | Una acció de l'usuari (un clic) que engega un bloc de codi: `Add_Click({ … })` |
| *Frontend* · *backend* | La finestra que recull les dades · el guió original, que no es toca |
| Política d'execució | Quins guions deixa executar Windows. `RemoteSigned`: els baixats han d'estar signats |
| Signatura digital | Diu qui ha fet el guió i que ningú no l'ha modificat |
| Codi de sortida | El número amb què acaba el guió: 0 = bé |
| Enverinament ARP | Un atacant es fa passar per la porta d'enllaç. Es nota perquè **en canvia la MAC** |
| Portable | Funciona igual a Windows i a Linux |

## Les estructures del llenguatge

| Estructura | Exemple |
|---|---|
| Variable · llista · taula de dades | `$nom = 'Anna'` · `@('Public', 'Private')` · `@{ Nom = 'Anna' }` |
| Condició | `if ($p -eq 'Public') { … } else { … }` |
| Bucle | `foreach ($x in $llista) { … }` |
| Funció i paràmetres | `function Get-Mac { … }` · `param([string]$Registre)` |
| Errors | `try { … } catch { … }` |

Comparadors: `-eq` igual · `-ne` diferent · `-gt` més gran · `-like` amb comodins · `-match` expressió regular.

## Apartats, què fer i com comprovar-ho

| Apartat | Què has de fer | Comprovació principal |
|---|---|---|
| a.1 | Explicar les ordres i els controls dels teus guions | Taula amb el perquè i l'enllaç oficial |
| b.1 | Depurar un guió teu | `Set-PSDebug`, `Set-StrictMode`, punt d'interrupció, `try`/`catch` |
| c.1 | Llegir un guió de Microsoft que configura el sistema | Enllaç, origen, explicació per parts |
| d.1 | Posar una finestra a un altre guió de consola | Guió original intacte i finestra que el crida |
| e.1 | Perfil de xarxa públic/privat | Canvi en les dues direccions |
| e.2 | MAC de la porta d'enllaç | Registre amb interfície, MAC, data i hora; avís de canvi |
| e.3 | Alta d'usuaris a l'AD | Creat per `tecnic1` a la UO delegada; fora no pot |
| e.4 | Dades de l'equip amb pestanyes | Fitxer de resum i comparació amb l'Administrador de tasques |
| e.5 | Guió propi (frontend d'nmap) | Resultats i `dades_asix2_GrupX.txt` |
| f.1 | MAC sense finestra | Codis 0, 2 i 1 provats |
| g.1 | El mateix guió a Windows i Linux | `pwsh` als dos, mateixa sortida |
| h.1 | Ajuda i cmdlets | `Get-Command`, `Get-Help -Examples`, `Get-Member` |
| i.1 | Documentació | `Get-Help` dels guions, fitxes i inventari |

## Una finestra en cinc passos

1. **Carrega** la biblioteca: `Add-Type -AssemblyName System.Windows.Forms, System.Drawing`.
2. **Crea** la finestra i els controls: `New-Object System.Windows.Forms.Form`.
3. **Col·loca'ls:** `Location`, `Size` i `$form.Controls.Add(…)`.
4. **Digues què passa** amb cada clic: `$boto.Add_Click({ … })`.
5. **Mostra-la:** `[void]$form.ShowDialog()`.

| Control | Per a què |
|---|---|
| `Label` · `TextBox` · `Button` | Text fix · casella per escriure · acció |
| `ComboBox` (`DropDownList`) | Triar d'una llista tancada: evita errors (e.3) |
| `ListView` · `TabControl` | Taula amb columnes i desplaçament · pestanyes (e.4) |

## Com es fa cada guió

| Guió | Idea principal |
|---|---|
| e.1 Perfil de xarxa | Llegeix el perfil amb `Get-NetConnectionProfile` i el canvia amb `Set-NetConnectionProfile`. Cal ser administrador. Una xarxa de domini no es pot canviar |
| e.2 MAC | Troba la ruta `0.0.0.0/0`, fa un `ping`, llegeix la MAC amb `Get-NetNeighbor`, la compara amb l'última i escriu el registre |
| e.3 Alta a l'AD | El guió no dona permisos: té els de qui l'obre. Per això s'obre com a `tecnic1` (`runas`) |
| e.4 Dades de l'equip | `Get-CimInstance`, `Get-NetIPAddress`, `Get-Process` i `Get-Service`, una pestanya per a cada tema |
| e.5 Guió propi | Diferent dels anteriors. Amb nmap: `-sn` i sortida XML (`-oX`), i **només a la xarxa del teu grup** |
| f.1 MAC sense finestra | Paràmetres, registre i codi: 0 sense canvi, 2 canvi, 1 error. La [RA3](../RA3/06-g1-programador-tasques-mac.md) el programa |

Per provar un canvi de MAC sense atacar ningú, escriu una MAC falsa al fitxer d'estat i torna a comprovar.

## Interactiu o no interactiu

| Interactiu (e.2) | No interactiu (f.1) |
|---|---|
| Finestres i `Read-Host` | Cap finestra ni pregunta |
| L'usuari escriu les dades | Les dades són **paràmetres** |
| El resultat es veu a la pantalla | El resultat va a un **registre** |
| — | Acaba amb `exit` i un **codi** |

## Llegir un guió d'altri abans d'executar-lo (c.1 i d.1)

1. **Origen:** PowerShell Gallery o GitHub de Microsoft. Mira qui el publica i apunta l'enllaç.
2. **Baixa'l sense executar-lo:** `Save-Script` o `Invoke-WebRequest -OutFile`. Mai `Invoke-Expression` directament des d'Internet.
3. **Mira la signatura:** `Get-AuthenticodeSignature`.
4. **Llegeix-lo:** ajuda, `param`, funcions i les ordres que **canvien** coses.

La c.1 i la d.1 demanen dos guions **diferents**. A la d.1, el *frontend* crida el guió original amb `&` i no el modifica.

## Windows PowerShell i PowerShell 7 (g.1)

| | Windows PowerShell 5.1 | PowerShell 7 |
|---|---|---|
| Programa | `powershell.exe` | `pwsh` |
| Sistemes | Només Windows | Windows, Linux i macOS |
| Windows Forms | Sí | Només a Windows |

A Linux tampoc no funcionen `Get-Service`, `Get-NetIPAddress` ni `Get-CimInstance`. Dins del guió, `$IsWindows` i `$IsLinux` diuen on ets.

## Ordres que cal conèixer

| Per a… | Ordre |
|---|---|
| Trobar i entendre | `Get-Command` · `Get-Help -Examples` · `Get-Member` |
| Finestres | `Add-Type -AssemblyName System.Windows.Forms` · `Add_Click` · `ShowDialog()` |
| Errors | `try` / `catch` · `-ErrorAction Stop` · `Set-StrictMode -Version Latest` |
| Depurar | `Set-PSDebug -Trace 1` · F9 i F5 a VS Code |
| Guions d'altri | `Find-Script` · `Save-Script` · `Get-AuthenticodeSignature` |
| Xarxa | `Get-NetConnectionProfile` · `Get-NetRoute` · `Get-NetNeighbor` |
| Active Directory | `New-ADUser` · `Add-ADGroupMember` |
| Portabilitat | `pwsh` · `$IsWindows` · `$IsLinux` |

## Els cinc errors més habituals

1. Un guió que funciona però que no saps explicar.
2. `try` / `catch` sense `-ErrorAction Stop`: no captura res.
3. Executar un guió baixat sense haver-lo llegit.
4. Deixar una finestra o un `Read-Host` a la versió per a tasca programada.
5. Provar l'alta d'usuaris amb l'administrador del domini: no demostra la delegació.

## Si no funciona

| Què veus | Què has de mirar |
|---|---|
| *Access denied* en canviar el perfil | PowerShell no és d'administrador |
| El guió no dona error, però el resultat és estrany | Una propietat mal escrita: `Set-StrictMode -Version Latest` |
| El `catch` no captura l'error | Falta `-ErrorAction Stop` al cmdlet |
| La finestra es tanca de seguida | Has fet servir `Show()` en lloc de `ShowDialog()` |
| No troba la MAC de la porta d'enllaç | Falta el `ping` abans, o hi ha dues interfícies: mira la mètrica |
| Els accents surten malament a la finestra | Desa el guió en UTF-8 **amb** BOM (PowerShell 5.1) |
| El guió no arrenca a Linux | Finals de línia `CRLF` o BOM: desa'l amb `LF` i UTF-8 **sense** BOM |
| `$IsWindows` és buit | L'has executat amb `powershell.exe` i no amb `pwsh` |
| `Get-Help` no té exemples | Falta `Update-Help`, com a administrador |
| `Get-Help` del teu guió només dona la sintaxi | Falta la línia en blanc entre `#!` i `<#` |

## Abans de lliurar

- **a.1:** taula per guió amb el **perquè** de cada peça i l'enllaç a Microsoft Learn, no a un fòrum.
- **b.1:** l'error de partida, una captura de cada eina i el guió corregit.
- **c.1 i d.1:** enllaços, explicació per parts, i la prova que el guió original no s'ha tocat.
- **e.1 a e.5:** captures abans i després, i una comprovació **fora del guió**. A l'e.3, la prova negativa amb `tecnic1`.
- **f.1:** els tres casos amb `$LASTEXITCODE` i les línies del registre.
- **g.1:** el **mateix fitxer** executat als dos sistemes, amb les dues sortides.
- **h.1:** com has trobat cada cmdlet, l'ajuda consultada i on l'has fet servir.
- **i.1:** ajuda dins del guió (`.SYNOPSIS`, `.PARAMETER`, `.EXAMPLE`, `.NOTES`), una fitxa per guió i l'inventari.
