[M06](../../README.md) › **Projecte 2 (PR2)** › **RA1 · Servei de directori**

# M06 · PR2 · RA1 — Administració del servei de directori

Guia de consulta del CFGS ASIX (curs 2026-27). Al PR2 tornes a tenir un domini d'Active Directory. El que ja vas aprendre al PR1 (instal·lar el DC, crear objectes, unir clients) no es torna a explicar aquí: la pàgina de [context](00-infraestructura.md) t'hi porta. El que és nou al PR2 és **delegar** la gestió d'una part del directori, **cercar** objectes amb filtres LDAP, **comprovar** les GPO i **documentar** els canvis. Les impressores s'avaluen a la [RA5](../RA5/README.md). **No substitueix la rúbrica oficial ni les indicacions del professorat.**

Versió 1.0 · 18/12/2026 · També la tens en PDF: [`pdf/PR2_M06_RA1_Guia.pdf`](pdf/PR2_M06_RA1_Guia.pdf) · Resum: [`RESUM.md`](RESUM.md)

> **Rúbrica en revisió.** Aquesta guia segueix la proposta de rúbrica del PR2 que el professorat està validant (4 files, 12 punts). Si alguna fila canvia, la guia s'actualitzarà.

## Índex

| Apartat | Què has de saber |
|---|---|
| [Teoria · El directori al PR2: què hi ha de nou](01-teoria-directori-pr2.md) | Permisos i delegació, filtres LDAP, aplicació i comprovació de les GPO i documentació |
| [Context · La RA1 dins del PR2](00-infraestructura.md) | Què és nou al PR2, on tens el que ja vas fer al PR1, l'estructura d'exemple i les màquines |
| [d.3 · Delegar l'administració d'una UO a un grup](02-d3-delegacio-uo.md) | Donar a un grup de tècnics permís per gestionar els comptes d'una sola UO i demostrar-ho amb una prova positiva i una de negativa |
| [f.1 · Cercar objectes del directori amb filtres LDAP](03-f1-filtres-ldap.md) | Escriure filtres LDAP i fer-los servir amb PowerShell, `dsquery` i una consulta desada |
| [i.1 · Forçar i comprovar l'aplicació de les GPO](04-i1-gpupdate-gpresult.md) | `gpupdate /force`, `gpresult` i la consola de resultats, amb la sortida comentada |
| [j.1 · Documentar els canvis del directori al PR2](05-j1-documentacio.md) | Documentar UO, grups, delegació i GPO a partir de les dades del servidor |

## Com fer servir aquesta guia

Comença per la [teoria](01-teoria-directori-pr2.md) i el [context](00-infraestructura.md). L'ordre de treball és el de l'índex: primer l'estructura i la delegació (d.3), després les cerques (f.1), les GPO (i.1) i, al final, la documentació (j.1). Substitueix sempre `X` i `grupX.xxx.yyy` pels valors del teu grup.

## Fonts

- Proposta de rúbrica PR2 - M06 (RA1) i enunciat PR2.1.
- Teoria Base 0374 (MP06), RA1 (*Administració del servei de directori*).
- Microsoft Learn: *Delegating administration by using OU objects*, *dsacls*, *LDAP search filter syntax*, *Get-ADObject*, *gpupdate*, *gpresult*, *Group Policy Results*, *Get-GPOReport*.

Les ordres s'han contrastat amb la documentació oficial, però **no s'han provat al laboratori**: comprova-les al teu entorn i fes instantànies abans de les accions de risc.
