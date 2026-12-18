[M06](../../README.md) › **Projecte 2 (PR2)** › **RA7 · Guions**

# M06 · PR2 · RA7 — Guions d'administració amb PowerShell

Guia de consulta del CFGS ASIX (curs 2026-27). La RA7 del PR2 tracta els **guions de PowerShell** per administrar sistemes: entendre i explicar el que escrius, **depurar-lo**, **llegir i adaptar** guions publicats per Microsoft, fer guions amb **finestra** (Windows Forms) per a la xarxa, la seguretat, l'Active Directory i la informació de l'equip, fer-ne la versió **no interactiva**, fer-los funcionar a **Windows i a Linux** amb PowerShell 7, fer servir l'**ajuda** i **documentar-los**. **No substitueix la rúbrica oficial ni les indicacions del professorat.**

Versió 1.0 · 18/12/2026 · També la tens en PDF: [`pdf/PR2_M06_RA7_Guia.pdf`](pdf/PR2_M06_RA7_Guia.pdf) · Resum: [`RESUM.md`](RESUM.md)

> **Rúbrica en revisió.** Aquesta guia segueix la proposta de rúbrica del PR2 que el professorat està validant (13 files, 39 punts, el mateix total que ara). Si alguna fila canvia, la guia s'actualitzarà.

## Índex

| Apartat | Què has de saber |
|---|---|
| [Teoria · Guions de PowerShell](01-teoria-guions-pr2.md) | Per què fer guions, cmdlets i objectes, estructures del llenguatge, execució segura, Windows Forms, errors, guions no interactius i portabilitat |
| [Context · La RA7 dins del PR2](00-infraestructura.md) | Els guions, les màquines, l'ordre de treball i la relació amb altres RA |
| [a.1 · Explicar les ordres de PowerShell i de Windows Forms que fas servir](02-a1-explicar-ordres.md) | Explicar, amb paraules teves, què fa cada cmdlet, cada estructura i cada control de Windows Forms dels teus guions, i enllaçar la documentació oficial de cada un. |
| [b.1 · Depurar un guió propi](03-b1-depuracio.md) | Fer servir les eines de depuració de PowerShell (seguiment amb Set-PSDebug, punts d'interrupció a Visual Studio Code, Set-StrictMode i gestió d'errors amb try/catch) per trobar i corregir errors d'un guió teu. |
| [c.1 · Interpretar un guió de configuració del sistema publicat per Microsoft](04-c1-interpretar-guio.md) | Trobar un guió de configuració del sistema al PowerShell Gallery o en un repositori GitHub de Microsoft, descarregar-lo sense executar-lo, llegir-lo i explicar què fa i què canvia al sistema, pas a pas. |
| [d.1 · Adaptar un guió de consola amb una finestra (frontend)](05-d1-adaptar-frontend.md) | Agafar un guió de Microsoft que funciona en mode consola, escriure una finestra de Windows Forms que demana els paràmetres i el crida, i mostrar el resultat a la finestra. |
| [e.1 · Guió amb finestra per canviar el perfil de xarxa (públic o privat)](06-e1-xarxa-publica-privada.md) | Fer un guió amb finestra (Windows Forms) que mostri les xarxes Ethernet i wifi de l'equip amb el seu perfil i que, amb un botó, canviï la xarxa triada de pública a privada o de privada a pública. |
| [e.2 · Guió amb finestra que detecta si ha canviat la MAC de la porta d'enllaç](07-e2-mac-porta-enllac.md) | Fer un guió amb finestra que trobi la porta d'enllaç i la seva adreça MAC, la compari amb la de l'última comprovació, avisi si ha canviat i escrigui a un fitxer de text la interfície, la MAC, la data i l'hora. |
| [e.3 · Guió amb finestra per donar d'alta usuaris a l'Active Directory amb delegació d'UO](08-e3-alta-usuaris-ad.md) | Fer un formulari senzill, amb llistes desplegables, que creï usuaris a l'Active Directory dins de la UO delegada, i que el faci servir un tècnic que només té permisos sobre aquella UO. |
| [e.4 · Guió amb finestra que mostra les dades de l'equip, com un administrador de tasques](09-e4-administrador-tasques.md) | Fer un guió amb finestra, amb pestanyes i llistes amb barres de desplaçament, que mostri les dades importants de l'equip (sistema, maquinari, xarxa, processos i serveis actius) i en desi un resum en un fitxer de text. |
| [e.5 · Guió d'administració propi amb finestra (exemple: un frontend d'nmap)](10-e5-guio-propi.md) | Dissenyar i fer un guió d'administració propi, amb finestra, diferent dels anteriors. L'exemple és un frontend d'nmap que descobreix els equips de la xarxa del grup i desa el resultat en un fitxer. |
| [f.1 · Crear i provar la versió no interactiva del guió de la MAC](11-f1-mac-no-interactiu.md) | Convertir el guió de la MAC de la e.2 en una versió sense finestres que rep les dades com a paràmetres, escriu un registre i acaba amb un codi de sortida, i provar-la en els tres casos (sense canvi, amb canvi i amb error). |
| [g.1 · Implantar el mateix guió a Windows i a Linux amb PowerShell 7](12-g1-pwsh-windows-linux.md) | Instal·lar PowerShell 7 (pwsh) a Windows i a l'Ubuntu del PR2, i fer que un mateix guió funcioni als dos sistemes, decidint què és portable i què depèn del sistema. |
| [h.1 · Consultar l'ajuda i fer servir els cmdlets de PowerShell](13-h1-ajuda-cmdlets.md) | Trobar el cmdlet que cal per a una tasca, llegir-ne l'ajuda i els exemples, descobrir quines propietats tenen els objectes que retorna, i fer-ho servir als teus guions. |
| [i.1 · Documentar els guions creats](14-i1-documentacio.md) | Documentar cada guió perquè un altre el pugui fer servir i mantenir: ajuda dins del mateix guió (Get-Help), requisits, ús, proves fetes i un inventari de tots els guions del PR2. |

## Com fer servir aquesta guia

Comença per la [teoria](01-teoria-guions-pr2.md) i el [context](00-infraestructura.md). Després segueix l'ordre de treball del context: primer l'ajuda (h.1) i el primer guió amb finestra (e.1), i al final la documentació (i.1). Substitueix sempre `X` (número de grup), el domini i les adreces pels valors del teu grup.

Els guions d'aquesta guia són **exemples** per entendre com es fa. Pots partir-ne, però el teu ha de ser teu: l'has de saber explicar línia per línia (a.1).

## Fonts

- Proposta de rúbrica PR2 - M06 (RA7) i enunciat PR2.3 (punt 1, SSOO: automatització amb PowerShell i Windows Forms).
- Teoria Base 0374 (MP06), RA7.
- Documentació oficial: Microsoft Learn (PowerShell, mòduls `NetConnection`, `NetTCPIP`, `ActiveDirectory`, `ScheduledTasks`, .NET `System.Windows.Forms`), PowerShell Gallery, nmap.org.

Els guions s'han contrastat amb la documentació oficial, però **no s'han provat al laboratori**: prova'ls al teu entorn, primer en una màquina de proves.
