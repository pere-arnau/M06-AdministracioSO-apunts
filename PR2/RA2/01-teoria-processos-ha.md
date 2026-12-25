[M06](../../README.md) › **Projecte 2 (PR2)** › [RA2 · Processos i alta disponibilitat](README.md)

← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)

# Teoria · Processos per dins, alta disponibilitat i processos sospitosos

> **Què has de saber:** Com es veuen per dins els estats i els fils d'un procés, què són les interrupcions, com es fa servir /proc per investigar, com funciona un clúster d'alta disponibilitat (quòrum, gestor de recursos, replicació) i com es troba i s'atura un procés que no hauria de ser-hi.

Aquesta pàgina és la **teoria nova** de la RA2 al PR2. La teoria bàsica (programa, procés i fil, estats, prioritats, senyals, arrencada, serveis i dependències) és a la [teoria de la RA2 del PR1](../../PR1/RA2/01-processos-serveis.md). Repassa-la si no la recordes: aquí no es repeteix.

### 1. Els estats i els fils, vistos amb les eines

Al PR1 vas veure els estats d'un procés en un diagrama. Les eines els mostren amb una lletra (`ps`, columna `STAT`):

| Lletra | Estat | Exemple al PR2 |
|---|---|---|
| `R` | En execució o esperant CPU | Una consulta pesada al MariaDB |
| `S` | Dorm, esperant un esdeveniment | Un Apache esperant peticions (el més normal) |
| `D` | Espera de disc o xarxa, no interrompible | Una còpia escrivint al TrueNAS |
| `T` | Aturat amb un senyal | Un procés que has aturat amb `Ctrl+Z` |
| `Z` | Zombi: ha acabat, però el pare no ho ha recollit | Un error de programació del pare |

**Un zombi no consumeix CPU ni memòria**, només una entrada a la taula de processos. No es pot matar (ja és mort): cal que el pare el reculli o que el pare acabi.

**Processos i fils.** Un servidor ha d'atendre moltes peticions alhora. Ho pot fer amb **diversos processos** (cada un amb la seva memòria: si un falla, els altres continuen) o amb **diversos fils** dins d'un procés (comparteixen la memòria: són més lleugers, però un error pot fer caure tot el procés). L'Apache pot treballar de les dues maneres; el MariaDB fa servir fils. A Linux, cada fil té el seu identificador i es veu amb `ps -eLf` o a `/proc/PID/task/`.

### 2. Interrupcions i excepcions

La CPU executa un procés, però el maquinari pot necessitar atenció en qualsevol moment: ha arribat un paquet per la xarxa, el disc ha acabat de llegir, s'ha premut una tecla. Ho avisa amb una **interrupció**: la CPU deixa el que fa, executa el codi del nucli que atén el dispositiu i després torna on era.

| Tipus | Qui l'origina | Exemple |
|---|---|---|
| **Interrupció de maquinari** | Un dispositiu | La targeta de xarxa ha rebut un paquet; el rellotge marca el final del torn |
| **Excepció** | El mateix procés, per un error | Divisió per zero, accés a memòria no permesa |
| **Crida al sistema** | El procés, a propòsit | Demanar al nucli llegir un fitxer |

Les interrupcions del rellotge són les que permeten el **canvi de context**: quan s'acaba el torn d'un procés, el rellotge interromp la CPU i el nucli en tria un altre. A Linux les pots veure a `/proc/interrupts`.

### 3. /proc com a eina d'investigació

`/proc/PID/` diu coses que un procés no pot amagar: el fitxer real que s'executa (`exe`), l'ordre completa (`cmdline`), el pare (`status`), els fitxers i connexions oberts (`fd`). Per això és la primera eina quan un procés sembla sospitós. El nom que surt a `ps` es pot falsificar; l'`exe` no.

### 4. Alta disponibilitat: tres peces

Un servei d'**alta disponibilitat** continua funcionant encara que caigui una màquina. Necessita tres coses:

| Peça | Pregunta que respon | Al PR2 |
|---|---|---|
| **Pertinença i quòrum** | Quins nodes hi ha i tenim majoria? | **Corosync** |
| **Gestor de recursos** | On s'executa cada servei i què fem si un node cau? | **Pacemaker** (IP flotant, Apache) |
| **Dades replicades** | Tots els nodes tenen les mateixes dades? | **MariaDB Galera** |

**El quòrum.** Si la xarxa es parteix, cada grup de nodes pot pensar que l'altre ha caigut i continuar pel seu compte: tindríem **dos** serveis escrivint dades diferents (*split brain*). Per evitar-ho, només continua el grup que té la **majoria** dels vots. Amb tres nodes, la majoria és dos. Per això un clúster de dos nodes necessita un **testimoni** (un petit disc o una carpeta compartida que fa de vot de desempat), i un de tres no.

**La IP flotant.** Els clients no es connecten a un node, sinó a una adreça que Pacemaker posa al node que fa la feina. Si aquest cau, Pacemaker la mou a un altre.

**Galera.** Cada escriptura es confirma als tres nodes abans de donar-la per bona (**replicació síncrona**). Tots els nodes poden rebre escriptures (**multimestre**). Si tots s'aturen, cal dir a un que comenci el clúster (*bootstrap*), i ha de ser el que té les dades més noves.

**L'ordre d'arrencada importa.** Primer la xarxa, després Corosync, després Pacemaker i els seus recursos. Galera, amb el *bootstrap* al node correcte. Si l'ordre falla, els serveis no s'engeguen o, pitjor, s'engeguen separats.

### 5. Processos que no haurien de ser-hi

Un atacant que entra en una màquina sol deixar-hi un **procés** (per exemple, una connexió cap a fora, una *sessió inversa*) i una **persistència**, un mecanisme que el torna a engegar: una línia de `cron`, un servei de systemd, una tasca programada de Windows o una clau `Run` del registre.

Com es detecta: **connexions** establertes cap a adreces estranyes (`ss -tp`, `netstat -ano`), **processos** que s'executen des de carpetes temporals o amb noms que imiten els del sistema, **pares** estranys (un `bash` fill de `cron`). Com s'atura: **primer** la persistència, **després** el procés, i guardant les evidències.

### Per saber-ne més

- Red Hat Enterprise Linux 10: *Configuring and managing high availability clusters* i *Replicating MariaDB with Galera*.
- ClusterLabs: *Pacemaker Explained*.
- Pàgines de manual: `ps(1)` (estats), `proc(5)`, `top(1)`, `nice(1)`, `crontab(5)`.
- Microsoft Learn: `Get-Process`, `Get-NetTCPConnection`, `Get-ScheduledTask`.

---
← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)
