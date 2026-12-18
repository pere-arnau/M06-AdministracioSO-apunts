[M06](../../README.md) › **Projecte 2 (PR2)** › [RA1 · Servei de directori](README.md)

[← Anterior: Teoria](01-teoria-directori-pr2.md) · [Inici](README.md) · [Següent: d.2 →](02-d2-impressora-gpo.md)

# Context · La RA1 dins del PR2

> **Què has de saber:** Quines files de la RA1 són noves al PR2, on tens explicades les que ja vas fer al PR1 i amb quines màquines treballes.

Al PR2 tornes a muntar un **controlador de domini** (WS1, ara en una VM del Proxmox) i hi uneixes el client **WC1**. Això ja ho vas aprendre al PR1, i aquí no s'explica de nou: segueix les pàgines del PR1 amb les dades del PR2.

| Ja ho tens al PR1 | Pàgina |
|---|---|
| Objectes del directori | [PR1 · a.1](../../PR1/RA1/01-a1-objectes.md) |
| Usuaris, grups i GPO | [PR1 · b.1](../../PR1/RA1/02-b1-usuaris-grups-gpo.md) |
| Instal·lació i promoció del DC | [PR1 · c.1](../../PR1/RA1/03-c1-instal-lacio.md) |
| Configuració del DC | [PR1 · d.1](../../PR1/RA1/04-d1-configuracio-dc.md) |
| Inici de sessió amb un compte del domini | [PR1 · g.1](../../PR1/RA1/09-g1-sessio-windows.md) |
| Unir un Windows al domini | [PR1 · h.1](../../PR1/RA1/11-h1-client-windows.md) |
| Documentació | [PR1 · j.1](../../PR1/RA1/14-j1-documentacio.md) |

## El que és nou al PR2

El PR2 afegeix **impressores** al directori i la comprovació de les **GPO**:

| Apartat | Què has de fer |
|---|---|
| [d.2](02-d2-impressora-gpo.md) | Assignar una impressora de xarxa als usuaris o als equips del domini per GPO |
| [i.1](03-i1-gpupdate-gpresult.md) | Forçar l'aplicació de les GPO i comprovar-ne el resultat, amb ordres i amb la consola |

L'**e.1** (impressores a l'AD) està pendent d'una decisió del professorat, perquè ara mateix coincideix amb la RA5 e.1. Mentrestant, segueix la pàgina [RA5 · e.1](../RA5/07-e1-cua-publicada-ad.md).

## Màquines

| Màquina | Paper a la RA1 del PR2 |
|---|---|
| **WS1** | DC del domini del grup i servidor d'impressió (RA5) |
| **WC1** | Client Windows 11 del domini |
| Impressora `Aula-BN` | La cua compartida del WS1 que crees a la [RA5](../RA5/07-e1-cua-publicada-ad.md) |

Substitueix `X`, `grupX.xxx.yyy` i els noms d'exemple pels del teu grup.
