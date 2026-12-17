# Demo 6 · Inventari dels serveis de compartició, prova de tots els serveis i fitxes de documentació

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** d.1 · f.1 · h.1 · b.1  
    :lucide-clock-3: **Durada aproximada:** 45–60 min  
    :lucide-calendar: **Sessió 5 · Comprovar i documentar**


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

Tancar la RA amb la classe: fer entre tots l'**inventari** dels serveis de compartició del projecte (d.1), fer **una prova de cada servei des del client que el fa servir** (f.1) i escriure en directe la **fitxa** d'un recurs (h.1) i la **taula de permisos** (b.1). És la demo que lliga les altres cinc.

## Què necessites

- Les demos 2–5 fetes (NFS, clients, SMB, VirtualBox).
- US4-DEMO amb TFTP i Apache d'arrencada (RA2).
- Projector amb un document en blanc (la memòria de la classe).

### Pas 1 · L'inventari, entre tots

<span class="etq etq-maquina">Màquina</span> Projector. **Eina:** la pregunta de la guia: *cada vegada que un fitxer passa d'una màquina a una altra al projecte, quin servei ho fa?*

Fes que la classe digui serveis i omple la taula *servei · servidor (sistema) · clients · per a què serveix · port*. N'hi han de sortir almenys deu: NFS `BackUps`, SMB `Software$`, `SYSVOL`/`NETLOGON`, carpetes de VirtualBox, portapapers, `/vagrant`, TFTP d'US4, HTTP d'arrencada, FOG, TFTP i DHCP d'Isard.

<span class="etq etq-veure">Què has de veure / decidir amb la classe</span> Que surtin els que **no passen per la xarxa** (portapapers, carpetes, `/vagrant`) i que l'**iSCSI** no hi surti com a servei en funcionament (anul·lat).

### Pas 2 · Comprovar al servidor no és comprovar

<span class="etq etq-maquina">Màquina</span> US4-DEMO (`vagrant ssh us4`).

```bash
systemctl is-active tftpd-hpa apache2
ss -ulpn | grep ':69 ' ; ss -tlpn | grep ':80 '
```

Pregunta: *això demostra que UD2 pot arrencar per xarxa?* (No: només que el servei està engegat. Cal provar-ho des d'un client.)

### Pas 3 · Prova de cada servei des d'un client

<span class="etq etq-maquina">Màquina</span> UD1-DEMO (terminal) i WC1-DEMO (PowerShell).

```bash
# UD1 → US4: TFTP i HTTP d'arrencada
sudo apt install -y tftp-hpa curl
tftp 192.168.60.14 -c get ipxe.efi && ls -l ipxe.efi
curl -I http://192.168.60.14/
# UD1 → WS1: SMB amb Kerberos (demo 4)
smbclient '//ws1.demo.xxx.yyy/Software$' --use-kerberos=required -c ls
# UD1 → TrueNAS: NFS (ha de fallar: prova negativa)
sudo mount -t nfs 192.168.150.101:/mnt/backups/BackUps /mnt/prova
# UD1: carpeta de VirtualBox
ls /media/sf_compartida
```

```powershell
# WC1 → WS1: SMB i SYSVOL
Test-Path '\\ws1\Software$\7z-x64.msi'
# WC1: carpeta de VirtualBox i HTTP d'arrencada
Get-ChildItem \\VBOXSVR\compartida
Invoke-WebRequest http://192.168.60.14/ -UseBasicParsing | Select-Object StatusCode
```

I, des d'US3 i del Proxmox, `findmnt /mnt/copies` i `pvesm status` (demo 3).

<span class="etq etq-veure">Què has de veure</span> Cada servei respon al client que el fa servir, i la prova negativa de l'NFS falla com ha de fallar. Omple la matriu *servei · des de · prova · resultat*.

<span class="etq etq-falla">Si no surt</span> `tftp` sense resposta → `ss -ulpn` a US4 (ha d'escoltar a la Host-Only) i el tallafoc; el fitxer pot tenir un altre nom (`ls /srv/tftp` a US4).

### Pas 4 · La taula de permisos (b.1)

<span class="etq etq-maquina">Màquina</span> Projector.

Amb el que s'ha fet a les demos 2, 4 i 5, omple: *recurs · servidor · qui hi accedeix · permís · mecanisme · qui NO hi accedeix (prova negativa)*. Una fila per a l'NFS, `Software$`, la carpeta de VirtualBox i `/srv/tftp`.

### Pas 5 · La fitxa d'un recurs (h.1)

<span class="etq etq-maquina">Màquina</span> Projector. Escriu en directe la fitxa de l'NFS `BackUps` amb els camps de la guia: servidor, emmagatzematge (disc → pool → dataset), ruta exportada, *Hosts*, permisos (*Maproot*), servei (*Start Automatically*), clients configurats (`truenas-copies`, `/mnt/copies`), com es comprova, qui el fa servir (RA3) i riscos (sense redundància, 10 GB, secrets).

<span class="etq etq-veure">Què has de veure / decidir amb la classe</span> La prova de la fitxa: *un company podria refer el recurs només amb això?* Demana a un alumne que la llegeixi i digui què li falta.

### Pas 6 · Errors que es veuen en corregir (pissarra)

<span class="etq etq-maquina">Màquina</span> Pissarra. Repassa els cinc més habituals: NFS sense *Hosts*, l'arrel del pool compartida, servei no automàtic, `fstab` sense `nofail`, només la prova positiva. Cada grup revisa la seva configuració contra la llista.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. L'inventari té almenys deu serveis, inclosos els que no passen per la xarxa, i cap iSCSI en funcionament (pas 1).
2. Cada servei s'ha provat des d'un client, amb la prova negativa de l'NFS (pas 3).
3. La taula de permisos té una fila per recurs amb la prova negativa (pas 4).
4. La fitxa de l'NFS té tots els camps i un alumne l'ha validada (pas 5).
