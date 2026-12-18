[M06](../../README.md) › **Projecte 2 (PR2)** › [RA7 · Guions](README.md)

[← Anterior: Teoria](01-teoria-guions-pr2.md) · [Inici](README.md) · [Següent: a.1 →](02-a1-explicar-ordres.md)

# Context · La RA7 dins del PR2: guions d'administració amb PowerShell

> **Què has de saber:** Quins guions es fan a la RA7 del PR2, a quines màquines, en quin ordre i com es relacionen amb altres RA.

L'enunciat del PR2.3 demana «programes amb PowerShell i Windows Forms per automatitzar i controlar certs temes de xarxa i seguretat». Són els guions de la fila **e** (e.1 a e.5). Al seu voltant, la rúbrica avalua que els entenguis (a.1), que els sàpigues depurar (b.1), que llegeixis i adaptis guions de Microsoft (c.1, d.1), que en facis la versió no interactiva (f.1), que funcionin a Windows i a Linux (g.1), que facis servir l'ajuda (h.1) i que els documentis (i.1).

## Els guions i les màquines

| Apartat | Guió | Màquina [FICTÍCIA] | Cal |
|---|---|---|---|
| e.1 | Perfil de xarxa públic/privat | Portàtil o Windows 11 del grup | Administrador |
| e.2 | MAC de la porta d'enllaç (amb finestra) | Portàtil o Windows 11 | — |
| e.3 | Alta d'usuaris a l'AD | Windows 11 del domini (o el controlador de domini) | RSAT, el tècnic delegat de la RA1 |
| e.4 | Dades de l'equip (com l'Administrador de tasques) | Qualsevol Windows | — |
| e.5 | Guió propi (exemple: frontend d'nmap) | Windows 11 a la xarxa del grup | nmap, administrador |
| f.1 | MAC de la porta d'enllaç (sense finestra) | Windows Server o Windows 11 | — |
| g.1 | Un guió a Windows i a Linux | Windows 11 i Ubuntu del PR2 | PowerShell 7 |
| c.1, d.1 | Dos guions de Microsoft diferents: un de configuració llegit (c.1) i un de consola amb finestra (d.1) | Qualsevol Windows | Internet |

> Substitueix `X` (número de grup), el domini i les adreces pels valors reals del teu grup.

## Ordre de treball recomanat

1. **Teoria, ajuda (h.1) i primer guió amb finestra (e.1).** Explica'l a mesura que el fas (a.1).
2. **Guió de la MAC (e.2)** i la seva **versió no interactiva (f.1)**. Després la RA3 la programa (g.1).
3. **Alta d'usuaris (e.3)**, quan la delegació de la RA1 (d.3) funcioni.
4. **e.4 i e.5.** Durant tot el procés, guarda els errors que trobis: són la base de la **depuració (b.1)**.
5. **Guions de Microsoft (c.1, d.1)** i **PowerShell 7 a Linux (g.1)**.
6. **Documentació (i.1)** de tots els guions.

## Relació amb altres RA i amb el PR1

- **PR1:** no hi havia RA7. La g.2 de la rúbrica (Vagrant) ja es va avaluar a la RA3 del PR1 i surt del PR2.
- **RA1 del PR2 (d.3):** la delegació de la UO que fa servir el guió d'alta d'usuaris (e.3).
- **RA2 del PR2 (f.1):** l'Administrador de tasques i `Get-Process`; el guió de la e.4 en fa la seva versió.
- **RA3 del PR2 (g.1):** programa la versió no interactiva del guió de la MAC (f.1) amb el Programador de tasques.
- **Seguretat (PR2.2):** el guió de la MAC detecta l'enverinament ARP.

---
[← Anterior: Teoria](01-teoria-guions-pr2.md) · [Inici](README.md) · [Següent: a.1 →](02-a1-explicar-ordres.md)
