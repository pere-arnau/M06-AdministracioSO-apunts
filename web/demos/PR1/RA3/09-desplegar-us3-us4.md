# Demo 9 · Desplegar US3 (FOG) i US4 (iPXE) amb Ansible, i la prova final des de zero

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** I.4 · I.5 · I.1–I.5 (prova final)  
    :lucide-clock-3: **Durada aproximada:** 75–90 min + la prova final (30–45 min, sense supervisió)  
    :lucide-calendar: **Sessió 7 · Ansible**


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

Desplegar amb **playbooks** el servidor **FOG** i els seus requisits a US3 i el servidor d'arrencada **iPXE** (TFTPD-HPA + Apache2) a US4, ajuntar-ho tot a `site.yml` i fer la **prova final** de tots els apartats I: `vagrant destroy`, `vagrant up` i una sola ordre de desplegament.

**Avís de temps:** la instal·lació de FOG triga **10–20 minuts** i baixa força dades. Llança-la al principi (pas 2) i, mentre corre, explica US4.

## Què necessites

- El projecte `pr1-ra3` amb US1 i US2 desplegades (demo 8, o `vagrant snapshot restore serveis-us1-us2`).
- Bona connexió a Internet.

### Pas 1 · El playbook d'US3

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text.

`ansible/us3.yml` (el de la guia, pàgina I.4, amb els valors del laboratori):

```yaml
- name: US3 · FOG Project i requisits (I.4)
  hosts: us3
  become: true
  vars:
    fog_ip: 192.168.60.13
    fog_if: enp0s8
  tasks:
    - name: Requisits de FOG
      ansible.builtin.apt:
        name: [git, apache2, mariadb-server, php, php-cli, php-mysql, php-curl, php-gd, php-mbstring, libapache2-mod-php]
        state: present
        update_cache: true

    - name: Codi de FOG (versió estable)
      ansible.builtin.git:
        repo: https://github.com/FOGProject/fogproject.git
        dest: /opt/fogproject
        version: stable
        depth: 1

    - name: Respostes de l'instal·lador (Host-Only, sense DHCP)
      ansible.builtin.copy:
        dest: /opt/fog/.fogsettings
        force: false                      # si ja existeix (FOG instal·lat), no el toquis
        content: |
          ipaddress='{{ fog_ip }}'
          interface='{{ fog_if }}'
          submask='255.255.255.0'
          routeraddress='192.168.60.11'
          dnsaddress='192.168.60.11'
          dodhcp='N'
          bldhcp='0'
          installtype='N'
          installlang='0'
          donate='0'

    - name: Instal·lació de FOG sense preguntes (només la primera vegada)
      ansible.builtin.command: ./installfog.sh -y
      args:
        chdir: /opt/fogproject/bin
        creates: /var/www/html/fog/index.php

    - name: Serveis habilitats i en marxa
      ansible.builtin.service: { name: "{{ item }}", enabled: true, state: started }
      loop: [apache2, mariadb]
```

Explica els tres trucs que el fan automàtic: (1) `.fogsettings` creat **abans** de l'instal·lador, amb la IP de la Host-Only i **`dodhcp='N'`** (FOG no farà de DHCP: ja el fa US1); (2) `installfog.sh -y` (sense preguntes); (3) `creates:` (no es repeteix si FOG ja hi és).

### Pas 2 · Desplegar US3 (deixa-ho corrent)

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal (usuari `ansible`).

```bash
vagrant ssh us1
sudo -iu ansible
ansible-playbook /vagrant/ansible/us3.yml
```

<span class="etq etq-veure">Què has de veure</span> Les tasques de paquets i Git en groc i, a *Instal·lació de FOG sense preguntes*, l'espera llarga. Al final, `us3 : ... failed=0`.

<span class="etq etq-falla">Si no surt</span> Si l'instal·lador falla, la sortida d'Ansible mostra les últimes línies; el registre complet és a US3, a `/opt/fogproject/bin/error_logs/`. **La instal·lació no interactiva no s'ha provat al laboratori:** si no funciona, l'alternativa vàlida és executar `sudo ./installfog.sh` a mà a US3 (respon: instal·lació normal, interfície `enp0s8`, **sense DHCP**) i documentar-ho a la memòria, mantenint al playbook els requisits.

### Pas 3 · Els fitxers i el playbook d'US4 (mentre s'instal·la FOG)

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text.

`provision/fitxers/us4/www/boot.ipxe`:

```text
#!ipxe
echo Arrencada per xarxa del PR1 (US4)
chain http://192.168.60.14/real_boot_script.php.html || shell
```

`provision/fitxers/us4/www/real_boot_script.php.html` (menú de prova; el de Puppy és a la RA2, demo 7):

```text
#!ipxe
menu PR1 · US4 · Arrencada per xarxa
item shell Consola d'iPXE
item reboot Reinicia
choose opcio && goto ${opcio}
:shell
shell
:reboot
reboot
```

`provision/fitxers/us4/www/index.html`:

```html
<!DOCTYPE html><html lang="ca"><head><meta charset="utf-8"><title>US4</title></head>
<body><h1>US4 · servidor d'arrencada per xarxa del PR1</h1></body></html>
```

`ansible/us4.yml` (guia, pàgina I.5):

```yaml
- name: US4 · iPXE amb TFTPD-HPA i Apache2 (I.5)
  hosts: us4
  become: true
  vars:
    fitxers: /vagrant/provision/fitxers/us4
  tasks:
    - name: Paquets (ipxe porta els carregadors ja compilats)
      ansible.builtin.apt: { name: [tftpd-hpa, apache2, ipxe], state: present, update_cache: true }

    - name: TFTP només a la Host-Only
      ansible.builtin.lineinfile:
        path: /etc/default/tftpd-hpa
        regexp: '^TFTP_ADDRESS='
        line: 'TFTP_ADDRESS="192.168.60.14:69"'
      notify: Reinicia TFTP

    - name: Carregadors iPXE a l'arrel del TFTP (ipxe.efi és el que diu l'esquema)
      ansible.builtin.copy:
        src: "/usr/lib/ipxe/{{ item }}"
        dest: /srv/tftp/
        remote_src: true
      loop: [ipxe.efi, undionly.kpxe]

    - name: Fitxers web de l'arrencada (boot.ipxe, real_boot_script.php.html, index.html)
      ansible.builtin.copy:
        src: "{{ fitxers }}/www/"
        dest: /var/www/html/
      # Puppy (vmlinuz, initrd amb els .sfs) és gran: no el posis al repositori;
      # copia'l des d'una carpeta del portàtil o baixa'l amb get_url

    - name: Serveis habilitats i en marxa
      ansible.builtin.service: { name: "{{ item }}", enabled: true, state: started }
      loop: [tftpd-hpa, apache2]

  handlers:
    - name: Reinicia TFTP
      ansible.builtin.service: { name: tftpd-hpa, state: restarted }
```

### Pas 4 · Desplegar i comprovar US4

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal (una altra finestra: `vagrant ssh us1`, `sudo -iu ansible`).

```bash
ansible-playbook /vagrant/ansible/us4.yml
ansible us4 -b -a "ss -ulpn sport = :69"
ansible us4 -a "ls -l /srv/tftp"
```

<span class="etq etq-veure">Què has de veure</span> `failed=0`; `in.tftpd` escoltant a `192.168.60.14:69`; i `ipxe.efi` i `undionly.kpxe` a `/srv/tftp`.

<span class="etq etq-falla">Si no surt</span> *Could not find or access '/usr/lib/ipxe/ipxe.efi'* → a US4, `dpkg -L ipxe | grep -E "efi|kpxe"` mostra els noms reals; corregeix el playbook.

Prova el TFTP i l'HTTP com ho faria UD2, des d'US1 (usuari `vagrant`, no `ansible`: escriu `exit` una vegada):

```bash
sudo apt-get install -y tftp-hpa
cd /tmp && tftp 192.168.60.14 -c get ipxe.efi && ls -l ipxe.efi
curl -s http://192.168.60.14/boot.ipxe
```

<span class="etq etq-veure">Què has de veure</span> El fitxer `ipxe.efi` (uns centenars de KB) i el contingut de `boot.ipxe`. Si tens UD2 de la RA2, afegeix la seva reserva a `dhcpd.conf` (pàgina I.5) i arrenca-la: veuràs el menú.

### Pas 5 · Comprovar US3

<span class="etq etq-maquina">Màquina</span> US1-DEMO i portàtil. **Eina:** terminal i navegador.

Quan acabi el pas 2:

```bash
ansible us3 -b -a "systemctl is-active apache2 mariadb tftpd-hpa"
curl -sI http://192.168.60.13/fog/management/ | head -1
ansible us3 -b -a "systemctl is-active isc-dhcp-server"
```

<span class="etq etq-veure">Què has de veure</span> Tres `active`; `HTTP/1.1 200 OK` (o `302`, redirecció a l'inici de sessió); i, a l'última, `inactive` o *could not be found*: **FOG no fa de DHCP**.

Al navegador del portàtil: `http://192.168.60.13/fog/management` → usuari `fog`, contrasenya `password`. Ensenya el menú i explica que s'ha de canviar la contrasenya.

### Pas 6 · Ajuntar-ho tot: site.yml i comprovacio.yml

<span class="etq etq-maquina">Màquina</span> Portàtil i US1-DEMO. **Eina:** editor de text i terminal.

`ansible/site.yml`:

```yaml
# Desplegament complet de la capa 2 (RA3 I.2-I.5 i d.2)
- import_playbook: comu.yml          # a totes: zona horària, eines, còpies (d.2)
- import_playbook: us1.yml           # DNS primari, Apache2, Webalizer
- import_playbook: us2.yml           # DNS secundari, NGINX
- import_playbook: us3.yml           # FOG i requisits (Apache2, MariaDB, PHP, Git)
- import_playbook: us4.yml           # iPXE: TFTP i Apache2
- import_playbook: comprovacio.yml   # comprova que tot respon
```

`ansible/comprovacio.yml`:

```yaml
- name: Comprovació dels serveis desplegats
  hosts: all
  become: true
  vars:
    serveis:
      us1: [isc-dhcp-server, named, apache2]
      us2: [named, nginx]
      us3: [apache2, mariadb]
      us4: [tftpd-hpa, apache2]
  tasks:
    - name: Els serveis de la màquina estan actius
      ansible.builtin.command: "systemctl is-active {{ item }}"
      loop: "{{ serveis[inventory_hostname] }}"
      changed_when: false
    - name: Còpies programades (d.2)
      ansible.builtin.command: systemctl is-enabled copia-programari.timer
      changed_when: false
```

Després, a US1 (usuari `ansible`):

```bash
ansible-playbook /vagrant/ansible/site.yml
```

<span class="etq etq-veure">Què has de veure</span> Tots els plays seguits i, al PLAY RECAP, les quatre màquines amb `failed=0` i **`changed=0`** (ja estava tot desplegat): l'estat desitjat es manté.

### Pas 7 · La prova final des de zero (I.1–I.5)

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal del portàtil.

Aquesta prova és **la que ha de fer l'alumnat** per a tots els apartats I. Triga 30–45 minuts: llança-la al començament d'un descans o del treball autònom.

```bash
exit ; exit
vagrant destroy -f
vagrant up
vagrant provision us1 --provision-with desplegament
```

<span class="etq etq-fa">Què fa</span> Esborra les quatre màquines; les torna a crear amb la capa 1 (xarxes, br0, DHCP, usuari i clau d'Ansible); i executa `site.yml` des d'US1 (capa 2).

<span class="etq etq-veure">Què has de veure</span> Al final, el PLAY RECAP de `site.yml` amb `failed=0` a les quatre màquines i el play de comprovació en verd. **Sense cap pas manual.** Repeteix el pas 5 de la demo 8 (`dig`, `curl`) i el pas 4 d'aquesta: tot respon igual.

<span class="etq etq-falla">Si no surt</span> Si un client surt `UNREACHABLE` en el desplegament, és que no té IP a la Host-Only: `vagrant ssh us2 -c "ip -br a"`. Si s'ha aturat a FOG, el pas 2.

### Pas 8 · Tancar

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal del portàtil.

```bash
vagrant snapshot save complet
vagrant halt
```

<span class="etq etq-veure">Què has de veure</span> La instantània `complet` i les quatre màquines `poweroff`.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. `ansible-playbook us3.yml` ha acabat amb `failed=0` (o FOG instal·lat a mà i documentat) → si no, passos 1–2.
2. `/srv/tftp` d'US4 té `ipxe.efi` i el client `tftp` el baixa → si no, passos 3–4.
3. La web de FOG respon i US3 no té DHCP actiu → si no, pas 5.
4. `site.yml` acaba amb `changed=0` a les quatre màquines → si no, pas 6.
5. Després de `destroy` + `up` + `desplegament`, tot respon sense passos manuals → si no, pas 7.
