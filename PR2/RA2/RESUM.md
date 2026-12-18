[M06](../../README.md) › **Projecte 2 (PR2)** › [RA2 · Processos i alta disponibilitat](README.md)

# Resum · PR2 · RA2 · Processos i alta disponibilitat

[Inici](README.md)

Aquest resum recull el que has de saber i fer a la RA2 del PR2. Tens la teoria a la pàgina de [teoria](01-teoria-processos-ha.md) i el detall de cada apartat a la [wiki](README.md).

## La idea en un paràgraf

Els serveis del PR2 són processos amb **estats** (`R`, `S`, `D`, `T`, `Z`) i **fils**, que es veuen amb `ps`, `/proc`, `top`, l'Administrador de tasques i `Get-Process`, i que es poden controlar (prioritat, aturar). El clúster d'alta disponibilitat del PR2.1 té tres peces que s'engeguen **en ordre**: **Corosync** (quòrum), **Pacemaker** (IP flotant i Apache) i **Galera** (base de dades replicada, amb el *bootstrap* al node amb les dades més noves). Amb tres nodes, si en cau un continua; si en cauen dos, s'atura per **quòrum**. I un procés que no hauria de ser-hi es detecta per les seves **connexions**, s'identifica amb `/proc` i s'atura **després** de treure'n la **persistència**.

## Apartats, què fer i com comprovar-ho

| Apartat | Què has de fer | Comprovació principal |
|---|---|---|
| a.1 | Tipus, estat i fils dels processos dels serveis | `ps -eo pid,stat,nlwp,cmd` · `Get-Process` (Threads) |
| d.1 | Engegar el clúster en ordre, amb el *bootstrap* de Galera | `corosync-quorumtool -s` · `pcs status` · `wsrep_cluster_size` |
| e.1 | Investigar un procés amb `/proc` | `cmdline`, `exe`, `status`, `fd` |
| f.1 | Seguir i controlar processos a Linux i Windows | `top`/`htop` · `nice`/`renice` · Administrador de tasques |
| g.1 | Caiguda d'un i dos nodes, i recuperació | Taula dels tres moments |
| h.1 | Detectar, aturar i treure la persistència d'un procés | `ss -tpn` · `crontab -l` · `netstat -ano` · `Get-ScheduledTask` |
| i.1 | Documentar processos, dependències i procediment | Taula, esquema i passos d'arrencada |

## Ordres que cal conèixer

| Per a… | Linux | Windows |
|---|---|---|
| Estat i fils | `ps -eo pid,stat,nlwp,cmd` · `ps -eLf` | `Get-Process` · Administrador de tasques (columna Fils) |
| Consum | `top` · `htop` | Administrador de tasques · `resmon` |
| Prioritat | `nice -n 19 ordre` · `renice -n 5 -p PID` | `PriorityClass` · *Estableix la prioritat* |
| Connexions per procés | `ss -tpn` | `netstat -ano` · `Get-NetTCPConnection` |
| Persistència | `crontab -l` · `systemctl list-timers` | `Get-ScheduledTask` · clau `Run` |
| Clúster | `pcs status` · `corosync-quorumtool -s` · `galera_new_cluster` | — |

## Els cinc errors més habituals

1. `galera_new_cluster` a **més d'un** node o al node sense les dades més noves.
2. Pensar que el clúster s'ha espatllat quan en cauen dos nodes: és el **quòrum**.
3. Fer `kill` a un procés sospitós sense treure'n la **persistència**.
4. Fiar-se del **nom** que surt a `ps` en lloc de mirar `/proc/PID/exe`.
5. Enganxar captures sense dir **què** demostren.
