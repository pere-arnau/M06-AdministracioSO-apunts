# Demo 8 · Desplegar amb Ansible els serveis d'US1 i US2: DNS primari i secundari, Apache, Webalizer i NGINX

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** I.2 · I.3  
    :lucide-clock-3: **Durada aproximada:** 75–90 min  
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

Desplegar amb **playbooks** els serveis d'US1 (DNS primari amb la delegació a WS1, Apache2 amb *server-status* i *server-info*, Webalizer) i d'US2 (DNS secundari i NGINX com a proxy invers), comprovar-los **des d'una altra màquina** i demostrar que Ansible **repara** una configuració que algú ha trencat.

## Què necessites

- El projecte `pr1-ra3` amb Ansible funcionant (demo 7, o `vagrant snapshot restore ansible`).

### Pas 1 · Els fitxers de BIND d'US1

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text. Tots els fitxers van a `provision/fitxers/us1/`.

`named.conf.options`:

```text
options {
    directory "/var/cache/bind";
    listen-on { 127.0.0.1; 192.168.60.11; 192.168.150.11; };
    allow-query { localhost; 192.168.60.0/24; 192.168.150.0/24; };
    allow-recursion { localhost; 192.168.60.0/24; 192.168.150.0/24; };
    forwarders { 1.1.1.1; 8.8.8.8; };
    dnssec-validation auto;
};
```

`named.conf.local`:

```text
zone "xxx.yyy" {
    type primary;
    file "/etc/bind/db.xxx.yyy";
    allow-transfer { 192.168.60.12; };
    also-notify { 192.168.60.12; };
};
zone "60.168.192.in-addr.arpa" {
    type primary;
    file "/etc/bind/db.192.168.60";
    allow-transfer { 192.168.60.12; };
    also-notify { 192.168.60.12; };
};
```

`db.xxx.yyy`:

```text
$TTL 3600
@         IN SOA  us1.xxx.yyy. admin.xxx.yyy. ( 2026121001 3600 900 604800 3600 )
          IN NS   us1.xxx.yyy.
          IN NS   us2.xxx.yyy.
us1       IN A    192.168.60.11
us2       IN A    192.168.60.12
us3       IN A    192.168.60.13
us4       IN A    192.168.60.14
www       IN CNAME us1
; Delegació del 3r nivell al WS1 (RA1): registre NS i registre de cola (glue)
demo      IN NS   ws1.demo.xxx.yyy.
ws1.demo  IN A    192.168.60.10
```

`db.192.168.60`:

```text
$TTL 3600
@   IN SOA us1.xxx.yyy. admin.xxx.yyy. ( 2026121001 3600 900 604800 3600 )
    IN NS  us1.xxx.yyy.
    IN NS  us2.xxx.yyy.
11  IN PTR us1.xxx.yyy.
12  IN PTR us2.xxx.yyy.
13  IN PTR us3.xxx.yyy.
14  IN PTR us4.xxx.yyy.
```

`pr1-estat.conf` (Apache):

```apache
<Location /server-status>
    SetHandler server-status
    Require ip 127.0.0.1 192.168.60.0/24 192.168.150.0/24
</Location>
<Location /server-info>
    SetHandler server-info
    Require ip 127.0.0.1 192.168.60.0/24 192.168.150.0/24
</Location>
```

### Pas 2 · Els fitxers d'US2

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text. A `provision/fitxers/us2/`.

`named.conf.local`:

```text
zone "xxx.yyy" { type secondary; primaries { 192.168.60.11; }; file "/var/lib/bind/db.xxx.yyy"; };
zone "60.168.192.in-addr.arpa" { type secondary; primaries { 192.168.60.11; }; file "/var/lib/bind/db.192.168.60"; };
```

`pr1-proxy`:

```text
server {
    listen 80;
    server_name www.xxx.yyy;
    location / {
        proxy_pass http://192.168.60.11;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

### Pas 3 · Els playbooks

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text.

`ansible/us1.yml` (el de la guia, pàgina I.2, amb els noms reals dels fitxers de zona):

```yaml
- name: US1 · DNS primari, Apache2 i Webalizer (I.2)
  hosts: us1
  become: true
  vars:
    fitxers: /vagrant/provision/fitxers/us1
  tasks:
    - name: Paquets
      ansible.builtin.apt:
        name: [bind9, bind9-utils, apache2, webalizer]
        state: present
        update_cache: true

    - name: Configuració de BIND (zona xxx.yyy, inversa i delegació a WS1)
      ansible.builtin.copy:
        src: "{{ fitxers }}/{{ item }}"
        dest: /etc/bind/
        owner: root
        group: bind
        mode: "0644"
      loop: [named.conf.options, named.conf.local, db.xxx.yyy, db.192.168.60]
      notify: Recarrega BIND

    - name: Comprova la configuració de BIND abans de recarregar
      ansible.builtin.command: named-checkconf
      changed_when: false

    - name: Mòduls status (systemstatus) i info (systeminfo) d'Apache
      ansible.builtin.command: "a2enmod {{ item }}"
      args:
        creates: "/etc/apache2/mods-enabled/{{ item }}.load"
      loop: [status, info]
      notify: Reinicia Apache

    - name: Pàgines /server-status i /server-info només per a les xarxes del PR1
      ansible.builtin.copy:
        src: "{{ fitxers }}/pr1-estat.conf"
        dest: /etc/apache2/conf-available/pr1-estat.conf
      notify: Reinicia Apache

    - name: Activa la configuració
      ansible.builtin.command: a2enconf pr1-estat
      args:
        creates: /etc/apache2/conf-enabled/pr1-estat.conf
      notify: Reinicia Apache

    - name: Webalizer llegeix el registre d'Apache i escriu a /var/www/html/webalizer
      ansible.builtin.lineinfile:
        path: /etc/webalizer/webalizer.conf
        regexp: "^{{ item.clau }} "
        line: "{{ item.clau }} {{ item.valor }}"
      loop:
        - { clau: LogFile,   valor: /var/log/apache2/access.log }
        - { clau: OutputDir, valor: /var/www/html/webalizer }

    - name: Webalizer cada hora (tasca de cron creada per Ansible)
      ansible.builtin.cron:
        name: webalizer-pr1
        minute: "5"
        job: "/usr/bin/webalizer -q"

    - name: Serveis habilitats i en marxa
      ansible.builtin.service: { name: "{{ item }}", enabled: true, state: started }
      loop: [named, apache2]

  handlers:
    - name: Recarrega BIND
      ansible.builtin.service: { name: named, state: reloaded }
    - name: Reinicia Apache
      ansible.builtin.service: { name: apache2, state: restarted }
```

`ansible/us2.yml` (guia, pàgina I.3):

```yaml
- name: US2 · DNS secundari i NGINX (I.3)
  hosts: us2
  become: true
  vars:
    fitxers: /vagrant/provision/fitxers/us2
  tasks:
    - name: Paquets
      ansible.builtin.apt: { name: [bind9, bind9-utils, nginx], state: present, update_cache: true }

    - name: Zones secundàries (la meva i les dels companys)
      ansible.builtin.copy:
        src: "{{ fitxers }}/named.conf.local"
        dest: /etc/bind/named.conf.local
        group: bind
        mode: "0644"
      notify: Recarrega BIND

    - name: Lloc del proxy invers
      ansible.builtin.copy:
        src: "{{ fitxers }}/pr1-proxy"
        dest: /etc/nginx/sites-available/pr1-proxy
      notify: Recarrega NGINX

    - name: Activa el lloc del proxy
      ansible.builtin.file:
        src: /etc/nginx/sites-available/pr1-proxy
        dest: /etc/nginx/sites-enabled/pr1-proxy
        state: link
      notify: Recarrega NGINX

    - name: Treu el lloc per defecte
      ansible.builtin.file: { path: /etc/nginx/sites-enabled/default, state: absent }
      notify: Recarrega NGINX

    - name: Comprova la sintaxi d'NGINX
      ansible.builtin.command: nginx -t
      changed_when: false

    - name: Serveis habilitats i en marxa
      ansible.builtin.service: { name: "{{ item }}", enabled: true, state: started }
      loop: [named, nginx]

  handlers:
    - name: Recarrega BIND
      ansible.builtin.service: { name: named, state: reloaded }
    - name: Recarrega NGINX
      ansible.builtin.service: { name: nginx, state: reloaded }
```

Repassa amb la classe l'estructura d'un *play*: `hosts` (a qui), `become` (amb `sudo`), `vars`, `tasks` (cada una amb un **nom** i un **mòdul**) i `handlers` (només s'executen si una tasca avisa amb `notify` i ha canviat alguna cosa).

### Pas 4 · Desplegar US1

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal (usuari `ansible`).

```bash
vagrant ssh us1
sudo -iu ansible
ansible-playbook /vagrant/ansible/us1.yml
```

<span class="etq etq-veure">Què has de veure</span> Les tasques en groc la primera vegada, els *handlers* (*RUNNING HANDLER [Recarrega BIND]*, *[Reinicia Apache]*) i `us1 : ok=... changed=... failed=0`.

<span class="etq etq-falla">Si no surt</span> La tasca *Comprova la configuració de BIND* falla → el missatge diu el fitxer i la línia (sovint un `;` que falta al final d'una línia de `named.conf.*`).

### Pas 5 · Comprovar US1 des d'US2

<span class="etq etq-maquina">Màquina</span> US2-DEMO. **Eina:** terminal (des del portàtil, en una altra finestra: `vagrant ssh us2`).

```bash
dig @192.168.60.11 us3.xxx.yyy +short
dig @192.168.60.11 -x 192.168.60.14 +short
dig @192.168.60.11 demo.xxx.yyy NS +norecurse
curl -s "http://192.168.60.11/server-status?auto" | head -3
curl -s http://192.168.60.11/server-info | grep -o "<title>.*</title>"
```

<span class="etq etq-fa">Què fa</span> Resol un nom i una adreça inversa contra US1; demana la **delegació** de `demo.xxx.yyy` (amb `+norecurse`, US1 respon amb la referència al WS1 sense haver-lo de consultar: funciona encara que WS1-DEMO estigui apagat); i consulta les pàgines d'estat i d'informació d'Apache.

<span class="etq etq-veure">Què has de veure</span> `192.168.60.13`; `us4.xxx.yyy.`; a la secció *AUTHORITY*, `demo.xxx.yyy. ... NS ws1.demo.xxx.yyy.` i a *ADDITIONAL*, `ws1.demo.xxx.yyy. ... A 192.168.60.10`; `Total Accesses: ...`; i el títol *Server Information*.

<span class="etq etq-falla">Si no surt</span> Amb WS1-DEMO engegat, si `dig @192.168.60.11 ws1.demo.xxx.yyy` dona `SERVFAIL`, és la validació DNSSEC d'un domini inventat: posa `dnssec-validation no;` a `named.conf.options` (laboratori) i torna a executar el playbook.

### Pas 6 · Webalizer

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal (usuari `ansible`).

```bash
sudo webalizer -q && ls /var/www/html/webalizer | head -3
sudo crontab -l -u root | grep -A1 webalizer
```

<span class="etq etq-fa">Què fa</span> Genera l'informe ara (no esperis l'hora) i mostra la tasca de cron que ha creat Ansible.

<span class="etq etq-veure">Què has de veure</span> `index.html` i altres fitxers; la línia `#Ansible: webalizer-pr1` i `5 * * * * /usr/bin/webalizer -q`. Obre `http://192.168.60.11/webalizer/` al navegador del portàtil.

### Pas 7 · Desplegar i comprovar US2

<span class="etq etq-maquina">Màquina</span> US1-DEMO i US2-DEMO. **Eina:** terminal.

A US1 (usuari `ansible`):

```bash
ansible-playbook /vagrant/ansible/us2.yml
```

A US2:

```bash
sudo ls -l /var/lib/bind/
dig @192.168.60.11 xxx.yyy SOA +short
dig @192.168.60.12 xxx.yyy SOA +short
curl -sI http://192.168.60.12/ | head -3
```

<span class="etq etq-veure">Què has de veure</span> Els fitxers `db.xxx.yyy` i `db.192.168.60` a `/var/lib/bind` (transferits des d'US1); **el mateix serial** (2026121001) als dos `dig`; i `HTTP/1.1 200 OK` amb `Server: nginx` (NGINX ha passat la petició a l'Apache d'US1).

<span class="etq etq-falla">Si no surt</span> `/var/lib/bind` buit → `journalctl -u named | grep -i transfer` a US2; sovint és `allow-transfer` a US1.

### Pas 8 · Ansible repara (estat desitjat)

<span class="etq etq-maquina">Màquina</span> US2-DEMO i US1-DEMO. **Eina:** terminal.

A US2, «trenca» la configuració:

```bash
sudo rm /etc/nginx/sites-enabled/pr1-proxy && sudo systemctl reload nginx
curl -sI http://192.168.60.12/ | head -1
```

A US1 (usuari `ansible`):

```bash
ansible-playbook /vagrant/ansible/us2.yml
```

A US2: `curl -sI http://192.168.60.12/ | head -1`.

<span class="etq etq-veure">Què has de veure</span> Després de trencar-ho, `404 Not Found` (o la pàgina per defecte); el playbook mostra **una** tasca *changed* (*Activa el lloc del proxy*) i el *handler*; i després, `200 OK` altra vegada. Ansible no executa ordres a cegues: **porta la màquina a l'estat descrit**.

### Pas 9 · Idempotència i instantània

<span class="etq etq-maquina">Màquina</span> US1-DEMO i portàtil. **Eina:** terminal.

```bash
ansible-playbook /vagrant/ansible/us1.yml /vagrant/ansible/us2.yml
exit ; exit
vagrant snapshot save serveis-us1-us2
```

<span class="etq etq-veure">Què has de veure</span> `changed=0` a US1 i US2.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. Existeixen els fitxers de BIND i `pr1-estat.conf` a `provision/fitxers/us1/` → si no, pas 1.
2. `ansible-playbook us1.yml` acaba amb `failed=0` → si no, passos 3–4.
3. Des d'US2, `dig @192.168.60.11 us3.xxx.yyy +short` → 192.168.60.13 → si no, pas 5.
4. `dig ... SOA` dona el mateix serial a US1 i US2 → si no, pas 7.
5. `curl -sI http://192.168.60.12/` → 200 amb `Server: nginx` → si no, passos 7–8.
6. La segona execució dels dos playbooks dona `changed=0` → pas 9.
