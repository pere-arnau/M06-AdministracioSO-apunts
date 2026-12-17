# Demo 2 · TrueNAS: disc de 10 GB, pool, dataset BackUps i exportació NFS restringida

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** e.2 · b.1  
    :lucide-clock-3: **Durada aproximada:** 60–75 min  
    :lucide-calendar: **Sessió 2 · TrueNAS i NFS**


!!! warning "Avís"
    Les ordres d'aquesta demo s'han contrastat amb la documentació oficial, però **no s'han provat al laboratori**. Fes-la sencera una vegada abans de la classe, amb el teu portàtil, i apunta qualsevol diferència. Les demos són perquè les facis davant de la classe i, després, l'alumnat les repeteixi amb les seves màquines.

## Valors d'aquesta demo

Substitueix-los pels del teu laboratori abans de començar. Al text, el que has de canviar va entre `< >` o porta una **X**. Són els mateixos valors que les demos de la RA1, la RA3 i la RA4.

| Element | Valor de la demo | Comentari |
|---|---|---|
| Número de grup (X) | `0` per al laboratori del professor | Host-Only **192.168.6X.0/24** (aquí 192.168.60.0) · interna **192.168.15X.0/24** (aquí 192.168.150.0) |
| WS1-DEMO | `192.168.60.10` | Windows Server 2025, DC del domini `demo.xxx.yyy` (NetBIOS `DEMO`), carpeta `C:\Software` compartida com a `Software$` (RA1) |
| US1-DEMO … US4-DEMO | `192.168.60.11` … `.14` · br0 `192.168.150.11` … `.14` | Projecte Vagrant `pr1-ra3` de la RA3 |
| WC1-DEMO · UD1-DEMO | `192.168.60.20` · `192.168.60.30` | Al domini; UD1 amb `nmap` i SSSD |
| Proxmox del grup | `https://192.168.150.100:8006` *[FICTÍCIA]* | Node del CPD a la vmbr0 |
| TrueNAS | `https://192.168.150.101` *[FICTÍCIA]* · VMID `<VMID_TRUENAS>` | VM del Proxmox |
| Recurs NFS | `192.168.150.101:/mnt/backups/BackUps` | Pool `backups`, dataset `BackUps` |
| Administradors nominals | `apuig` (Anna Puig) i `bsoler` (Bernat Soler) *[FICTÍCIA]* | Els usuaris de les demos de la RA1 |

<span class="etq etq-seguretat">Seguretat del laboratori</span> Treballa sempre a la Host-Only i a la interna del grup, mai contra equips de l'aula ni d'Internet. **Fes una instantània de les VM abans de començar** (`vagrant snapshot save abans-ra6` per a les de Vagrant; VirtualBox → *Instantànies* → *Pren* per a WS1, WC1 i UD1; Proxmox → VM del TrueNAS → *Instantànies* → *Fes instantània*).

## Com obrir les eines

- **Terminal del portàtil:** a Windows, botó dret a Inici → *Terminal* (PowerShell; no cal administrador). A Linux o macOS, l'aplicació *Terminal*. Windows 10/11 ja porten `ssh`, `scp` i `ssh-keygen`.
- **Terminal d'una VM de Vagrant:** al terminal del portàtil, dins de la carpeta del projecte (`cd pr1-ra3`), `vagrant ssh us3`. El prompt canvia a `vagrant@us3:~$`. Per sortir, `exit`.
- **Editor dins d'una VM Linux:** `sudo nano <fitxer>`. Desar: Ctrl + O i Enter. Sortir: Ctrl + X.
- **PowerShell com a administrador (WS1, WC1):** botó dret a Inici → *Terminal (administrador)*. Si surt el control de comptes d'usuari, *Sí*.
- **Consoles de Windows:** Win + R → el nom (`dsa.msc`, `services.msc`, `eventvwr.msc`, `sysdm.cpl`) → Enter.
- **Terminal d'Ubuntu Desktop (UD1):** Ctrl + Alt + T.
- **Web de Proxmox:** navegador → `https://<IP_PROXMOX>:8006` → accepta l'avís del certificat (*Avançat → Continua*).
- **Web del TrueNAS:** navegador → `https://<IP_TRUENAS>` → usuari `truenas_admin` (o el que vau crear en instal·lar-lo). La interfície és en anglès.
- **VBoxManage (portàtil):** a Windows, `& "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe" ...` (o afegeix la carpeta al PATH); a Linux i macOS, `VBoxManage` directament.

## Objectiu

Crear des de zero el recurs que demana l'e.2, en l'ordre **disc → pool → dataset → exportació → servei**, amb l'accés limitat als equips que el fan servir (b.1). Al final, una prova positiva des d'US3-DEMO, una de negativa des d'UD1-DEMO i el reinici del TrueNAS per demostrar que el servei torna sol.

## Què necessites

- Accés a la web del Proxmox (`root@pam` o un administrador) i a la web del TrueNAS.
- US3-DEMO amb br0 (projecte `pr1-ra3`) i UD1-DEMO a la interna (o un equip no autoritzat).
- **Atenció:** si el TrueNAS ja té un pool `backups` amb còpies d'un grup, **no el toquis**: fes la demo amb un altre nom de pool (`demo`) i un altre disc.

### Pas 1 · El recorregut (pissarra)

<span class="etq etq-maquina">Màquina</span> Pissarra.

```text
Disc 10 GB  →  pool backups  →  dataset BackUps  →  exportació NFS        →  servei NFS
(Proxmox)      (ZFS, stripe)    (preset Generic)    Hosts + Maproot root      Start Automatically
```

Pregunta: *què passa si ens deixem l'últim pas?* (funciona fins al primer reinici).

### Pas 2 · Afegir el disc a la VM del TrueNAS

<span class="etq etq-maquina">Màquina</span> Web del Proxmox → node → **>_ Shell**. **Eina:** shell del node.

```bash
qm config <VMID_TRUENAS> | grep -E '^(scsi|sata|virtio)'          # discos actuals
qm set <VMID_TRUENAS> --scsi1 local-lvm:10,serial=BACKUPS01       # disc nou de 10 GB
qm config <VMID_TRUENAS> | grep scsi1
```

<span class="etq etq-fa">Què fa</span> Crea un volum de 10 GB a `local-lvm` i el connecta com a segon disc SCSI, amb un número de sèrie perquè el TrueNAS l'identifiqui. Si `scsi1` ja existeix, fes servir `scsi2`.

<span class="etq etq-veure">Què has de veure</span> `scsi1: local-lvm:vm-<VMID>-disk-1,serial=BACKUPS01,size=10G`.

Equivalent gràfic per ensenyar-lo: VM → *Maquinari → Afegeix → Disc dur*.

### Pas 3 · El disc, al TrueNAS

<span class="etq etq-maquina">Màquina</span> Web del TrueNAS. **Eina:** *Storage → Disks*.

<span class="etq etq-veure">Què has de veure</span> Un disc de 10 GiB amb el número de sèrie `BACKUPS01` i sense pool.

<span class="etq etq-falla">Si no surt</span> Reinicia el TrueNAS (*Power → Restart*) i torna-hi.

### Pas 4 · El pool

<span class="etq etq-maquina">Màquina</span> Web del TrueNAS. **Eina:** *Storage → Create Pool*.

| Pas de l'assistent | Valor |
|---|---|
| General Info → Name | `backups` |
| Data → Layout | `Stripe` · Width 1 · el disc `BACKUPS01` |
| Review | → **Create Pool** → confirma l'avís d'esborrat |

<span class="etq etq-veure">Què has de veure / decidir amb la classe</span> L'avís que un *stripe* d'un disc **no té redundància**. Pregunta: *és acceptable?* (Al laboratori sí, si es documenta; a producció, mirall o RAIDZ i regla 3-2-1.)

### Pas 5 · El dataset

<span class="etq etq-maquina">Màquina</span> Web del TrueNAS. **Eina:** *Datasets*.

Selecciona `backups` → **Add Dataset** → *Name* `BackUps` → *Dataset Preset* **Generic** → **Save**.

<span class="etq etq-veure">Què has de veure</span> `backups/BackUps` a l'arbre, amb el camí `/mnt/backups/BackUps`.

Pregunta: *per què no compartim directament `/mnt/backups`?*

### Pas 6 · L'exportació NFS

<span class="etq etq-maquina">Màquina</span> Web del TrueNAS. **Eina:** *Shares → Unix (NFS) Shares → Add*.

| Camp | Valor |
|---|---|
| Path | `/mnt/backups/BackUps` |
| Description | `Còpies del grup 0 (RA3)` |
| Hosts | `192.168.150.100` · `192.168.150.11` · `192.168.150.12` · `192.168.150.13` · `192.168.150.14` |
| Advanced Options → Maproot User / Maproot Group | `root` / `wheel` |
| Read-Only | desmarcat |

→ **Save** → al diàleg, **Enable Service**.

<span class="etq etq-fa">Què fa</span> Només el Proxmox i US1–US4 de la demo poden muntar el recurs, i el seu root hi escriu com a root.

<span class="etq etq-veure">Què has de veure</span> La compartició a la llista, habilitada, i el servei NFS en marxa.

### Pas 7 · El servei, automàtic

<span class="etq etq-maquina">Màquina</span> Web del TrueNAS. **Eina:** *System → Services*.

**NFS**: *Running* i **Start Automatically** marcat. Obre la configuració (llapis) i ensenya els protocols habilitats (NFSv3, NFSv4) sense canviar-los.

### Pas 8 · Prova positiva (US3)

<span class="etq etq-maquina">Màquina</span> Portàtil → `vagrant ssh us3`. **Eina:** terminal d'US3-DEMO.

```bash
sudo apt install -y nfs-common
showmount -e 192.168.150.101
sudo mkdir -p /mnt/prova
sudo mount -t nfs 192.168.150.101:/mnt/backups/BackUps /mnt/prova
findmnt /mnt/prova ; df -h /mnt/prova
sudo touch /mnt/prova/prova-us3 && ls -l /mnt/prova
sudo umount /mnt/prova
```

<span class="etq etq-veure">Què has de veure</span> `showmount` amb `/mnt/backups/BackUps` i la llista d'equips; `findmnt` amb tipus `nfs` o `nfs4`; ≈ 9,x GiB; el fitxer `prova-us3` propietat de `root`.

<span class="etq etq-falla">Si no surt</span> `access denied` → l'adreça d'US3 a la interna no és a *Hosts* (mira-la amb `ip -br addr`: ha de ser la 192.168.150.13); `timed out` → `nc -zv 192.168.150.101 2049` i el servei.

### Pas 9 · Prova negativa (UD1)

<span class="etq etq-maquina">Màquina</span> UD1-DEMO (ha d'arribar al TrueNAS per la interna). **Eina:** terminal.

```bash
sudo apt install -y nfs-common
nc -zv 192.168.150.101 2049                                   # el port respon...
sudo mkdir -p /mnt/prova
sudo mount -t nfs 192.168.150.101:/mnt/backups/BackUps /mnt/prova   # ...però el muntatge es denega
```

<span class="etq etq-veure">Què has de veure</span> `mount.nfs: access denied by server while mounting ...`. És l'evidència bona del b.1: **el port és obert, però l'equip no està autoritzat**.

### Pas 10 · Reiniciar el TrueNAS

<span class="etq etq-maquina">Màquina</span> Web del TrueNAS → *Power → Restart*. En tornar, repeteix el pas 8 a US3.

<span class="etq etq-veure">Què has de veure</span> El muntatge torna a funcionar sense tocar res.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. `qm config` mostra el disc de 10 GB amb `serial=BACKUPS01` (pas 2).
2. El TrueNAS té el pool `backups` i el dataset `BackUps` (passos 4 i 5).
3. L'exportació existeix amb els *Hosts* i el *Maproot* (pas 6).
4. El servei NFS està en marxa i en *Start Automatically* (pas 7).
5. US3 munta i escriu (pas 8); UD1 rep *access denied* (pas 9).
6. Després de reiniciar el TrueNAS, US3 torna a muntar (pas 10).
