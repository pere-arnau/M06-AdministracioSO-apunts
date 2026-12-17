# Demo 5 · Còpies periòdiques del programari d'una VM: guió, timer, retenció i restauració

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** d.2 · h.1  
    :lucide-clock-3: **Durada aproximada:** 50–60 min  
    :lucide-calendar: **Sessió 4 · Vagrant**


!!! warning "Avís"
    Les ordres d'aquesta demo s'han contrastat amb la documentació oficial, però **no s'han provat al laboratori**. Fes-la sencera una vegada abans de la classe, amb el teu portàtil, i apunta qualsevol diferència.

## Valors d'aquesta demo

Substitueix-los pels del teu laboratori abans de començar. Al text, el que has de canviar va entre `< >` o porta una **X**.

| Element | Valor de la demo | Comentari |
|---|---|---|
| Número de grup (X) | `0` per al laboratori del professor | Host-Only **192.168.6X.0/24** (aquí 192.168.60.0) i interna **192.168.15X.0/24** (aquí 192.168.150.0) |
| Número d'alumne (k) | `1` | Bloc de la xarxa interna: .11–.14 per a l'alumne 1 |
| Portàtil (adaptador Host-Only) | `192.168.6X.1` | La posa VirtualBox: cap VM la fa servir |
| US1-DEMO | `192.168.6X.11` (Host-Only) · `192.168.15X.11` (br0) | DHCP, DNS, gateway, controlador Ansible |
| US2-DEMO · US3-DEMO · US4-DEMO | `.12` · `.13` · `.14` (Host-Only, per reserva) · `192.168.15X.12–14` (interna) | MAC Host-Only `08:00:27:00:00:12` · `:13` · `:14` |
| Zona DNS d'US1 | `xxx.yyy` *[FICTÍCIA]* | El domini propi de cada alumne |
| Carpeta del projecte Vagrant | `pr1-ra3` | Al portàtil del professor |
| Box | `pr1/ubuntu-server` | La box de l'institut (RA2, demo 3) |
| Targeta RJ45 del portàtil | `<TARGETA_RJ45>` | `VBoxManage list bridgedifs` → camp `Name` |
| Node Proxmox | `https://<IP_PROXMOX>:8006` | El node del grup (o el del professor) |
| TrueNAS | `<IP_TRUENAS>` · exportació `/mnt/<pool>/BackUps` | Recurs NFS de còpies (RA6) |

<span class="etq etq-seguretat">Seguretat del laboratori</span> Les demos de Vagrant es fan amb xarxes Host-Only i internes. El pont br0 surt pel cable del portàtil: **connecta'l al switch del grup, mai a la xarxa de l'aula** sense haver comprovat que el DHCP d'US1 només escolta a la Host-Only.

## Com obrir les eines

- **Terminal del portàtil (on hi ha Vagrant):** a Windows, botó dret a Inici → *Terminal* o *Windows PowerShell* (no cal administrador). A Linux o macOS, l'aplicació *Terminal*. Les ordres `vagrant` s'executen **dins de la carpeta del projecte** (`cd pr1-ra3`).
- **Terminal d'una VM de Vagrant:** des del terminal del portàtil, dins de la carpeta del projecte, `vagrant ssh us1` (o us2, us3, us4). El prompt canvia a `vagrant@us1:~$`. Per sortir, `exit`. Les ordres amb `sudo` no demanen contrasenya.
- **Usuari d'Ansible dins d'US1:** `sudo -iu ansible`. El prompt canvia a `ansible@us1:~$`. Per tornar, `exit`.
- **Editor de text dins d'una VM:** `sudo nano <fitxer>`. Desar: Ctrl + O i Enter. Sortir: Ctrl + X.
- **Editor de text al portàtil:** el Bloc de notes, VS Code o el que facis servir. Desa els fitxers `.sh` amb finals de línia **LF** (a VS Code, a baix a la dreta: *CRLF* → *LF*): amb CRLF els scripts fallen a Linux.
- **Shell del node Proxmox:** navegador → `https://<IP_PROXMOX>:8006` → selecciona el node → botó **>_ Shell**. També `ssh root@<IP_PROXMOX>`.
- **PowerShell com a administrador (Windows Server):** botó dret a Inici → *Terminal (administrador)*.

## Objectiu

Fer, a **una** màquina (US1-DEMO), la còpia periòdica del programari instal·lat: un guió que desa la **llista de paquets** i la **configuració**, un **timer diari** amb `Persistent=true`, la **retenció** i una **restauració**. A la demo 7, Ansible desplegarà el mateix a les quatre màquines.

## Què necessites

- El projecte Vagrant amb US1-DEMO engegada (`vagrant status`). Si encara no el tens, fes-ho amb qualsevol VM de Vagrant: el guió no depèn dels serveis.
- Opcional: el TrueNAS accessible des de la VM (amb br0, demo 6). Si no, la còpia va a `/vagrant/copies` (la carpeta del projecte, al portàtil), que és el que fa servir la demo.

### Pas 1 · On es desarà la còpia

<span class="etq etq-maquina">Màquina</span> Portàtil i US1-DEMO. **Eina:** terminal.

```bash
vagrant ssh us1
ls /vagrant
mountpoint /mnt/copies
```

<span class="etq etq-fa">Què fa</span> Entra a US1 i mostra la carpeta compartida `/vagrant` (és la carpeta del projecte al portàtil) i si hi ha l'NFS de còpies muntat.

<span class="etq etq-veure">Què has de veure</span> El `Vagrantfile` i la carpeta `provision` dins de `/vagrant`; `/mnt/copies is not a mountpoint` (o *No such file*): la demo farà servir `/vagrant/copies`.

Explica a la classe: **una còpia dins de la mateixa VM no serveix** (desapareix amb `vagrant destroy`). `/vagrant` és al disc del portàtil; l'NFS del TrueNAS, al CPD.

### Pas 2 · El guió

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** nano.

```bash
sudo nano /usr/local/sbin/copia-programari.sh
```

Escriu-hi aquest guió (és el mateix de la guia, pàgina d.2):

```bash
#!/usr/bin/env bash
# Còpia del programari instal·lat i la seva configuració (RA3 d.2)
set -euo pipefail
HOST=$(hostname -s)
DATA=$(date +%F_%H%M)
RETENCIO=7                                   # dies que es guarden les còpies

# 1) Destí: l'NFS del TrueNAS si respon; si no, la carpeta del projecte al portàtil
#    (ls activa el muntatge automàtic; findmnt comprova que de veritat és l'NFS)
if timeout 20 ls /mnt/copies/ >/dev/null 2>&1 && findmnt -t nfs,nfs4 /mnt/copies >/dev/null; then
    BASE=/mnt/copies
else
    BASE=/vagrant/copies
    logger -t copia-programari "NFS no disponible: copio a $BASE (portàtil)"
fi
DESTI="$BASE/$HOST/$DATA"
mkdir -p "$DESTI"

# 2) Programari instal·lat
dpkg --get-selections > "$DESTI/paquets.txt"
apt-mark showmanual   > "$DESTI/paquets-manuals.txt"

# 3) Configuració i dades de cada servei
DIRS="/etc"
case "$HOST" in
    us1) DIRS="$DIRS /var/www /var/lib/dhcp" ;;
    us2) DIRS="$DIRS /var/lib/bind" ;;
    us3) if command -v mysqldump >/dev/null; then
             mysqldump --single-transaction fog > "$DESTI/fog.sql" || logger -t copia-programari "AVÍS: sense bolcat de la BD fog"
         fi ;;
    us4) DIRS="$DIRS /srv/tftp /var/www/html" ;;
esac
EXISTEIXEN=""
for d in $DIRS; do [ -e "$d" ] && EXISTEIXEN="$EXISTEIXEN $d"; done   # només els directoris que hi són
# tar retorna 1 si un fitxer canvia mentre el copia (p. ex. un registre): ho acceptem; 2 o més és un error
tar --exclude='*.sfs' --exclude='*.iso' -czf "$DESTI/config.tar.gz" $EXISTEIXEN 2>/dev/null || [ $? -eq 1 ]
sha256sum "$DESTI"/* > "$DESTI/SHA256SUMS"   # per comprovar després que la còpia no està malmesa

# 4) Retenció: esborrar les còpies de més de RETENCIO dies (NOMÉS d'aquesta màquina)
find "$BASE/$HOST" -mindepth 1 -maxdepth 1 -type d -mtime +"$RETENCIO" -print -exec rm -rf {} +

logger -t copia-programari "Còpia feta a $DESTI ($(du -sh "$DESTI" | cut -f1))"
```

Desa i surt.

```bash
sudo chmod 750 /usr/local/sbin/copia-programari.sh
sudo bash -n /usr/local/sbin/copia-programari.sh && echo "sintaxi correcta"
```

<span class="etq etq-veure">Què has de veure</span> `sintaxi correcta`.

Repassa el guió amb la classe, bloc per bloc: destí (NFS o `/vagrant/copies`), llista de paquets, `tar` de `/etc` i de les dades de cada màquina (el `case` segons el nom), `sha256sum`, retenció amb `find -mtime +7` i el missatge final al registre.

### Pas 3 · Provar la retenció abans d'esborrar res

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal.

```bash
sudo mkdir -p /vagrant/copies/us1/2026-11-01_0000
sudo touch -d "2026-11-01" /vagrant/copies/us1/2026-11-01_0000
find /vagrant/copies/us1 -mindepth 1 -maxdepth 1 -type d -mtime +7 -print
```

<span class="etq etq-fa">Què fa</span> Crea una carpeta de còpia «antiga» (data canviada amb `touch -d`) i executa el `find` de la retenció **només amb `-print`**: diu què esborraria, sense esborrar.

<span class="etq etq-veure">Què has de veure</span> `/vagrant/copies/us1/2026-11-01_0000`. Ensenya-ho com a hàbit: **abans d'un `rm` automàtic, prova'l amb `-print`**.

<span class="etq etq-falla">Si no surt</span> A Windows, la carpeta compartida pot no conservar la data de `touch -d`; si no surt, explica-ho i continua (la retenció es veurà amb el temps).

### Pas 4 · Executar el guió a mà

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal.

```bash
sudo /usr/local/sbin/copia-programari.sh
journalctl -t copia-programari -n 2 --no-pager
ls -l /vagrant/copies/us1/
ls -lh /vagrant/copies/us1/$(ls /vagrant/copies/us1 | tail -1)
```

<span class="etq etq-veure">Què has de veure</span> Al registre, `NFS no disponible: copio a /vagrant/copies (portàtil)` i `Còpia feta a /vagrant/copies/us1/<data> (…)`; la carpeta antiga del pas 3 **ja no hi és** (retenció); a la carpeta nova, `paquets.txt`, `paquets-manuals.txt`, `config.tar.gz` i `SHA256SUMS`.

Obre la carpeta `copies` al **portàtil** (explorador de fitxers, dins de la carpeta del projecte): les còpies són fora de la VM.

<span class="etq etq-falla">Si no surt</span> Si el guió s'atura sense missatge, executa'l amb `sudo bash -x /usr/local/sbin/copia-programari.sh`: mostra cada ordre abans d'executar-la.

### Pas 5 · El servei i el timer

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** nano.

```bash
sudo nano /etc/systemd/system/copia-programari.service
sudo nano /etc/systemd/system/copia-programari.timer
```

Contingut dels dos fitxers:

```ini
# /etc/systemd/system/copia-programari.service
[Unit]
Description=Còpia del programari instal·lat (RA3 d.2)
After=network-online.target remote-fs.target
Wants=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/copia-programari.sh
```

```ini
# /etc/systemd/system/copia-programari.timer
[Unit]
Description=Còpia diària del programari (RA3 d.2)

[Timer]
OnCalendar=daily
Persistent=true
RandomizedDelaySec=10min

[Install]
WantedBy=timers.target
```

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now copia-programari.timer
systemctl list-timers copia-programari.timer
```

<span class="etq etq-veure">Què has de veure</span> NEXT = mitjanit vinent (més un retard aleatori de fins a 10 minuts).

Explica `Persistent=true` amb el portàtil: *a mitjanit el portàtil és a la motxilla; l'endemà, en fer `vagrant up`, systemd veu que s'ha perdut una execució i la fa.*

### Pas 6 · Provar el timer sense esperar a mitjanit

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal.

```bash
sudo systemctl start copia-programari.service
systemctl status copia-programari.service --no-pager | head -6
journalctl -u copia-programari.service -n 5 --no-pager
```

<span class="etq etq-fa">Què fa</span> Executa el servei (el mateix que executarà el timer) i en mostra l'estat i el registre.

<span class="etq etq-veure">Què has de veure</span> `Active: inactive (dead)` amb `status=0/SUCCESS` (un servei *oneshot* acaba després de fer la feina) i, al registre, `Finished copia-programari.service`.

<span class="etq etq-falla">Si no surt</span> `status=1/FAILURE`: el registre diu quina ordre ha fallat (`set -e` atura el guió al primer error).

### Pas 7 · Restaurar un fitxer (h.1)

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal.

```bash
D=/vagrant/copies/us1/$(ls /vagrant/copies/us1 | tail -1)
cd "$D" && sha256sum -c SHA256SUMS
sudo cp /etc/hostname /etc/hostname.bak && echo "malmes" | sudo tee /etc/hostname
mkdir -p /tmp/rest && sudo tar -xzf "$D/config.tar.gz" -C /tmp/rest etc/hostname
cat /tmp/rest/etc/hostname
sudo cp /tmp/rest/etc/hostname /etc/hostname && cat /etc/hostname
cd ~
```

<span class="etq etq-fa">Què fa</span> Comprova que la còpia no està malmesa (`sha256sum -c`); «espatlla» un fitxer de configuració; l'extreu de la còpia a una carpeta temporal (mai directament sobre `/`) i el torna al seu lloc.

<span class="etq etq-veure">Què has de veure</span> `OK` per a cada fitxer, el contingut `us1` a `/tmp/rest/etc/hostname` i, al final, `/etc/hostname` torna a dir `us1`.

### Pas 8 · Restaurar la llista de programari

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal.

```bash
grep -c install "$D/paquets.txt"
sudo dpkg --set-selections < "$D/paquets.txt"
sudo apt-get -s dselect-upgrade | tail -3
```

<span class="etq etq-fa">Què fa</span> Compta quants paquets hi ha a la còpia; marca'ls com a «a instal·lar»; i **simula** (`-s`) la instal·lació per veure què faria. En una màquina nova (després de `vagrant destroy` + `vagrant up`), sense `-s`, reinstal·laria el mateix programari.

<span class="etq etq-veure">Què has de veure</span> Un número de paquets (uns centenars) i, a la simulació, `0 upgraded, 0 newly installed` (la màquina ja els té tots).

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. `/usr/local/sbin/copia-programari.sh` existeix i té la sintaxi correcta → si no, pas 2.
2. Hi ha com a mínim una carpeta amb data a `/vagrant/copies/us1/` → si no, pas 4.
3. `systemctl list-timers copia-programari.timer` mostra la propera execució → si no, pas 5.
4. `systemctl status copia-programari.service` acaba amb `0/SUCCESS` → si no, pas 6.
5. `sha256sum -c` dona OK i `/etc/hostname` diu `us1` → si no, pas 7.
