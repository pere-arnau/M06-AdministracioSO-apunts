# Demo 3 · Clients de l'NFS: Proxmox i US3, muntatge persistent i gestió de les còpies

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** g.2 · b.1 · f.1  
    :lucide-clock-3: **Durada aproximada:** 50–60 min  
    :lucide-calendar: **Sessió 3 · Accés a l'NFS**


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

Fer servir l'NFS de la demo 2 des dels **dos sistemes** que el necessiten: el **Proxmox** (emmagatzematge `truenas-copies` per a les còpies de la RA3) i **US3** (muntatge permanent a `/mnt/copies`). Demostrar que el muntatge **sobreviu als reinicis** i fer les operacions de **gestió** de les còpies: llistar, mirar l'espai, protegir, restaurar a prova i esborrar.

## Què necessites

- La demo 2 feta (exportació amb el Proxmox i US1–US4 a *Hosts*).
- Al Proxmox, una VM o un contenidor **petit** per fer-ne una còpia (p. ex. un LXC de proves, o el Redmine de la RA3).

### Pas 1 · L'emmagatzematge del Proxmox (web)

<span class="etq etq-maquina">Màquina</span> Web del Proxmox. **Eina:** *Centre de dades → Emmagatzematge → Afegeix → NFS*.

| Camp | Valor |
|---|---|
| ID | `truenas-copies` |
| Servidor | `192.168.150.101` |
| Export | `/mnt/backups/BackUps` (desplegable) |
| Contingut | **Fitxer de còpia VZDump** (només aquest) |

→ **Afegeix**.

<span class="etq etq-veure">Què has de veure</span> `truenas-copies` a l'arbre de cada node, amb la icona de disc i l'ús (≈ 10 GB).

<span class="etq etq-falla">Si no surt</span> Si el desplegable *Export* és buit, el Proxmox no arriba al TrueNAS o no és a *Hosts*. Comprova-ho al shell del node: `showmount -e 192.168.150.101`.

### Pas 2 · El mateix, amb ordres

<span class="etq etq-maquina">Màquina</span> Web del Proxmox → node → **>_ Shell**.

```bash
pvesm status                                  # truenas-copies  nfs  active ...
cat /etc/pve/storage.cfg | sed -n '/truenas-copies/,/^$/p'
findmnt /mnt/pve/truenas-copies               # el Proxmox l'ha muntat sol
```

<span class="etq etq-veure">Què has de veure</span> L'entrada `nfs: truenas-copies` amb `server`, `export`, `path /mnt/pve/truenas-copies` i `content backup`.

Comenta l'ordre equivalent per crear-lo: `pvesm add nfs truenas-copies --server 192.168.150.101 --export /mnt/backups/BackUps --content backup`.

### Pas 3 · Una còpia petita

<span class="etq etq-maquina">Màquina</span> Web del Proxmox. **Eina:** VM o contenidor de prova → *Còpia de seguretat* → **Fes una còpia ara** → Emmagatzematge `truenas-copies`, Mode *Snapshot*, Compressió *ZSTD*.

<span class="etq etq-veure">Què has de veure</span> La tasca acaba amb *TASK OK* i la còpia surt a *truenas-copies → Còpies de seguretat*.

### Pas 4 · US3: muntatge permanent

<span class="etq etq-maquina">Màquina</span> `vagrant ssh us3`. **Eina:** terminal d'US3-DEMO.

```bash
sudo mkdir -p /mnt/copies
echo '192.168.150.101:/mnt/backups/BackUps  /mnt/copies  nfs  _netdev,nofail,x-systemd.automount,x-systemd.mount-timeout=10  0  0' | sudo tee -a /etc/fstab
sudo systemctl daemon-reload
ls /mnt/copies ; findmnt /mnt/copies
```

<span class="etq etq-fa">Què fa</span> Afegeix el muntatge a `fstab` amb les mateixes opcions que el playbook de la RA3 (d.2). Explica una per una: `_netdev`, `nofail`, `x-systemd.automount`, `x-systemd.mount-timeout`.

<span class="etq etq-veure">Què has de veure</span> `ls` mostra `dump/` (la còpia del pas 3) i `findmnt` el tipus `nfs` o `nfs4`.

<span class="etq etq-falla">Si no surt</span> Si la línia ja hi era (la posa Ansible a la RA3), no la dupliquis: `grep copies /etc/fstab`.

### Pas 5 · Persistència

<span class="etq etq-maquina">Màquina</span> Portàtil.

```bash
vagrant reload us3
vagrant ssh us3 -c "ls /mnt/copies/dump | head ; findmnt /mnt/copies"
```

<span class="etq etq-veure">Què has de veure</span> Després de reiniciar, el contingut torna a ser-hi.

Pregunta: *i si el TrueNAS està apagat quan arrenca US3?* Si vols ensenyar-ho: atura el servei NFS del TrueNAS, `vagrant reload us3` → arrenca igualment (per `nofail`), i `ls /mnt/copies` dona error passats 10 s. Torna a engegar el servei.

### Pas 6 · Gestionar les còpies des del Proxmox

<span class="etq etq-maquina">Màquina</span> Web del Proxmox → *truenas-copies → Còpies de seguretat*.

1. **Llistar:** les còpies amb data, mida i convidat.
2. **Protegir:** selecciona la còpia → **Protegeix** (la retenció `keep-last` no l'esborrarà).
3. **Restaurar a prova:** **Restaura** → *VM/CT ID* **nou** (p. ex. 9100) → *Única* marcat → **Restaura**. Comprova que arrenca i esborra-la després.
4. **Espai:** *truenas-copies → Resum*.

Al shell del node: `pvesm list truenas-copies` i `ls -lh /mnt/pve/truenas-copies/dump/`.

<span class="etq etq-veure">Què has de veure</span> La restauració acaba amb *TASK OK* i el convidat nou arrenca. Remarca: **una còpia que no s'ha restaurat mai no se sap si funciona**.

### Pas 7 · Gestionar les còpies des d'US3

<span class="etq etq-maquina">Màquina</span> US3-DEMO.

```bash
ls -lh /mnt/copies/dump/                      # les còpies del Proxmox
du -sh /mnt/copies/* ; df -h /mnt/copies      # qui ocupa què i quant queda
sha256sum /mnt/copies/dump/*.zst | head -2    # empremta per comprovar la integritat més endavant
touch /mnt/copies/prova-usuari                # com a vagrant (no root): Permission denied
sudo touch /mnt/copies/prova-root && sudo rm /mnt/copies/prova-root
```

<span class="etq etq-veure">Què has de veure</span> Les mateixes còpies que al Proxmox (és el mateix recurs, vist des d'un altre sistema); l'usuari normal **no** pot escriure; root sí.

### Pas 8 · Esborrar amb criteri

<span class="etq etq-maquina">Màquina</span> Web del Proxmox. Desprotegeix la còpia del pas 6 i **Elimina-la**; esborra també la VM restaurada (9100).

<span class="etq etq-veure">Què has de veure / decidir amb la classe</span> *qui pot esborrar còpies i des d'on?* (Només els administradors, des del Proxmox o amb root als equips autoritzats; mai un usuari normal ni un equip de fora de la llista.) Recorda l'espai: **10 GB per a tot el grup**.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. `pvesm status` mostra `truenas-copies` *active* (passos 1 i 2).
2. Hi ha almenys una còpia a `truenas-copies` (pas 3).
3. US3 té `/mnt/copies` a `fstab` i hi veu `dump/` (pas 4).
4. Després de `vagrant reload us3`, `/mnt/copies` torna a funcionar (pas 5).
5. S'ha restaurat una còpia a un ID nou i s'ha esborrat (passos 6 i 8).
6. Un usuari normal d'US3 no pot escriure al recurs (pas 7).
