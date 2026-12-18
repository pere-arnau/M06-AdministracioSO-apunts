[M06](../../README.md) › **Projecte 2 (PR2)** › [RA2 · Processos i alta disponibilitat](README.md)

[← Anterior: h.1](07-h1-proces-no-identificat.md) · [Inici](README.md) · Següent →

# i.1 · Documentar els processos del clúster d'alta disponibilitat i les dependències entre nodes

> **Què has de saber:** Documentar quins processos formen el clúster del PR2, què fa cadascun, en quin ordre s'engeguen, de què depenen i com es relacionen els tres nodes.

**Què demana la rúbrica:** *Proposta PR2 (nova redacció): documenta els processos del clúster HA, la seva funció i les dependències entre nodes.*

### Què és

El clúster és la part més delicada del PR2: si s'atura del tot i qui el va muntar no hi és, cal saber **en quin ordre** engegar-lo i **quin node** fa el *bootstrap*. La documentació ha de respondre aquestes preguntes.

### Com es fa al PR2

#### Taula de processos *[FICTÍCIA]*

| Procés | Servei | Funció | Depèn de | Port | Qui l'engega |
|---|---|---|---|---|---|
| `corosync` | corosync | Pertinença i quòrum | Xarxa entre nodes | UDP 5405 | `pcs cluster start` |
| `pacemakerd` (+ fills) | pacemaker | Gestió dels recursos | Corosync | — | `pcs cluster start` |
| IP flotant | Recurs `IPaddr2` | Adreça del servei | Pacemaker | — | Pacemaker |
| `httpd` | Recurs `apache` | Web amb el formulari | IP flotant, MariaDB | 443 | Pacemaker |
| `mariadbd` | mariadb (Galera) | Base de dades replicada | Xarxa, altres nodes | 3306, 4567, 4568, 4444 | `galera_new_cluster` / `systemctl` |
| `pcsd` | pcsd | Administració del clúster | — | 2224 | systemd |

#### Esquema de dependències

```mermaid
flowchart TB
  NET["Xarxa entre nodes"] --> CS["corosync<br/>quòrum"]
  CS --> PM["pacemaker"]
  PM --> VIP["IP flotant"]
  VIP --> WEB["httpd"]
  NET --> GAL["mariadbd · Galera<br/>ha1 · ha2 · ha3"]
  GAL --> WEB
```

#### Procediment d'arrencada i aturada

Escriu-lo com una **llista numerada** que algú pugui seguir sense tu: ordre d'arrencada ([d.1](03-d1-inici-cluster-ha.md)), com triar el node del *bootstrap* (`grastate.dat`), com aturar-lo del tot (un node cada vegada, l'últim que s'atura és el que tindrà `safe_to_bootstrap: 1`), i què fer si en cauen dos ([g.1](06-g1-proves-cluster.md)).

#### Treure les dades del sistema

```bash
sudo pcs config                     # recursos, restriccions, propietats
sudo pcs status --full
systemctl list-dependencies pacemaker
sudo ss -tulnp | grep -E 'corosync|mariadbd|httpd|pcsd'
```

### Com es comprova

- La taula de processos amb funció, dependència, port i qui l'engega.
- L'esquema de dependències.
- El procediment d'arrencada i aturada, coherent amb la d.1 i la g.1.

### Errors habituals

- Documentar com s'instal·la i no com funciona.
- Oblidar Galera a l'esquema perquè no el gestiona Pacemaker.
- No dir quin node fa el *bootstrap* ni com es tria.


---
[← Anterior: h.1](07-h1-proces-no-identificat.md) · [Inici](README.md) · Següent →
