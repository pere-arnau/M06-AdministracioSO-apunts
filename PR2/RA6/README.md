[M06](../../README.md) › **Projecte 2 (PR2)** › **RA6 · Integració de sistemes**

# M06 · PR2 · RA6 — Integració de sistemes operatius lliures i propietaris

Guia de consulta del CFGS ASIX (curs 2026-27). La RA6 del PR2 tracta els **serveis compartits en una xarxa dividida en zones**: la connectivitat entre les zones de l'IPFire i entre grups, el correu, el webmail i el Jabber del Zentyal, el **disc iSCSI** del clúster Hyper-V, i la comprovació de tot des de clients **Windows i Linux**. El que ja es va fer al PR1 (SMB, NFS *BackUps*, permisos, VirtualBox) no es repeteix. **No substitueix la rúbrica oficial ni les indicacions del professorat.**

Versió 1.0 · 18/12/2026 · També la tens en PDF: [`pdf/PR2_M06_RA6_Guia.pdf`](pdf/PR2_M06_RA6_Guia.pdf) · Resum: [`RESUM.md`](RESUM.md)

> **Rúbrica en revisió.** Aquesta guia segueix la proposta de rúbrica del PR2 que el professorat està validant (5 files, 15 punts). Si alguna fila canvia, la guia s'actualitzarà.

## Índex

| Apartat | Què has de saber |
|---|---|
| [Teoria · Integrar sistemes en una xarxa dividida en zones](01-teoria-integracio-pr2.md) | Zones del tallafocs i forats, serveis de comunicació que comparteixen recursos (correu, webmail, Jabber), compartir discos amb iSCSI i per què el fa servir un clúster, i com es comprova des de sistemes diferents |
| [Context · La RA6 dins del PR2](00-infraestructura.md) | Les zones, les màquines, qui comparteix què amb qui i la relació amb el PR1 |
| [c.1 · Connectivitat entre les zones del tallafocs i entre grups](02-c1-connectivitat-zones.md) | Comprovar que els sistemes de les diferents zones de l'IPFire (Red, Green, Orange i Blue) i dels altres grups es veuen quan s'han de veure i no es veuen quan no toca, i resoldre i registrar les incidències (rutes, NAT, redirecció de ports, forats de la DMZ, ACL). |
| [d.1 · Serveis del PR2 que comparteixen recursos i en quin sistema funcionen](03-d1-serveis-compartits.md) | Fer l'inventari dels serveis del PR2 que comparteixen recursos en xarxa (correu, missatgeria, webmail, disc iSCSI, NFS de les còpies, impressores): en quin sistema funciona cada un, qui el fa servir des de quin sistema, per quin port i per a què serveix. |
| [e.1 · LUN iSCSI per al clúster Hyper-V (testimoni de 5 GB i dades de 40 GB)](04-e1-lun-iscsi.md) | Crear al TrueNAS del grup (o a un Windows Server) dos discos iSCSI, un de 5 GB per al testimoni del clúster i un de 40 GB per a les dades, publicar-los només als dos nodes Hyper-V, i connectar-los des dels nodes amb l'iniciador iSCSI de Windows. |
| [f.1 · Comprovar els serveis compartits des de clients Windows i Linux](05-f1-comprovar-serveis.md) | Demostrar que cada servei compartit del PR2 funciona per als seus usuaris, des d'un client Windows i des d'un client Linux: correu amb Thunderbird, webmail, Jabber i els discos iSCSI als nodes. |
| [h.1 · Documentar la configuració dels serveis compartits del PR2](06-h1-documentacio.md) | Fer una fitxa per a cada servei compartit del PR2 (correu, webmail, Jabber, iSCSI, NFS de les còpies, impressió) perquè un altre tècnic el pugui entendre, comprovar i tornar a muntar. |

## Com fer servir aquesta guia

Comença per la [teoria](01-teoria-integracio-pr2.md) i el [context](00-infraestructura.md). La c.1 (connectivitat) es fa al llarg de tot el projecte: comença el registre d'incidències el primer dia. Després segueix l'ordre del context. Substitueix sempre `X` (número de grup), `grupX.lan` i les adreces pels valors del teu grup.

## Fonts

- Proposta de rúbrica PR2 - M06 (RA6) i enunciats PR2.2 (Zentyal, zones de l'IPFire) i PR2.3 (clúster Hyper-V, iSCSI al TrueNAS).
- Teoria Base 0374 (MP06), RA6.
- Documentació oficial: IPFire (*Default policy*, *DMZ pinholes*), TrueNAS 25.10 (*Adding iSCSI Block Shares*), Microsoft Learn (mòduls `iSCSI` i `IscsiTarget`, *Failover Clustering*), Zentyal 8.1 (correu, SOGo, Jabber), Mozilla Thunderbird.

Les ordres s'han contrastat amb la documentació oficial, però **no s'han provat al laboratori**: comprova-les al teu entorn i fes instantànies abans de les accions de risc (sobretot abans de formatar els discos iSCSI).
