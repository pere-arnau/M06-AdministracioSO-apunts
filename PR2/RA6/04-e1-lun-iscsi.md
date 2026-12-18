[M06](../../README.md) › **Projecte 2 (PR2)** › [RA6 · Integració de sistemes](README.md)

[← Anterior: d.1](03-d1-serveis-compartits.md) · [Inici](README.md) · [Següent: f.1 →](05-f1-comprovar-serveis.md)

# e.1 · LUN iSCSI per al clúster Hyper-V (testimoni de 5 GB i dades de 40 GB)

> **Què has de saber:** Crear al TrueNAS del grup (o a un Windows Server) dos discos iSCSI, un de 5 GB per al testimoni del clúster i un de 40 GB per a les dades, publicar-los només als dos nodes Hyper-V, i connectar-los des dels nodes amb l'iniciador iSCSI de Windows.

**Què demana la rúbrica:** *Compartició de recursos en xarxa: crea una LUN iSCSI per al clúster d'alta disponibilitat.* (Anul·lada el curs 2025-26. Proposta PR2: es recupera perquè l'enunciat PR2.3, punt 6.a.i, la fa servir. Si el clúster Hyper-V no es fa, la fila queda anul·lada.)

### Què és

**iSCSI** és una manera d'oferir un **disc per la xarxa**. El servidor (el **target**) té un espai de disc i el publica; el client (l'**iniciador**) el connecta i el veu com si fos un disc físic més, al costat del `C:`. Les ordres SCSI de llegir i escriure blocs viatgen dins de TCP, pel port **3260**.

| Peça | Què és | Al PR2 |
|---|---|---|
| **Target** | El servidor que publica els discos | TrueNAS del grup (Green) o Windows Server amb el rol *Servidor de destinació iSCSI* |
| **LUN** (o *extent*) | Cada disc publicat | Testimoni de 5 GB i dades de 40 GB |
| **Portal** | Adreça IP i port on escolta el target | `10.50.X.30:3260` |
| **Iniciador** | El client que connecta el disc | Els dos nodes Hyper-V (Windows Server 2022), amb l'*Iniciador iSCSI* |
| **IQN** | Nom únic de cada target i iniciador | `iqn.1991-05.com.microsoft:n1.grupx.lan` |

**Per què ho necessita el clúster.** Un clúster de commutació per error (*Failover Cluster*) de Hyper-V té dues màquines que han de poder executar la mateixa VM. Perquè la VM pugui passar d'un node a l'altre, el seu disc ha de ser en un lloc que **tots dos nodes** vegin: el disc de **dades** de 40 GB. El disc **testimoni** (*witness*) de 5 GB serveix per decidir quin node mana si es perden de vista (el **quòrum**): qui pot escriure al testimoni té el vot de desempat.

### Com es fa al PR2

#### 1. Al TrueNAS del grup: l'assistent iSCSI

A *Shares*, al bloc **Block (iSCSI) Shares Targets**, prem **Wizard**:

| Pas | Camp | Valor *[FICTÍCIA]* |
|---|---|---|
| Target | *Create New* | Nom `cluster-grupx` |
| Extent | *Name* | `testimoni` |
| | *Extent Type* | **Device** → *Create New* (crea un **zvol** al pool) |
| | *Size* | `5 GiB` |
| | Plataforma | **Modern OS** (Windows Server) |
| Protocol Options | *Portal* | *Create New* → IP `10.50.X.30` |
| | *Initiators* | Els IQN de N1 i N2 (si es deixa en blanc, **qualsevol** equip s'hi pot connectar) |

Desa-ho i engega el servei quan t'ho demani (o a *System → Services → iSCSI*, amb *Start Automatically*). Després, afegeix el segon disc (`dades`, 40 GiB) al **mateix target**: *Shares → iSCSI → Extents → Add* i *Associated Targets → Add* (LUN ID 1).

#### 1 bis. Alternativa: un Windows Server com a target

```powershell
Install-WindowsFeature FS-iSCSITarget-Server -IncludeManagementTools
New-IscsiVirtualDisk -Path C:\iSCSI\testimoni.vhdx -SizeBytes 5GB
New-IscsiVirtualDisk -Path C:\iSCSI\dades.vhdx -SizeBytes 40GB
New-IscsiServerTarget -TargetName cluster-grupx -InitiatorIds "IQN:iqn.1991-05.com.microsoft:n1.grupx.lan","IQN:iqn.1991-05.com.microsoft:n2.grupx.lan"
Add-IscsiVirtualDiskTargetMapping -TargetName cluster-grupx -Path C:\iSCSI\testimoni.vhdx
Add-IscsiVirtualDiskTargetMapping -TargetName cluster-grupx -Path C:\iSCSI\dades.vhdx
```

#### 2. Obrir el camí

Els nodes són a l'**Orange** i el TrueNAS al **Green**. Per defecte, l'IPFire **no** deixa passar res d'Orange a Green ([c.1](02-c1-connectivitat-zones.md)). Cal un **forat de la DMZ**: regla *Source* N1 i N2 → *Destination* `10.50.X.30`, TCP **3260**, ACCEPT. Res més.

#### 3. A cada node: l'iniciador

Cada node té un IQN propi. El trobes a l'*Iniciador iSCSI* (pestanya *Configuració*) o així:

```powershell
Set-Service MSiSCSI -StartupType Automatic; Start-Service MSiSCSI
(Get-InitiatorPort).NodeAddress                          # l'IQN d'aquest node
New-IscsiTargetPortal -TargetPortalAddress 10.50.X.30
Get-IscsiTarget                                          # ha de sortir el target del grup
Get-IscsiTarget | Connect-IscsiTarget -IsPersistent $true
Get-Disk | Where-Object BusType -eq iSCSI                # els dos discos: 5 i 40 GB
```

`-IsPersistent $true` fa que es tornin a connectar quan el node es reinicia.

#### 4. Preparar els discos, des d'un sol node

**Només a N1**: posa els discos en línia, inicialitza'ls (GPT) i formata'ls en NTFS. A N2 **no** els formatis: quan es creï el clúster, serà el clúster qui decideixi qui els fa servir.

```powershell
Get-Disk | Where-Object BusType -eq iSCSI | Set-Disk -IsOffline $false
Get-Disk | Where-Object { $_.BusType -eq 'iSCSI' -and $_.PartitionStyle -eq 'RAW' } |
  Initialize-Disk -PartitionStyle GPT -PassThru |
  New-Partition -UseMaximumSize -AssignDriveLetter | Format-Volume -FileSystem NTFS
```

La creació del clúster i la VM en alta disponibilitat són d'un altre apartat del projecte. Aquí n'hi ha prou que el clúster en validi els discos: `Test-Cluster -Node N1,N2 -Include Storage` (secció *Storage*, sense errors).

### Com es comprova

- Captura del TrueNAS (o `Get-IscsiServerTarget`) amb el target, els dos discos i els IQN autoritzats.
- A **cada** node: `Get-IscsiSession` (connectada i persistent) i `Get-Disk` amb els dos discos iSCSI.
- La regla del forat de la DMZ a l'IPFire, amb el port 3260 i prou.
- La validació d'emmagatzematge del clúster.

### Errors habituals

- Deixar els *Initiators* en blanc: qualsevol equip de la xarxa es pot connectar al disc.
- Formatar el disc des dels **dos** nodes: es corromp.
- Oblidar el forat de la DMZ: `New-IscsiTargetPortal` acaba amb *timed out*.
- Fer un disc **File** en lloc d'un zvol sense saber-ho explicar.
- Per seguretat, l'iSCSI hauria d'anar per una xarxa pròpia i amb **CHAP** (usuari i contrasenya entre iniciador i target). Al laboratori es pot fer sense, però digues-ho a la documentació.


---
[← Anterior: d.1](03-d1-serveis-compartits.md) · [Inici](README.md) · [Següent: f.1 →](05-f1-comprovar-serveis.md)
