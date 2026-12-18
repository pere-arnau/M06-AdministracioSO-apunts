[M06](../../README.md) › **Projecte 2 (PR2)** › [RA7 · Guions](README.md)

# Resum · PR2 · RA7 · Guions d'administració

[Inici](README.md)

Aquest resum recull el que has de saber i fer a la RA7 del PR2. Tens la teoria a la pàgina de [teoria](01-teoria-guions-pr2.md) i el detall de cada apartat a la [wiki](README.md).

## La idea en un paràgraf

Un guió fa una tasca **sempre igual** i deixa constància de com es fa. PowerShell treballa amb **objectes** (cmdlets Verb-Nom, canonada, `Get-Member`). Amb **Windows Forms** hi poses una finestra: controls, **esdeveniments** (`Add_Click`) i `ShowDialog()`. Per a una tasca programada, el guió ha de ser **no interactiu**: paràmetres, registre i codi de sortida. Abans d'executar un guió d'altri, **llegeix-lo**. I documenta'ls tots perquè un altre els pugui fer servir.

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
