# Demo 7 · Ansible: controlador a US1, clients a US2–US4 i el primer playbook

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** I.2–I.5 (Ansible) · d.2 a les quatre màquines  
    :lucide-clock-3: **Durada aproximada:** 60–75 min  
    :lucide-calendar: **Sessió 6 · Ansible**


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

Afegir al projecte de la demo 6 la **capa 2**: instal·lar **Ansible** a US1, preparar US2–US4 com a **clients** (usuari, clau SSH), escriure l'**inventari**, provar-lo amb ordres puntuals i aplicar el **primer playbook** (`comu.yml`), que desplega a les quatre màquines les **còpies del programari** de la demo 5. Es veu la **idempotència**: la segona execució no canvia res.

## Què necessites

- El projecte `pr1-ra3` de la demo 6 amb les quatre màquines engegades (o `vagrant snapshot restore capa1`).
- El guió i les unitats de les còpies (demo 5 / guia, pàgina d.2).

### Pas 1 · Els scripts de la capa 1 per a Ansible

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text.

`provision/ansible-client.sh`:

```bash
#!/usr/bin/env bash
# Usuari "ansible" amb la clau pública del controlador (RA3 I.2-I.5)
set -e
CLAU=/vagrant/ansible/claus/id_ed25519
mkdir -p /vagrant/ansible/claus
[ -f "$CLAU" ] || ssh-keygen -q -t ed25519 -N '' -C "ansible@pr1" -f "$CLAU"   # només la primera vegada
id ansible >/dev/null 2>&1 || useradd -m -s /bin/bash ansible
echo "ansible ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/ansible
chmod 440 /etc/sudoers.d/ansible
install -d -m 700 -o ansible -g ansible /home/ansible/.ssh
install -m 600 -o ansible -g ansible "$CLAU.pub" /home/ansible/.ssh/authorized_keys
apt-get install -y python3 openssh-server
```

`provision/ansible-controlador.sh`:

```bash
#!/usr/bin/env bash
set -e
apt-get update && apt-get install -y ansible
# La clau privada, copiada amb permisos 600 (a /vagrant els permisos són massa oberts i SSH la rebutjaria)
install -m 600 -o ansible -g ansible /vagrant/ansible/claus/id_ed25519 /home/ansible/.ssh/id_ed25519
install -D -m 644 /vagrant/ansible/ansible.cfg  /etc/ansible/ansible.cfg
install -D -m 644 /vagrant/ansible/inventari.ini /etc/ansible/hosts
```

Crea també `pr1-ra3/.gitignore`:

```text
.vagrant/
ansible/claus/
copies/
```

<span class="etq etq-fa">Què fa</span> El primer script crea a cada màquina l'usuari `ansible` amb permís de `sudo` i hi posa la clau pública (la genera la primera vegada a `ansible/claus/`); el segon instal·la Ansible a US1 i hi copia la clau privada i la configuració. El `.gitignore` evita pujar la clau privada al repositori.

### Pas 2 · L'inventari i la configuració

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text.

`ansible/inventari.ini`:

```ini
[controlador]
us1 ansible_connection=local

[clients]
us2 ansible_host=192.168.60.12
us3 ansible_host=192.168.60.13
us4 ansible_host=192.168.60.14

[all:vars]
grup=0
zona=xxx.yyy
copies_nfs=false
truenas_ip=<IP_TRUENAS>
truenas_export=/mnt/<pool>/BackUps
```

`ansible/ansible.cfg`:

```ini
[defaults]
inventory = /etc/ansible/hosts
remote_user = ansible
private_key_file = /home/ansible/.ssh/id_ed25519
host_key_checking = False             ; laboratori: amb destroy + up, les claus d'equip canvien
interpreter_python = auto_silent
```

`copies_nfs=false` vol dir que a la demo **no** es munta l'NFS del TrueNAS (les còpies aniran a `/vagrant/copies`). Si tens el TrueNAS, posa `true` i la IP i l'exportació reals.

### Pas 3 · Activar la capa 2 al Vagrantfile

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text i terminal.

Al Vagrantfile, **treu els `#`** que vas posar a la demo 6 (línia `ansible-client` i bloc `controlador`/`desplegament`). Després:

```bash
vagrant validate
vagrant provision --provision-with ansible-client
vagrant provision us1 --provision-with controlador
```

<span class="etq etq-fa">Què fa</span> `--provision-with` executa **només** les provisions amb aquest nom, a les màquines engegades (sense nom de màquina, a totes). Així no cal refer les VM.

<span class="etq etq-veure">Què has de veure</span> Cap error, i al portàtil, la carpeta `ansible/claus` amb `id_ed25519` i `id_ed25519.pub`.

<span class="etq etq-falla">Si no surt</span> *The provisioner ... doesn't exist*: el nom de `--provision-with` ha de ser exactament el del Vagrantfile.

### Pas 4 · Ansible respon

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal (usuari `ansible`).

```bash
vagrant ssh us1
sudo -iu ansible
ansible --version | head -3
ansible-inventory --graph
ansible all -m ping
```

<span class="etq etq-fa">Què fa</span> Canvia a l'usuari `ansible`; mostra la versió i el fitxer de configuració que fa servir; dibuixa l'inventari; i comprova que pot entrar a les quatre màquines i executar-hi Python.

<span class="etq etq-veure">Què has de veure</span> `config file = /etc/ansible/ansible.cfg`; l'arbre amb `@controlador: us1` i `@clients: us2, us3, us4`; i quatre blocs en verd amb `"ping": "pong"`.

<span class="etq etq-falla">Si no surt</span> `UNREACHABLE ... Permission denied (publickey)` → falta la clau al client (`vagrant provision us2 --provision-with ansible-client`) o els permisos de `/home/ansible/.ssh/id_ed25519` a US1 no són 600. `config file = None` → no s'ha copiat `ansible.cfg` (repeteix la provisió `controlador`).

### Pas 5 · Ordres puntuals i idempotència

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal (usuari `ansible`).

```bash
ansible all -a "hostname -I"
ansible clients -b -m ansible.builtin.apt -a "name=tree state=present"
ansible clients -b -m ansible.builtin.apt -a "name=tree state=present"
```

<span class="etq etq-fa">Què fa</span> La primera executa una ordre a les quatre màquines; les altres dues **instal·len** el paquet `tree` als clients amb el mòdul `apt` (`-b` = amb `sudo`).

<span class="etq etq-veure">Què has de veure</span> Les IP de cada màquina; la primera vegada, `CHANGED` en groc (ha instal·lat el paquet); la segona, **`SUCCESS`** en verd i `"changed": false`: el paquet ja hi era i no ha fet res. Això és la **idempotència**.

### Pas 6 · Els fitxers de les còpies per a Ansible

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text.

Copia a `ansible/fitxers/` els tres fitxers de la demo 5: `copia-programari.sh`, `copia-programari.service` i `copia-programari.timer` (el mateix contingut).

Crea `ansible/comu.yml` amb dos *plays* seguits. El primer, la configuració comuna:

```yaml
- name: Configuració comuna de les quatre màquines
  hosts: all
  become: true
  tasks:
    - name: Zona horària
      community.general.timezone: { name: Europe/Madrid }
    - name: Eines bàsiques
      ansible.builtin.apt:
        name: [vim, curl, dnsutils, net-tools, nfs-common]
        state: present
        update_cache: true
        cache_valid_time: 3600
```

El segon, a continuació al mateix fitxer, les còpies (d.2):

```yaml
# ansible/comu.yml (fragment)
- name: Còpies periòdiques del programari (d.2)
  hosts: all
  become: true
  tasks:
    - name: Paquet client NFS
      ansible.builtin.apt: { name: nfs-common, state: present }
    - name: Punt de muntatge de l'NFS de còpies
      ansible.posix.mount:
        path: /mnt/copies
        src: "{{ truenas_ip }}:{{ truenas_export }}"
        fstype: nfs
        opts: _netdev,nofail,x-systemd.automount,x-systemd.mount-timeout=10
        state: present
    - name: Guió de còpia
      ansible.builtin.copy: { src: /vagrant/ansible/fitxers/copia-programari.sh, dest: /usr/local/sbin/, mode: "0750" }
    - name: Unitats de systemd
      ansible.builtin.copy: { src: "/vagrant/ansible/fitxers/{{ item }}", dest: /etc/systemd/system/, mode: "0644" }
      loop: [copia-programari.service, copia-programari.timer]
    - name: Timer habilitat i en marxa
      ansible.builtin.systemd: { name: copia-programari.timer, enabled: true, state: started, daemon_reload: true }
```

I un canvi: a la tasca *Punt de muntatge de l'NFS de còpies* afegeix al final la línia `when: copies_nfs | bool` (al mateix nivell que `ansible.posix.mount:`), perquè, si no hi ha TrueNAS, no s'escrigui res a `/etc/fstab`. Queda així:

```yaml
    - name: Punt de muntatge de l'NFS de còpies
      ansible.posix.mount:
        path: /mnt/copies
        src: "{{ truenas_ip }}:{{ truenas_export }}"
        fstype: nfs
        opts: _netdev,nofail,x-systemd.automount,x-systemd.mount-timeout=10
        state: present
      when: copies_nfs | bool
```

### Pas 7 · Executar el playbook (dues vegades)

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal (usuari `ansible`).

```bash
ansible-playbook /vagrant/ansible/comu.yml --syntax-check
ansible-playbook /vagrant/ansible/comu.yml
ansible-playbook /vagrant/ansible/comu.yml
```

<span class="etq etq-fa">Què fa</span> Comprova la sintaxi; aplica el playbook a les quatre màquines; i el torna a aplicar.

<span class="etq etq-veure">Què has de veure</span> A la primera execució, tasques en groc (*changed*) i al **PLAY RECAP** `failed=0 unreachable=0` per a les quatre. A la segona, tot en verd i **`changed=0`** a les quatre.

<span class="etq etq-falla">Si no surt</span> `ERROR! couldn't resolve module/action 'community.general.timezone'` → canvia aquesta tasca per `ansible.builtin.command: timedatectl set-timezone Europe/Madrid` amb `changed_when: false`. Error de sintaxi YAML → revisa els **espais** (no tabuladors) a la línia indicada.

### Pas 8 · Comprovar les còpies a les quatre màquines (d.2)

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal (usuari `ansible`).

```bash
ansible all -a "systemctl list-timers copia-programari.timer --no-pager"
ansible all -b -a "systemctl start copia-programari.service"
ansible all -a "journalctl -t copia-programari -n 1 --no-pager"
ls /vagrant/copies/
```

<span class="etq etq-fa">Què fa</span> Mostra el timer de les quatre; executa la còpia ara a totes; en mostra el registre; i llista les carpetes de còpia (una per màquina) a la carpeta del projecte.

<span class="etq etq-veure">Què has de veure</span> Quatre timers amb NEXT a mitjanit; quatre missatges *Còpia feta a /vagrant/copies/usN/...*; i les carpetes `us1 us2 us3 us4`.

### Pas 9 · Instantània

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal del portàtil.

```bash
exit ; exit
vagrant snapshot save ansible
```

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. Hi ha `ansible/claus/id_ed25519.pub` al portàtil → si no, passos 1 i 3.
2. `ansible all -m ping` → quatre *pong* → si no, passos 3–4.
3. La segona execució de `comu.yml` acaba amb `changed=0` → si no, passos 6–7.
4. `ls /vagrant/copies/` mostra us1–us4 → si no, pas 8.
5. Existeix la instantània `ansible` → pas 9.
