[M06](../../README.md) › **Projecte 2 (PR2)** › [RA2 · Processos i alta disponibilitat](README.md)

[← Anterior: f.1](05-f1-control-processos.md) · [Inici](README.md) · [Següent: h.1 →](07-h1-proces-no-identificat.md)

# g.1 · Proves de caiguda del clúster: un node, dos nodes i recuperació

> **Què has de saber:** Comprovar que el clúster del PR2 continua donant servei quan cau un node, explicar què passa quan en cauen dos (quòrum) i tornar-lo a deixar operatiu, mirant en cada moment l'estat dels processos implicats.

**Què demana la rúbrica:** *Proposta PR2 (nova redacció de la g.3): comprova el funcionament del clúster: proves de caiguda d'un i de dos nodes, i estat dels processos implicats.*

### Què és

Un clúster d'alta disponibilitat només ho és si **ho demostres**. La prova clàssica és tirar nodes avall i mirar què fan els processos dels que queden.

**El quòrum.** Amb tres nodes, cada un té un vot. Un grup de nodes només pot continuar si té **majoria** (2 de 3). Si en cau un, els altres dos continuen. Si en cauen dos, el que queda **no** té majoria: s'atura per no arriscar-se a tenir dades diferents d'un altre grup que potser encara funciona (*split brain*).

| Situació | Corosync | Pacemaker | Galera |
|---|---|---|---|
| 3 nodes | *Quorate*, 3 vots | IP flotant i Apache en un node | `Primary`, mida 3 |
| Cau 1 node | *Quorate*, 2 vots | Si era el node actiu, **mou** la IP i l'Apache | `Primary`, mida 2 |
| Cauen 2 nodes | **Sense quòrum** | **Atura** els recursos | `non-Primary`: no accepta consultes |

### Com es fa al PR2

#### 1. Estat inicial

```bash
sudo pcs status                       # on és la IP flotant (192.168.56.10)?
mysql -u root -p -e "SHOW STATUS LIKE 'wsrep_cluster_size';"
```

Des d'un client, obre `https://web.grupX.lan` (la IP flotant) i fes servir el formulari: queda una fila a la base de dades.

#### 2. Cau un node

Atura el node que té la IP flotant (des de Proxmox o amb `sudo poweroff`).

```bash
sudo pcs status                       # als que queden: la IP i l'Apache s'han mogut
sudo corosync-quorumtool -s           # Quorate: Yes, 2 vots
mysql -u root -p -e "SHOW STATUS LIKE 'wsrep_cluster_size';"   # 2
```

La web continua funcionant i el formulari desa dades. **Mesura** quants segons ha estat sense servei.

#### 3. Cauen dos nodes

Atura un segon node. Al que queda:

```bash
sudo corosync-quorumtool -s           # Quorate: No
sudo pcs status                       # recursos Stopped
mysql -u root -p -e "SHOW STATUS LIKE 'wsrep_cluster_status';"   # non-Primary
ps -o pid,stat,cmd -C corosync,pacemakerd,mariadbd               # els processos hi són, però no donen servei
```

**Documenta-ho:** els processos continuen en marxa, però el clúster ha decidit no donar servei. És el comportament correcte.

#### 4. Recuperar el clúster

La manera normal: **torna a engegar els nodes** aturats. Corosync recupera el quòrum, Pacemaker torna a engegar els recursos i Galera els torna a sincronitzar. Comprova-ho amb les mateixes ordres del pas 1.

Si un node no pot tornar i has d'engegar el servei amb un sol node (decisió de l'administrador, mai automàtica):

```bash
mysql -u root -p -e "SET GLOBAL wsrep_provider_options='pc.bootstrap=YES';"
```

### Com es comprova

- Una taula amb els tres moments (3, 2 i 1 node) i, per a cada un, l'estat de Corosync, Pacemaker, Galera i la web.
- El vídeo o les captures de la web funcionant mentre cau el primer node.
- Com has recuperat el clúster, amb l'estat final igual que l'inicial.

### Errors habituals

- Aturar el node que **no** té la IP flotant i dir que «s'ha mogut».
- Pensar que el clúster «s'ha espatllat» quan en cauen dos: és el quòrum fent la seva feina.
- Forçar `pc.bootstrap` sense explicar-ne el risc.


---
[← Anterior: f.1](05-f1-control-processos.md) · [Inici](README.md) · [Següent: h.1 →](07-h1-proces-no-identificat.md)
