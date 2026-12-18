[M06](../../README.md) › **Projecte 2 (PR2)** › [RA2 · Processos i alta disponibilitat](README.md)

[← Anterior: Context](00-infraestructura.md) · [Inici](README.md) · [Següent: d.1 →](03-d1-inici-cluster-ha.md)

# a.1 · Tipus, estats i fils dels processos dels serveis del PR2

> **Què has de saber:** Identificar, als serveis del PR2 (MariaDB, Apache, Corosync, Pacemaker, i un servei de Windows), de quin tipus és cada procés, en quin estat està i quants fils té, i explicar què vol dir cada estat.

**Què demana la rúbrica:** *Proposta PR2 (fila nova, criteris a i c del currículum): identifica el tipus, l'estat i els fils dels processos dels serveis del PR2 (`ps -eLf`, `ps -o stat`, fils a `Get-Process`) i explica què vol dir cada estat.*

### Què és

Al PR1 vas veure que un procés passa per **preparat**, **en execució** i **bloquejat**. A Linux, `ps` ho diu amb una **lletra** a la columna `STAT`:

| Lletra | Estat | Què vol dir |
|---|---|---|
| `R` | *Running* | S'executa o espera torn de CPU |
| `S` | *Sleeping* | Dorm esperant alguna cosa (una petició, un temps). És l'estat normal d'un servei |
| `D` | Espera no interrompible | Espera el disc o la xarxa i no es pot interrompre. Si n'hi ha molts, hi ha un problema d'entrada/sortida |
| `T` | *Stopped* | Aturat amb un senyal (`Ctrl+Z`, `SIGSTOP`) |
| `Z` | *Zombie* | Ha acabat, però el pare encara no n'ha recollit el resultat |
| `I` | *Idle* | Fil del nucli inactiu |

Les lletres que hi ha **després** donen més informació: `s` = líder de sessió, `l` = té **diversos fils**, `<` = prioritat alta, `N` = prioritat baixa, `+` = primer pla.

**Fils.** Un servei pot atendre moltes peticions alhora de dues maneres: amb **diversos processos** (l'Apache en mode *prefork*) o amb **un procés i molts fils** (el MariaDB). La columna `NLWP` (*number of light-weight processes*) diu quants fils té cada procés.

**Tipus.** Al PR2 hi trobaràs **dimonis** (serveis en segon pla: `mariadbd`, `httpd`, `corosync`), **fils del nucli** (entre claudàtors, `[kworker/0:1]`) i processos **d'usuari** (la teva sessió).

### Com es fa al PR2

#### A Linux (un node del clúster)

```bash
ps -eo pid,ppid,user,stat,nlwp,ni,cmd --sort=-nlwp | head -15     # els que tenen més fils
ps -o pid,stat,nlwp,cmd -C mariadbd,httpd,corosync,pacemakerd     # els serveis del clúster
ps -eLf | grep [m]ariadbd | wc -l                                  # quants fils té el MariaDB
pstree -p $(pgrep -o httpd)                                        # l'Apache: pare i fills
```

**Què has de veure** *[FICTÍCIA]*: `mariadbd` en estat `Ssl` amb desenes de fils; `httpd` amb un procés pare (`Ss`, de `root`) i diversos fills (`S`, de l'usuari `apache`); `corosync` amb prioritat alta (`<`), perquè el clúster no pot esperar.

#### A Windows (un servei del PR2)

```powershell
Get-Process -Name dns, lsass | Select-Object Name, Id, @{n='Fils';e={$_.Threads.Count}}, PriorityClass
(Get-Process -Name lsass).Threads | Group-Object ThreadState | Select-Object Name, Count
```

A l'**Administrador de tasques** → *Detalls*, botó dret a les columnes → *Selecciona columnes* → **Fils** i **Estat**.

### Com es comprova

- Una taula amb 4–5 processos dels serveis del PR2 (Linux i Windows): PID, pare, tipus, estat (`STAT`), fils, i **què vol dir** l'estat que surt.
- La sortida de les ordres (captura o text).

### Errors habituals

- Copiar la taula d'estats sense relacionar-la amb cap procés del projecte.
- Confondre **fil** i **procés**: l'Apache *prefork* té molts processos; el MariaDB, un procés amb molts fils.
- Alarmar-se per l'estat `S`: un servei que espera peticions **ha** d'estar dormint.


---
[← Anterior: Context](00-infraestructura.md) · [Inici](README.md) · [Següent: d.1 →](03-d1-inici-cluster-ha.md)
