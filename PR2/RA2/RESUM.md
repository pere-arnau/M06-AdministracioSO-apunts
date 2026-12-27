[M06](../../README.md) › **Projecte 2 (PR2)** › [RA2 · Processos i alta disponibilitat](README.md)

# Resum · PR2 · RA2 · Processos i alta disponibilitat

[Inici](README.md)

Aquest resum recull el que has de saber i fer a la RA2 del PR2. Tens la teoria a la pàgina de [teoria](01-teoria-processos-ha.md) i el detall de cada apartat a la [wiki](README.md).

## La idea en un paràgraf

Els serveis del PR2 són processos amb **estats** (`R`, `S`, `D`, `T`, `Z`) i **fils**, que es veuen amb `ps`, `/proc`, `top`, l'Administrador de tasques i `Get-Process`, i que es poden controlar (prioritat, aturar). El clúster d'alta disponibilitat del PR2.1 té tres peces que s'engeguen **en ordre**: **Corosync** (quòrum), **Pacemaker** (IP flotant i Apache) i **Galera** (base de dades replicada, amb el *bootstrap* al node amb les dades més noves). Amb tres nodes, si en cau un continua; si en cauen dos, s'atura per **quòrum**. I un procés que no hauria de ser-hi es detecta per les seves **connexions**, s'identifica amb `/proc` i s'atura **després** de treure'n la **persistència**.

## Conceptes clau

| Concepte | En una frase |
|---|---|
| Procés i fil | Els processos tenen cadascun la seva memòria; els fils d'un procés la comparteixen. L'Apache pot fer servir molts processos; el MariaDB, un procés amb molts fils |
| Tipus de procés | **Dimoni** (servei en segon pla), **fil del nucli** (entre claudàtors, `[kworker/0:1]`) o procés d'**usuari** |
| Interrupció · excepció · crida al sistema | Avisa un dispositiu · error del mateix procés · el procés demana una cosa al nucli |
| Valor *nice* | Prioritat de -20 (més) a 19 (menys). Només `root` la pot apujar |
| `/proc/PID` | La informació real d'un procés. El nom de `ps` es pot falsificar; l'enllaç `exe`, no |
| Quòrum | Només continua el grup de nodes que té la **majoria** dels vots |
| *Split brain* | Dos grups de nodes separats que escriuen dades diferents. El quòrum ho evita |
| IP flotant | L'adreça del servei. Pacemaker la mou al node que treballa |
| *Bootstrap* | Dir a **un** node de Galera que comenci el clúster quan tots estaven aturats |
| Persistència | El mecanisme que torna a engegar un procés: cron, systemd, tasca programada o clau `Run` |

## Els estats d'un procés (columna `STAT` de `ps`)

| Lletra | Estat | És normal? |
|---|---|---|
| `R` | S'executa o espera la CPU | Sí |
| `S` | Dorm esperant una petició | Sí, és l'estat habitual d'un servei |
| `D` | Espera el disc o la xarxa i no es pot interrompre | Si n'hi ha molts, hi ha un problema d'entrada/sortida |
| `T` | Aturat amb un senyal (`Ctrl+Z`) | Només si l'has aturat tu |
| `Z` | Zombi: ha acabat i el pare no l'ha recollit | No gasta CPU, però indica un error del pare |
| `I` | Fil del nucli inactiu | Sí |

Lletres del darrere: `s` líder de sessió · `l` diversos fils · `<` prioritat alta · `N` prioritat baixa · `+` primer pla.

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

## Engegar el clúster, pas a pas (d.1)

1. **Corosync i Pacemaker:** `sudo pcs cluster start --all`. Comprova el quòrum amb `sudo corosync-quorumtool -s` (*Quorate: Yes*).
2. **Tria el node** amb les dades més noves: el que té `safe_to_bootstrap: 1` a `/var/lib/mysql/grastate.dat`.
3. ***Bootstrap*** només en aquest node: `sudo galera_new_cluster`.
4. **La resta de nodes**, d'un en un: `sudo systemctl start mariadb`.
5. **Comprova:** `wsrep_cluster_size` 3, `wsrep_cluster_status` *Primary* i `wsrep_local_state_comment` *Synced*.

L'ordre importa perquè Pacemaker no pot decidir res si Corosync no li diu quins nodes hi ha.

## Què passa quan cauen nodes (g.1)

| Situació | Corosync | Pacemaker | Galera |
|---|---|---|---|
| 3 nodes | *Quorate*, 3 vots | IP flotant i Apache en un node | `Primary`, mida 3 |
| Cau 1 node | *Quorate*, 2 vots | Mou la IP i l'Apache, si eren al node caigut | `Primary`, mida 2 |
| Cauen 2 nodes | **Sense quòrum** | **Atura** els recursos | `non-Primary`: no accepta consultes |

Per recuperar-lo, torna a engegar els nodes aturats. `pc.bootstrap=YES` és l'últim recurs, i n'has d'explicar el risc.

## Un procés sospitós, en ordre (h.1 i e.1)

1. **Detecta'l:** connexions cap a adreces estranyes (`ss -tpn`, `netstat -ano`), processos a `/tmp` o `/dev/shm`, pares estranys.
2. **Identifica'l:** `/proc/PID/exe`, `cmdline`, `cwd`, `status` (el pare, `PPid`) i `fd`. A Windows, `Get-CimInstance Win32_Process`.
3. **Guarda les evidències** abans d'esborrar res: copia la línia de cron i mou el fitxer a una carpeta de quarantena.
4. **Treu la persistència:** `crontab -e -u usuari`, `Unregister-ScheduledTask`.
5. **Atura el procés:** `kill PID` (i `kill -9` només si no acaba).
6. **Comprova** al cap de dos minuts que no ha tornat.

## Ordres que cal conèixer

| Per a… | Linux | Windows |
|---|---|---|
| Estat i fils | `ps -eo pid,stat,nlwp,cmd` · `ps -eLf` | `Get-Process` · Administrador de tasques (columna Fils) |
| Consum | `top` · `htop` | Administrador de tasques · `resmon` |
| Prioritat | `nice -n 19 ordre` · `renice -n 5 -p PID` | `PriorityClass` · *Estableix la prioritat* |
| Connexions per procés | `ss -tpn` | `netstat -ano` · `Get-NetTCPConnection` |
| Persistència | `crontab -l` · `systemctl list-timers` | `Get-ScheduledTask` · clau `Run` |
| Clúster | `pcs status` · `corosync-quorumtool -s` · `galera_new_cluster` | — |

## Ports del clúster

| Peça | Port |
|---|---|
| Corosync | 5405 (UDP) |
| `pcsd` (administració) | 2224 |
| Web (`httpd`) | 443 |
| MariaDB · replicació de Galera | 3306 · 4567, 4568 i 4444 |

## Els cinc errors més habituals

1. `galera_new_cluster` a **més d'un** node o al node sense les dades més noves.
2. Pensar que el clúster s'ha espatllat quan en cauen dos nodes: és el **quòrum**.
3. Fer `kill` a un procés sospitós sense treure'n la **persistència**.
4. Fiar-se del **nom** que surt a `ps` en lloc de mirar `/proc/PID/exe`.
5. Enganxar captures sense dir **què** demostren.

## Si no funciona

| Què veus | Què has de mirar |
|---|---|
| Després d'aturar-ho tot, `systemctl start mariadb` falla a tots els nodes | Cap node pot començar sol: falta el *bootstrap* |
| Hi ha dos clústers amb dades diferents | S'ha fet `galera_new_cluster` a més d'un node |
| Els processos hi són, però no hi ha servei | `corosync-quorumtool -s`: no hi ha quòrum |
| *Permission denied* a `/proc/PID` | El procés és d'un altre usuari: fes servir `sudo` |
| El procés sospitós torna al cap d'un minut | Encara hi ha persistència |

## Abans de lliurar

- **a.1:** taula de 4–5 processos (Linux i Windows) amb PID, pare, tipus, estat, fils i **què vol dir** l'estat.
- **d.1:** les ordres en ordre, amb la sortida, i per què has triat el node del *bootstrap*.
- **e.1 i h.1:** la connexió, la identificació, la persistència, l'aturada i la prova que no torna.
- **f.1:** consum i canvi de prioritat, abans i després, a Linux i a Windows; un procés acabat amb l'eina gràfica i un amb una ordre.
- **g.1:** taula dels tres moments, els segons sense servei i l'estat final igual que l'inicial.
- **i.1:** taula de processos, esquema de dependències i passos d'arrencada i d'aturada.
