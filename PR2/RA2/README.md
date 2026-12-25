[M06](../../README.md) › **Projecte 2 (PR2)** › **RA2 · Processos i alta disponibilitat**

# M06 · PR2 · RA2 — Administració de processos del sistema

Guia de consulta del CFGS ASIX (curs 2026-27). La RA2 del PR2 tracta els **processos per dins** (estats, fils, `/proc`, prioritats, eines de control a Linux i a Windows), el **clúster d'alta disponibilitat** del PR2.1 (Corosync, Pacemaker i MariaDB Galera: arrencada, proves de caiguda i documentació) i la detecció d'un **procés no identificat** amb persistència. El que ja es va fer al PR1 (engegar i comprovar serveis a cada plataforma) no es repeteix. **No substitueix la rúbrica oficial ni les indicacions del professorat.**

Versió 1.1 · 25/12/2026 · També la tens en PDF: [`pdf/PR2_M06_RA2_Guia.pdf`](pdf/PR2_M06_RA2_Guia.pdf) · Resum: [`RESUM.md`](RESUM.md)

> **Rúbrica en revisió.** Aquesta guia segueix la proposta de rúbrica del PR2 que el professorat està validant (7 files, 21 punts). Si alguna fila canvia, la guia s'actualitzarà.

## Índex

| Apartat | Què has de saber |
|---|---|
| [Teoria · Processos per dins, alta disponibilitat i processos sospitosos](01-teoria-processos-ha.md) | Estats i fils vistos amb les eines, interrupcions i excepcions, /proc, quòrum, gestor de recursos i replicació, i persistència |
| [Context · La RA2 dins del PR2](00-infraestructura.md) | Les màquines, on es treballa cada apartat i la relació amb el PR1 |
| [a.1 · Tipus, estats i fils dels processos dels serveis del PR2](02-a1-tipus-estats-fils.md) | Identificar, als serveis del PR2 (MariaDB, Apache, Corosync, Pacemaker, i un servei de Windows), de quin tipus és cada procés, en quin estat està i quants fils té, i explicar què vol dir cada estat. |
| [d.1 · Engegar els serveis del clúster d'alta disponibilitat en l'ordre correcte](03-d1-inici-cluster-ha.md) | Engegar els serveis del clúster del PR2 (Corosync, Pacemaker i MariaDB Galera) en l'ordre correcte, incloent l'arrencada del primer node de Galera, i saber per què l'ordre importa. |
| [e.1 · Fer servir /proc per identificar un procés i el fitxer que l'ha engegat](04-e1-proc.md) | Fer servir el directori /proc d'un procés (cmdline, exe, cwd, fd, status) per saber exactament què és, quin fitxer l'ha engegat, des d'on i amb quines connexions, i aplicar-ho al procés no identificat de l'h.1. |
| [f.1 · Controlar i seguir processos amb ordres i amb eines gràfiques](05-f1-control-processos.md) | Seguir els processos d'una màquina del PR2 (qui consumeix CPU i memòria) i controlar-los (canviar-ne la prioritat, aturar-los) amb ordres i amb eines gràfiques, a Linux i a Windows. |
| [g.1 · Proves de caiguda del clúster: un node, dos nodes i recuperació](06-g1-proves-cluster.md) | Comprovar que el clúster del PR2 continua donant servei quan cau un node, explicar què passa quan en cauen dos (quòrum) i tornar-lo a deixar operatiu, mirant en cada moment l'estat dels processos implicats. |
| [h.1 · Detectar i aturar un procés no identificat i eliminar-ne la persistència](07-h1-proces-no-identificat.md) | Detectar en una màquina del PR2 un procés que no hauria de ser-hi (per exemple, una connexió cap a fora que s'engega sola), identificar-lo, aturar-lo i eliminar el mecanisme que el torna a engegar (cron o tasques programades). |
| [i.1 · Documentar els processos del clúster d'alta disponibilitat i les dependències entre nodes](08-i1-documentacio-ha.md) | Documentar quins processos formen el clúster del PR2, què fa cadascun, en quin ordre s'engeguen, de què depenen i com es relacionen els tres nodes. |

## Com fer servir aquesta guia

Comença per la [teoria](01-teoria-processos-ha.md) i el [context](00-infraestructura.md). Després segueix l'ordre de treball del context: primer els processos per dins (a.1, f.1), després el clúster (d.1, g.1, i.1) i, a la Fita 2, el procés no identificat (h.1, e.1). Substitueix sempre `X` (número de grup) i les adreces pels valors del teu grup.

## Fonts

- Proposta de rúbrica PR2 - M06 (RA2) i enunciats PR2.1 (clúster HA amb Galera) i PR2.2 (entorn d'atacs).
- Teoria Base 0374 (MP06), RA2.
- Documentació oficial: Red Hat Enterprise Linux 10 (*High availability clusters*, *MariaDB Galera*), ClusterLabs (Pacemaker), MariaDB (Galera), pàgines de manual de Linux (`ps`, `proc`, `top`, `nice`, `crontab`), Microsoft Learn (`Get-Process`, `Get-NetTCPConnection`, `Get-ScheduledTask`).

Les ordres s'han contrastat amb la documentació oficial, però **no s'han provat al laboratori**: comprova-les al teu entorn i fes instantànies abans de les proves de caiguda.
