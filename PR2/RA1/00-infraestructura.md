[M06](../../README.md) › **Projecte 2 (PR2)** › [RA1 · Servei de directori](README.md)

[← Anterior: Teoria](01-teoria-directori-pr2.md) · [Inici](README.md) · [Següent: d.3 →](02-d3-delegacio-uo.md)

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

| Apartat | Què has de fer |
|---|---|
| [d.3](02-d3-delegacio-uo.md) | Delegar la gestió dels comptes de la UO `Usuaris` al grup `G_Suport` i demostrar-ho |
| [f.1](03-f1-filtres-ldap.md) | Cercar objectes del domini amb filtres LDAP (PowerShell, `dsquery` i consulta desada) |
| [i.1](04-i1-gpupdate-gpresult.md) | Forçar l'aplicació de les GPO i comprovar-ne el resultat, amb ordres i amb la consola |
| [j.1](05-j1-documentacio.md) | Documentar el que és nou: UO, grups, delegació i GPO |

Aquestes files segueixen la **proposta de rúbrica** que el professorat està validant. Si alguna canvia, la guia s'actualitzarà.

## Estructura d'exemple del PR2

| Objecte | Nom d'exemple | Per a què |
|---|---|---|
| UO arrel del grup | `GrupX` | Tot el que crea el grup, separat dels contenidors per defecte |
| UO | `GrupX/Usuaris` | Comptes de l'empresa, delegada a `G_Suport`, amb la `GPO-Usuaris` |
| UO | `GrupX/Equips-Aula` | WC1 i els clients, amb la GPO d'equip (i la de la impressora de la RA5) |
| Grup | `G_Suport` | Tècnics de suport (delegació) |
| Usuari | `tecnic1` | Tècnic de prova, membre de `G_Suport` |

**Les impressores no són a la RA1.** Al PR2, tot el que és impressió (publicar-les a l'AD i repartir-les per GPO) s'avalua a la [RA5](../RA5/README.md).

## Màquines

| Màquina | Paper a la RA1 del PR2 |
|---|---|
| **WS1** | DC del domini del grup |
| **WC1** | Client Windows 11 del domini |

Substitueix `X`, `grupX.xxx.yyy` i els noms d'exemple pels del teu grup.
