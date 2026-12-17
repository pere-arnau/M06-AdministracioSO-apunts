# Demo 2 · Claus dels administradors desplegades amb Ansible a US1–US4

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** a.3 · f.1 · d.1 (SSH endurit a les quatre)  
    :lucide-clock-3: **Durada aproximada:** 50–60 min  
    :lucide-calendar: **Sessió 2 · SSH i Ansible**


!!! warning "Avís"
    Les ordres d'aquesta demo s'han contrastat amb la documentació oficial, però **no s'han provat al laboratori**. Fes-la sencera una vegada abans de la classe, amb el teu portàtil, i apunta qualsevol diferència. Les demos són perquè les facis davant de la classe i, després, l'alumnat les repeteixi amb les seves màquines.

## Valors d'aquesta demo

Substitueix-los pels del teu laboratori abans de començar. Al text, el que has de canviar va entre `< >` o porta una **X**. Són els mateixos valors que les demos de la RA1 i de la RA3.

| Element | Valor de la demo | Comentari |
|---|---|---|
| Número de grup (X) | `0` per al laboratori del professor | Host-Only **192.168.6X.0/24** (aquí 192.168.60.0) · interna **192.168.15X.0/24** (aquí 192.168.150.0) |
| Portàtil (adaptador Host-Only) | `192.168.60.1` | La posa VirtualBox: cap VM la fa servir |
| WS1-DEMO | `192.168.60.10` | Windows Server 2025, DC del domini `demo.xxx.yyy` (NetBIOS `DEMO`) de les demos de la RA1 |
| US1-DEMO | `192.168.60.11` · br0 `192.168.150.11` | Projecte Vagrant `pr1-ra3` de la RA3 (controlador Ansible) |
| US2-DEMO · US3-DEMO · US4-DEMO | `192.168.60.12` · `.13` · `.14` | Mateix projecte Vagrant |
| WC1-DEMO | `192.168.60.20` | Windows 11 al domini, sessió `DEMO\apuig` |
| UD1-DEMO | `192.168.60.30` | Ubuntu Desktop, DNS = WS1-DEMO |
| Administradors nominals | `apuig` (Anna Puig) i `bsoler` (Bernat Soler) *[FICTÍCIA]* | Els usuaris de les demos de la RA1, a Administradors del domini |
| Zona DNS d'US1 | `xxx.yyy` *[FICTÍCIA]* | `us1.xxx.yyy` … `us4.xxx.yyy` |
| Proxmox del grup | `https://<IP_PROXMOX>:8006` (p. ex. `192.168.150.100`) | Node del CPD a la vmbr0 |

<span class="etq etq-seguretat">Seguretat del laboratori</span> Treballa sempre a la Host-Only i a la interna del grup, mai contra equips de l'aula ni d'Internet. **Fes una instantània de les VM abans de començar** (`vagrant snapshot save abans-ra4` per a les de Vagrant; VirtualBox → *Instantànies* → *Pren* per a WS1, WC1 i UD1).

## Com obrir les eines

- **Terminal del portàtil:** a Windows, botó dret a Inici → *Terminal* (PowerShell; no cal administrador). A Linux o macOS, l'aplicació *Terminal*. Windows 10/11 ja porten `ssh`, `scp` i `ssh-keygen`.
- **Terminal d'una VM de Vagrant:** al terminal del portàtil, dins de la carpeta del projecte (`cd pr1-ra3`), `vagrant ssh us1`. El prompt canvia a `vagrant@us1:~$`. Per sortir, `exit`.
- **Usuari d'Ansible dins d'US1:** `sudo -iu ansible`. El prompt canvia a `ansible@us1:~$`. Per tornar, `exit`.
- **Editor dins d'una VM Linux:** `sudo nano <fitxer>`. Desar: Ctrl + O i Enter. Sortir: Ctrl + X.
- **PowerShell com a administrador (WS1, WC1):** botó dret a Inici → *Terminal (administrador)*. Si surt el control de comptes d'usuari, *Sí*.
- **Consoles de Windows:** Win + R → el nom (`dsa.msc`, `services.msc`, `eventvwr.msc`, `sysdm.cpl`) → Enter.
- **Terminal d'Ubuntu Desktop (UD1):** Ctrl + Alt + T.
- **Web de Proxmox:** navegador → `https://<IP_PROXMOX>:8006` → accepta l'avís del certificat (*Avançat → Continua*).

## Objectiu

Fer amb **Ansible**, a les **quatre** màquines alhora, el que a la demo 1 s'ha fet a mà a US2: el compte nominal, la **clau pública de l'administrador** i la configuració segura d'SSH. Després, entrar a **US1, US2, US3 i US4 sense contrasenya**. És exactament l'a.3.

## Què necessites

- El projecte `pr1-ra3` amb **Ansible funcionant** (demo 7 de la RA3: usuari `ansible` a les quatre màquines i el controlador a US1). Si tens la instantània, `vagrant snapshot restore` fins a aquell punt.
- La clau pública que has creat a la demo 1 (`~/.ssh/id_ed25519.pub` del portàtil).

Explica a la pissarra la diferència entre les **dues claus**: la de l'usuari `ansible` (la posa **Vagrant**, serveix perquè Ansible entri) i la **teva** (la posarà **Ansible**, serveix perquè **tu** entris).

### Pas 1 · Ansible respon

<span class="etq etq-maquina">Màquina</span> Portàtil → US1-DEMO. **Eina:** terminal.

```bash
cd pr1-ra3
vagrant ssh us1
sudo -iu ansible
ansible all -m ping
```

<span class="etq etq-fa">Què fa</span> Entra a US1, canvia a l'usuari `ansible` i fa un *ping* d'Ansible (una connexió SSH i una prova de Python) a totes les màquines de l'inventari.

<span class="etq etq-veure">Què has de veure</span> Quatre blocs `us1 | SUCCESS`, `us2 | SUCCESS`, `us3 | SUCCESS`, `us4 | SUCCESS` amb `"ping": "pong"`.

<span class="etq etq-falla">Si no surt</span> `UNREACHABLE` en un client → `vagrant status` (és engegat?) i, a US1, `ssh -i ~/.ssh/id_ed25519 ansible@192.168.60.12`. Si no hi ha Ansible, cal fer abans la demo 7 de la RA3.

Deixa aquesta finestra oberta.

### Pas 2 · La clau pública, a la carpeta del projecte

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** un **segon** terminal del portàtil.

A **Windows** (PowerShell):

```powershell
cd pr1-ra3
New-Item -ItemType Directory -Force ansible\claus-admins | Out-Null
Copy-Item $env:USERPROFILE\.ssh\id_ed25519.pub ansible\claus-admins\apuig.pub
Get-Content ansible\claus-admins\apuig.pub
```

A **Linux o macOS**:

```bash
cd pr1-ra3
mkdir -p ansible/claus-admins
cp ~/.ssh/id_ed25519.pub ansible/claus-admins/apuig.pub
cat ansible/claus-admins/apuig.pub
```

<span class="etq etq-fa">Què fa</span> Copia la teva clau **pública** a la carpeta del projecte. US1 veu aquesta carpeta com a `/vagrant`.

<span class="etq etq-veure">Què has de veure</span> Una línia que comença per `ssh-ed25519 AAAA...` i acaba amb `apuig@pr1`.

Insisteix: **només** la `.pub`. Si algú copia el fitxer sense `.pub`, està publicant la seva clau privada.

### Pas 3 · US1 la veu

<span class="etq etq-maquina">Màquina</span> US1-DEMO (finestra del pas 1, usuari `ansible`). **Eina:** terminal.

```bash
ls -l /vagrant/ansible/claus-admins/
```

<span class="etq etq-veure">Què has de veure</span> `apuig.pub`.

<span class="etq etq-falla">Si no surt</span> La carpeta compartida no s'ha actualitzat: al portàtil, `vagrant reload us1` (o, si la sincronització és `rsync`, `vagrant rsync us1`).

### Pas 4 · El playbook

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text (Bloc de notes, VS Code…). Crea `pr1-ra3/ansible/admins.yml`:

```yaml
# Usuaris administradors nominals amb la seva clau pública (RA4 a.3 i f.1)
- name: Administradors amb accés SSH per clau
  hosts: all
  become: true
  vars:
    admins: [apuig]                 # un nom per membre del grup
  tasks:
    - name: Usuari nominal amb sudo
      ansible.builtin.user:
        name: "{{ item }}"
        groups: sudo
        append: true
        shell: /bin/bash
      loop: "{{ admins }}"

    - name: La seva clau pública a authorized_keys
      ansible.posix.authorized_key:
        user: "{{ item }}"
        key: "{{ lookup('file', '/vagrant/ansible/claus-admins/' + item + '.pub') }}"
        state: present
      loop: "{{ admins }}"

    - name: SSH endurit (només claus, sense root)
      ansible.builtin.copy:
        dest: /etc/ssh/sshd_config.d/10-pr1.conf
        content: |
          PermitRootLogin no
          PasswordAuthentication no
          KbdInteractiveAuthentication no
          MaxAuthTries 3
        mode: "0644"
        validate: /usr/sbin/sshd -t -f %s
      notify: Recarrega ssh

  handlers:
    - name: Recarrega ssh
      ansible.builtin.service:
        name: ssh
        state: reloaded
```

Desa amb finals de línia **LF** i l'**indentació amb espais** (mai tabuladors).

**Què fa** (explica-ho tasca per tasca): crea l'usuari i l'afegeix a `sudo`; posa la clau pública a `authorized_keys` (crea `.ssh` amb els permisos bons); deixa el fitxer de configuració d'SSH, però **només si `sshd -t` el dona per bo** (`validate`); i, si ha canviat, recarrega SSH (el *handler*).

### Pas 5 · Provar-lo sense canviar res

<span class="etq etq-maquina">Màquina</span> US1-DEMO (usuari `ansible`). **Eina:** terminal.

```bash
cd /vagrant/ansible
ansible-playbook admins.yml --syntax-check
ansible-playbook admins.yml --check --diff
```

<span class="etq etq-fa">Què fa</span> La primera comprova la sintaxi del YAML; la segona és un **assaig**: diu què canviaria a cada màquina, sense canviar-ho.

<span class="etq etq-veure">Què has de veure</span> `playbook: admins.yml` (sintaxi bona) i, a l'assaig, `changed` a US1, US3 i US4 i `ok` a US2 (la demo 1 ja ho va fer a mà).

<span class="etq etq-falla">Si no surt</span> 

| Missatge | Què fer |
|---|---|
| `couldn't resolve module/action 'ansible.posix.authorized_key'` | `ansible-galaxy collection install ansible.posix` (només hi ha `ansible-core`) |
| `could not find file ... apuig.pub` | Pas 3: el fitxer no és a `/vagrant/ansible/claus-admins/` |
| `failed to validate` amb `Missing privilege separation directory` | `ansible all -b -m file -a "path=/run/sshd state=directory mode=0755"` i torna-hi |
| `Syntax Error while loading YAML` | Indentació: obre el fitxer i revisa els espais de la línia indicada |

### Pas 6 · Executar-lo (dues vegades)

<span class="etq etq-maquina">Màquina</span> US1-DEMO (usuari `ansible`, carpeta `/vagrant/ansible`). **Eina:** terminal.

```bash
ansible-playbook admins.yml
ansible-playbook admins.yml
```

<span class="etq etq-veure">Què has de veure</span> La primera vegada, al *PLAY RECAP*, `changed=3` (o 4 amb el *handler*) a US1, US3 i US4; la segona, **`changed=0`** a totes: el playbook és **idempotent**.

Explica: *si demà hi ha un company nou, afegeixes `bsoler` a la llista, poses `bsoler.pub` a la carpeta i tornes a executar el playbook. Si hi hagués una US5, l'afegeixes a l'inventari.*

### Pas 7 · Entrar a les quatre sense contrasenya

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** segon terminal del portàtil.

A **Windows** (PowerShell):

```powershell
11..14 | ForEach-Object { ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new "apuig@192.168.60.$_" hostname }
```

A **Linux o macOS**:

```bash
for ip in 11 12 13 14; do ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new apuig@192.168.60.$ip hostname; done
```

<span class="etq etq-fa">Què fa</span> Entra a cada màquina amb `BatchMode=yes` (sense preguntar mai contrasenya) i hi executa `hostname`. `accept-new` accepta l'empremta de les màquines noves sense preguntar (però avisaria si una ja coneguda canviés).

<span class="etq etq-veure">Què has de veure</span> `us1`, `us2`, `us3`, `us4`. **Aquesta captura és l'evidència principal de l'a.3.**

<span class="etq etq-falla">Si no surt</span> `Permission denied (publickey)` en una màquina → torna a executar el playbook i mira'n la sortida per a aquella màquina; `Host key verification failed` → `ssh-keygen -R 192.168.60.1N` (la màquina s'ha recreat).

### Pas 8 · La contrasenya ja no serveix, a cap

<span class="etq etq-maquina">Màquina</span> US1-DEMO (usuari `ansible`). **Eina:** terminal.

```bash
ansible all -b -m shell -a "sshd -T | grep -E '^passwordauthentication|^permitrootlogin'"
ansible all -m command -a "id apuig"
```

<span class="etq etq-fa">Què fa</span> Executa, a les quatre màquines alhora, `sshd -T` (configuració efectiva) i `id apuig`.

<span class="etq etq-veure">Què has de veure</span> A cada màquina, `passwordauthentication no` i `permitrootlogin no`, i `groups=...(apuig),27(sudo)`.

### Pas 9 · Que es desplegui sol (RA3)

<span class="etq etq-maquina">Màquina</span> Portàtil (editor) i US1-DEMO. **Eina:** editor i terminal.

Obre `ansible/site.yml` i afegeix-hi, al final:

```yaml
- import_playbook: admins.yml
```

```bash
ansible-playbook /vagrant/ansible/site.yml
```

<span class="etq etq-veure">Què has de veure</span> El *PLAY RECAP* de tot el desplegament, ara també amb el play *Administradors amb accés SSH per clau*, i `changed=0` en aquest play.

Comenta: així, després d'un `vagrant destroy` + `up`, els administradors tornen a tenir accés **sense fer res a mà**.

### Pas 10 · Treure l'accés a algú (explicació)

<span class="etq etq-maquina">Màquina</span> Pissarra (no cal executar-ho).

Per donar de baixa un administrador: posar `state: absent` a la seva clau (`authorized_key`) i, si cal, `state: absent` a l'usuari, i tornar a executar el playbook. Pregunta a la classe: *quant trigaries a treure l'accés d'un company a les quatre màquines?* (una ordre).

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. `ansible all -m ping` des d'US1 (usuari `ansible`) → 4 × SUCCESS → si no, pas 1 (o la demo 7 de la RA3).
2. `ls /vagrant/ansible/claus-admins/apuig.pub` a US1 → si no, passos 2 i 3.
3. `ansible-playbook admins.yml --syntax-check` → si no, pas 4.
4. La segona execució del playbook dona `changed=0` → si no, pas 6.
5. El bucle `BatchMode=yes` des del portàtil mostra us1–us4 → si no, pas 7.
6. `site.yml` conté `import_playbook: admins.yml` → si no, pas 9.
