[M06](../../README.md) › **Projecte 2 (PR2)** › [RA2 · Processos i alta disponibilitat](README.md)

[← Anterior: a.1](02-a1-tipus-estats-fils.md) · [Inici](README.md) · [Següent: e.1 →](04-e1-proc.md)

# d.1 · Engegar els serveis del clúster d'alta disponibilitat en l'ordre correcte

> **Què has de saber:** Engegar els serveis del clúster del PR2 (Corosync, Pacemaker i MariaDB Galera) en l'ordre correcte, incloent l'arrencada del primer node de Galera, i saber per què l'ordre importa.

**Què demana la rúbrica:** *Proposta PR2 (nova redacció de la d.3): inici dels serveis del clúster d'alta disponibilitat (Corosync, Pacemaker i Galera) en l'ordre correcte, inclosa l'arrencada del primer node de Galera.*

### Què és

El clúster del PR2.1 té **tres nodes** AlmaLinux 10 amb el mateix servei web i la mateixa base de dades. Hi treballen tres peces, i cadascuna depèn de l'anterior:

| Peça | Què fa | Procés |
|---|---|---|
| **Corosync** | Fa que els nodes **es vegin** i comptin vots (**quòrum**) | `corosync` |
| **Pacemaker** | Decideix **on** s'executa cada recurs (la IP flotant, l'Apache) i el mou si un node cau | `pacemakerd` i els seus fills (`pacemaker-controld`, `-schedulerd`, `-execd`…) |
| **MariaDB Galera** | Replica la base de dades als tres nodes **alhora** (tots poden escriure) | `mariadbd` |

**Per què l'ordre importa.** Pacemaker no pot decidir res si Corosync no li diu quins nodes hi ha. I Galera té una regla especial: quan **tots** els nodes són aturats, **no** n'hi ha cap que pugui arrencar sol, perquè cada un espera trobar els altres. Cal dir a **un** node que comenci un clúster nou (*bootstrap*), i ha de ser el que té les **dades més recents**.

### Com es fa al PR2

Valors *[FICTÍCIA]*: nodes `ha1`, `ha2`, `ha3` (192.168.56.11–13), IP flotant 192.168.56.10.

#### 1. Corosync i Pacemaker (des d'un node)

```bash
sudo pcs cluster start --all          # engega corosync i pacemaker als tres nodes
sudo corosync-quorumtool -s           # Quorate: Yes · Total votes: 3
sudo pcs status                       # nodes Online i recursos Started
```

`pcs cluster enable --all` fa que s'engeguin sols en arrencar (com `systemctl enable`).

#### 2. Galera: el primer node

Mira quin node té les dades més recents:

```bash
sudo cat /var/lib/mysql/grastate.dat
# seqno: 1532
# safe_to_bootstrap: 1      ← aquest node pot començar el clúster
```

En aquest node (i **només** en aquest):

```bash
sudo galera_new_cluster
```

#### 3. Galera: la resta de nodes

```bash
sudo systemctl start mariadb          # a ha2 i després a ha3
```

Cada node es connecta al primer i en copia les dades (*State Snapshot Transfer*) si li cal.

#### 4. Comprovar

```bash
mysql -u root -p -e "SHOW STATUS WHERE Variable_name IN ('wsrep_cluster_size','wsrep_cluster_status','wsrep_local_state_comment','wsrep_ready');"
```

Ha de dir: `wsrep_cluster_size 3`, `wsrep_cluster_status Primary`, `wsrep_local_state_comment Synced`, `wsrep_ready ON`.

### Com es comprova

- Les ordres en l'ordre en què les has executat, amb la sortida de `corosync-quorumtool -s`, `pcs status` i l'estat de Galera.
- El `grastate.dat` del node triat i per què l'has triat.
- `ps -o pid,stat,cmd -C corosync,pacemakerd,mariadbd` a un node: els processos existeixen.

### Errors habituals

- Executar `galera_new_cluster` a **dos** nodes: es creen **dos clústers** separats amb dades diferents.
- Fer el *bootstrap* al node que **no** té les dades més recents: es perden les últimes escriptures.
- `systemctl start mariadb` a tots els nodes després d'una aturada total: es queden esperant i fallen.
- Engegar l'Apache a mà quan el gestiona Pacemaker: el recurs l'ha d'engegar Pacemaker.


---
[← Anterior: a.1](02-a1-tipus-estats-fils.md) · [Inici](README.md) · [Següent: e.1 →](04-e1-proc.md)
