[M06](../../README.md) › **Projecte 2 (PR2)** › [RA2 · Processos i alta disponibilitat](README.md)

[← Anterior: Teoria](01-teoria-processos-ha.md) · [Inici](README.md) · [Següent: a.1 →](02-a1-tipus-estats-fils.md)

# Context · La RA2 dins del PR2: processos dels serveis i clúster d'alta disponibilitat

> **Què has de saber:** Quines màquines i serveis intervenen a la RA2 del PR2, on es treballa cada apartat i què ja vas fer al PR1.

Al PR1 la RA2 es va centrar en **engegar i comprovar serveis** a cada plataforma (portàtil, Vagrant, Proxmox, AWS, Isard) i en documentar-ne les dependències. **Al PR2 no es repeteix res d'això.** La RA2 del PR2 té dues parts: **mirar els processos per dins** (estats, fils, `/proc`, control i prioritat) i el **clúster d'alta disponibilitat** del PR2.1 (Corosync, Pacemaker i Galera), més la detecció d'un **procés no identificat** a l'entorn d'atacs de la Fita 2.

## Les màquines

| Màquina | Sistema | Adreça [FICTÍCIA] | Paper a la RA2 |
|---|---|---|---|
| `ha1`, `ha2`, `ha3` | AlmaLinux 10 (Vagrant, PR2.1) | 192.168.56.11–13 | Nodes del clúster: Corosync, Pacemaker, Apache (`httpd`) amb HTTPS, MariaDB Galera |
| IP flotant | — | 192.168.56.10 (`web.grupX.lan`) | Adreça del servei web, la mou Pacemaker |
| Windows Server del grup | Windows Server | — | Processos i serveis de Windows (a.1, f.1, h.1) |
| Víctima de l'entorn d'atacs | La de la Fita 2 (Linux o Windows) | — | Procés no identificat (h.1, e.1) |

> Substitueix `X` (número de grup) i les adreces pels valors reals del teu grup.

## On es treballa cada apartat

| Apartat | On | Què |
|---|---|---|
| a.1 | Un node del clúster i el Windows Server | Tipus, estats i fils dels processos dels serveis |
| d.1 | Nodes del clúster | Arrencada en ordre: Corosync, Pacemaker, Galera (*bootstrap*) |
| e.1 | Víctima de l'entorn d'atacs | `/proc` del procés no identificat |
| f.1 | Un node del clúster i el Windows Server | `top`/`htop`, `nice`/`renice`, Administrador de tasques, `Get-Process` |
| g.1 | Nodes del clúster | Caiguda d'un i dos nodes, quòrum i recuperació |
| h.1 | Víctima de l'entorn d'atacs | Detectar, aturar i treure la persistència |
| i.1 | Documentació | Processos del clúster i dependències entre nodes |

## Ordre de treball recomanat

1. **Processos per dins (a.1, f.1):** a qualsevol màquina, des del primer dia.
2. **Clúster (d.1, g.1, i.1):** quan el clúster del PR2.1 ja funcioni.
3. **Procés no identificat (h.1, e.1):** a la Fita 2, després de les proves d'atac.

## Relació amb altres RA i amb el PR1

- **PR1 · RA2:** la teoria bàsica, `systemctl`, `services.msc`, l'arrencada i les dependències entre serveis de diferents màquines. Aquí es fan servir però no s'avaluen de nou.
- **RA3 del PR2:** les tasques programades (`cron`). A l'h.1 s'hi busca la persistència; a la RA3 es configuren les tasques bones.
- **RA6 del PR2:** el clúster de Windows (Hyper-V) i el disc testimoni. El de la RA2 és el de Linux.
- **Assignatura de seguretat:** l'atac en si. A la RA2 només es fa la part de l'administrador (detectar i aturar).

---
[← Anterior: Teoria](01-teoria-processos-ha.md) · [Inici](README.md) · [Següent: a.1 →](02-a1-tipus-estats-fils.md)
