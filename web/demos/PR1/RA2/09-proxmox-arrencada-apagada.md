# Demo 9 · Proxmox: arrencada ordenada, apagada ordenada i IPMI

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** d.3 · g.3 · e.1 · g.6 · Extra.4  
    :lucide-clock-3: **Durada aproximada:** 60–90 min (millor en dues parts)  
    :lucide-calendar: **Sessió 5 · CPD**


!!! warning "Avís"
    Les ordres d'aquesta demo s'han contrastat amb la documentació oficial, però **no s'han provat al laboratori**. Fes-la sencera una vegada abans de la classe, amb el teu portàtil, i apunta qualsevol diferència.

## Valors d'aquesta demo

| Element | Valor de la demo | Comentari |
|---|---|---|
| Node Proxmox del grup | `pve-g0` · `https://<IP_PROXMOX>:8006` | La IP d'administració del vostre node (vmbr0, 192.168.15X.0/24) |
| Usuari | `root@pam` o el vostre usuari del grup d'administradors | |
| VM TrueNAS | ID `<ID_TRUENAS>` (p. ex. 101) | *[FICTÍCIA]*: mireu els ID reals amb `qm list` |
| VM USP1 (Ubuntu Server) | ID `<ID_USP1>` (p. ex. 102) | Amb Apache2 i BIND9 |
| VM WS1P (Windows Server) | ID `<ID_WS1P>` (p. ex. 103) | |
| Contenidor Redmine | ID `<ID_REDMINE>` (p. ex. 200) | LXC |
| IPMI del Supermicro | `https://<IP_IPMI>` · usuari `<USUARI_IPMI>` | Xarxa de gestió aïllada |
| Equip des d'on es fa la prova IPMI | Un Ubuntu (UD1 o el portàtil) a la xarxa de gestió | Amb `ipmitool` |

<span class="etq etq-seguretat">Seguretat</span> Les proves d'apagada **aturen tot el CPD del grup**. Pacta l'hora, avisa i fes còpia (`vzdump`) de les VM importants abans.

## Com obrir les eines

- **Interfície web de Proxmox:** navegador → `https://<IP_PROXMOX>:8006` → accepta l'avís del certificat → usuari i *Reialme* `Linux PAM` (per a root) o `Proxmox VE` (usuaris del grup).
- **Shell del node:** a la interfície web, selecciona el node (columna esquerra) → botó **>_ Shell** (a dalt a la dreta). També per SSH: `ssh root@<IP_PROXMOX>`.
- **Consola d'una VM:** selecciona la VM → **>_ Console**.
- **Interfície web de l'IPMI:** navegador → `https://<IP_IPMI>`.
- **PowerShell a WS1P:** consola de la VM → botó dret a Inici → *Terminal (administrador)*.

## Objectiu

Configurar que els convidats del Proxmox **arrenquin sols i en ordre** (d.3), comprovar-ho després d'un reinici (g.3), demostrar amb els **registres** que l'apagada del node és **ordenada** per a les VM i els seus serveis (e.1) i que, al final, el **servidor físic s'apaga** (g.6), vist per **IPMI**.

**Recomanació:** fes la **part A** (passos 1–6, configuració i reinici) en una sessió i la **part B** (passos 7–11, apagada i IPMI) en una altra, a primera hora, quan ningú fa servir el CPD.

## Què necessites

- El node Proxmox del grup amb almenys: una VM Linux (USP1), una VM Windows (WS1P), el TrueNAS i, si n'hi ha, un contenidor LXC.
- Accés a l'IPMI del Supermicro des d'un equip de la xarxa de gestió.
- La pantalla del navegador projectada.

## Part A · Arrencada ordenada

### Pas 1 · Inventari dels convidats

<span class="etq etq-maquina">Màquina</span> Node Proxmox. **Eina:** shell del node.

```bash
qm list
pct list
pveversion
```

<span class="etq etq-fa">Què fa</span> `qm list` llista les VM (ID, nom, estat, memòria); `pct list`, els contenidors LXC; `pveversion`, la versió de Proxmox.

<span class="etq etq-veure">Què has de veure</span> Els ID reals. Apunta'ls a la taula de valors.

### Pas 2 · Decidir l'ordre amb la classe

<span class="etq etq-maquina">Màquina</span> Pissarra. **Eina:** —.

Pregunta: *si el CPD s'engega sol després d'un tall de llum, en quin ordre han d'arrencar?* Arribeu a una taula com aquesta:

| Ordre | Convidat | up (s) | Per què |
|---|---|---|---|
| 1 | TrueNAS | 60 | Els altres hi munten NFS |
| 2 | USP1 | 30 | DNS i web |
| 3 | Redmine (LXC) | — | Aplicació |
| 4 | WS1P | — | Client |

`up` és el temps que Proxmox espera **després** d'engegar aquest convidat abans d'engegar el següent.

### Pas 3 · Configurar onboot i startup

<span class="etq etq-maquina">Màquina</span> Node Proxmox. **Eina:** shell del node.

```bash
qm set <ID_TRUENAS> --onboot 1 --startup order=1,up=60,down=180
qm set <ID_USP1> --onboot 1 --startup order=2,up=30,down=120
pct set <ID_REDMINE> --onboot 1 --startup order=3
qm set <ID_WS1P> --onboot 1 --startup order=4,down=180
qm config <ID_USP1> | grep -E 'onboot|startup'
```

<span class="etq etq-fa">Què fa</span> `--onboot 1` fa que el convidat s'engegui quan arrenca el node. `--startup order=N,up=S,down=S` fixa l'ordre, l'espera després d'engegar-lo i el temps màxim que s'esperarà la seva apagada. `qm config` mostra la configuració resultant.

<span class="etq etq-grafic">Alternativa gràfica</span> Selecciona la VM → **Opcions** → doble clic a **Inicia en arrencar** (marca-ho) i a **Ordre d'inici/aturada** (omple *Ordre*, *Retard d'inici* i *Temps d'espera d'aturada*).

<span class="etq etq-veure">Què has de veure</span> `onboot: 1` i `startup: order=2,up=30,down=120`.

### Pas 4 · L'agent del convidat (per a l'apagada)

<span class="etq etq-maquina">Màquina</span> Node i USP1. **Eina:** shell del node i consola d'USP1.

Al **node**:

```bash
qm set <ID_USP1> --agent enabled=1
```

A **USP1** (consola):

```bash
sudo apt-get install -y qemu-guest-agent
sudo systemctl enable --now qemu-guest-agent
```

Atura i engega USP1 (no n'hi ha prou amb reiniciar des de dins): a la web, USP1 → **Atura** → **Inicia**. Després, al **node**:

```bash
qm agent <ID_USP1> ping && echo "l'agent respon"
qm agent <ID_USP1> network-get-interfaces | grep -m3 ip-address\"
```

<span class="etq etq-fa">Què fa</span> Activa el canal de l'agent a la VM i instal·la el servei dins d'Ubuntu. El **ping** de l'agent comprova que Proxmox hi parla; `network-get-interfaces` mostra les IP de la VM llegides per l'agent.

<span class="etq etq-veure">Què has de veure</span> `l'agent respon` i les IP. A la web, al *Resum* de la VM, apareixen les IP. A **WS1P**, l'agent ve amb els controladors VirtIO (ISO `virtio-win`): si no el té, Proxmox l'apagarà per ACPI.

<span class="etq etq-falla">Si no surt</span> `QEMU guest agent is not running`: o el servei no està actiu dins de la VM, o no s'ha fet *Atura* + *Inicia* després d'activar l'opció.

### Pas 5 · Serveis habilitats dins dels convidats

<span class="etq etq-maquina">Màquina</span> USP1. **Eina:** consola d'USP1.

```bash
systemctl is-enabled apache2 named
systemctl is-active apache2 named
```

Si hi ha l'Ubuntu Desktop amb Docker:

```bash
docker ps --format 'table {{.Names}}\t{{.Status}}'
docker inspect -f '{{.Name}} {{.HostConfig.RestartPolicy.Name}}' $(docker ps -q)
docker update --restart unless-stopped <contenidor_bind9>
```

<span class="etq etq-fa">Què fa</span> Comprova que els serveis arrencaran amb la VM; als contenidors Docker, mostra i canvia la **política de reinici** (`unless-stopped`: torna a arrencar sempre, excepte si l'has aturat a mà).

<span class="etq etq-veure">Què has de veure</span> `enabled` i `active`; a Docker, `unless-stopped` o `always`. Amb `no`, el contenidor **no** tornaria després del reinici.

### Pas 6 · Reiniciar el node i llegir l'ordre real (g.3)

<span class="etq etq-maquina">Màquina</span> Node. **Eina:** web i shell del node.

Web: selecciona el **node** → **Reinicia**. Quan torni (uns minuts), **sense tocar res**:

```bash
journalctl -b -u pve-guests --no-pager
qm list ; pct list
```

<span class="etq etq-fa">Què fa</span> El primer mostra què ha fet el servei que engega els convidats en aquesta arrencada; el segon, l'estat de tots.

<span class="etq etq-veure">Què has de veure</span> Les línies d'inici dels convidats **en l'ordre definit** (TrueNAS, USP1, Redmine, WS1P), separades pels temps `up`, i tots *running*. A la web, *Node → Tasques* mostra la tasca **Start all VMs and Containers**. Després, des d'un altre equip, prova un servei de cada convidat (per exemple `curl -I http://<IP_USP1>` i `showmount -e <IP_TRUENAS>`).

<span class="etq etq-falla">Si no surt</span> Si un convidat no ha arrencat, comprova `onboot`; si ho ha fet però en un altre ordre, comprova que no estigui gestionat per **HA** (*Datacenter → HA*).

## Part B · Apagada ordenada (e.1) i IPMI (g.6)

### Pas 7 · Preparar l'observació

<span class="etq etq-maquina">Màquina</span> Equip de la xarxa de gestió. **Eina:** terminal.

```bash
sudo apt-get install -y ipmitool
export IPMI_PASSWORD='<contrasenya_IPMI>'
ipmitool -I lanplus -H <IP_IPMI> -U <USUARI_IPMI> -E chassis power status
ipmitool -I lanplus -H <IP_IPMI> -U <USUARI_IPMI> -E sel elist | tail -3
date
```

<span class="etq etq-fa">Què fa</span> Instal·la `ipmitool`; desa la contrasenya en una variable perquè no surti a la línia d'ordres (`-E` la llegeix d'allà); consulta l'estat de l'alimentació i els tres últims esdeveniments del maquinari (SEL); `date` deixa l'hora a la pantalla.

<span class="etq etq-grafic">Alternativa gràfica</span> Web de l'IPMI → *Remote Control → Power Control* (estat) i *Server Health → Event Log*.

<span class="etq etq-veure">Què has de veure</span> `Chassis Power is on`.

<span class="etq etq-falla">Si no surt</span> *Unable to establish IPMI v2 / RMCP+ session*: IP, usuari o contrasenya incorrectes, o l'equip no és a la xarxa de gestió.

### Pas 8 · Apagar el node de manera ordenada

<span class="etq etq-maquina">Màquina</span> Node. **Eina:** web de Proxmox.

Selecciona el **node** → **Atura** (*Shutdown*) → confirma. ⚠ **No** facis servir *Stop* a les VM ni el botó d'alimentació.

Mentrestant, a l'equip de gestió, repeteix cada 15 segons:

```bash
date ; ipmitool -I lanplus -H <IP_IPMI> -U <USUARI_IPMI> -E chassis power status
```

<span class="etq etq-veure">Què has de veure</span> La web es desconnecta; durant uns minuts `Chassis Power is on` (s'estan aturant les VM) i, finalment, **`Chassis Power is off`**. Apunta **l'hora exacta** del canvi.

### Pas 9 · Tornar a engegar i comprovar l'IPMI (g.6)

<span class="etq etq-maquina">Màquina</span> Equip de gestió. **Eina:** terminal.

```bash
ipmitool -I lanplus -H <IP_IPMI> -U <USUARI_IPMI> -E sel elist | tail -5
ipmitool -I lanplus -H <IP_IPMI> -U <USUARI_IPMI> -E chassis power on
```

<span class="etq etq-fa">Què fa</span> Llegeix els últims esdeveniments del maquinari i torna a engegar el servidor.

<span class="etq etq-veure">Què has de veure</span> Al SEL, segons el model, un esdeveniment d'apagada amb l'hora. Ja tens l'evidència del g.6: **estat abans, ordre d'apagada, estat després, amb hores**. Remarca: *chassis power on* sí que es pot fer servir; *chassis power off* **no** per a la prova (seria un tall dur).

### Pas 10 · Llegir els registres de l'apagada (e.1)

<span class="etq etq-maquina">Màquina</span> Node (quan hagi tornat). **Eina:** shell del node.

```bash
journalctl --list-boots | tail -3
journalctl -b -1 -u pve-guests --no-pager
journalctl -b -1 -n 40 --no-pager
```

<span class="etq etq-fa">Què fa</span> Llista les arrencades; mostra el que va fer `pve-guests` a l'arrencada **anterior** (`-b -1`), que inclou l'aturada dels convidats; i els últims missatges del node abans d'apagar-se.

<span class="etq etq-veure">Què has de veure</span> L'aturada dels convidats en **ordre invers** (WS1P, Redmine, USP1 i, l'últim, TrueNAS), cadascun abans del seu temps `down`. Si algun s'ha **forçat** (*timeout*, *kill*), apareix aquí.

A **USP1** (consola):

```bash
journalctl -b -1 -n 25 --no-pager
journalctl -b -1 -u apache2 -u named --no-pager | tail -6
```

<span class="etq etq-veure">Què has de veure</span> Systemd aturant els serveis (*Stopping The Apache HTTP Server...*, *Stopped BIND Domain Name Server*) i, al final, *Reached target System Power Off* o *Power-Off*. Són processos que han rebut **SIGTERM** i han acabat bé.

A **WS1P** (PowerShell com a administrador):

```powershell
Get-WinEvent -FilterHashtable @{LogName='System'; Id=1074,6006,6008} -MaxEvents 6 |
  Format-Table TimeCreated, Id, Message -Wrap
```

<span class="etq etq-veure">Què has de veure</span> Un **1074** (qui ha demanat l'apagada), un **6006** (registre aturat netament) i **cap 6008** (apagada inesperada) a l'hora de la prova.

<span class="etq etq-falla">Si no surt</span> Si WS1P té un 6008, Proxmox la va forçar: sense agent, amb sessió bloquejada o amb un `down` massa curt. Corregeix-ho i repeteix la prova un altre dia: també és una bona evidència (problema detectat i resolt).

### Pas 11 · La conclusió amb la classe

<span class="etq etq-maquina">Màquina</span> Pissarra. **Eina:** —.

Ordena els fets: **serveis** (SIGTERM dins de cada VM) → **VM** (ACPI o agent, en ordre invers) → **node** (systemd) → **maquinari** (power off, vist per IPMI). És la frase que lliga l'e.1 i el g.6.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. `onboot` i `startup` posats (pas 3): `qm config <ID> | grep -E 'onboot|startup'`.
2. Agent actiu a USP1 (pas 4): `qm agent <ID_USP1> ping`.
3. Node reiniciat i convidats en marxa (pas 6): `qm list`.
4. Node apagat i tornat a engegar (passos 8–9): `chassis power status` diu *on*.
5. Registres revisats (pas 10).

## Què han d'entendre els alumnes

- `onboot` + `startup` converteixen les dependències en un ordre d'arrencada; l'apagada va a l'inrevés.
- Proxmox apaga per ACPI o per l'agent; si la VM no respon, la força passat el temps `down`.
- «S'ha apagat bé» es demostra amb registres (e.1) i amb l'IPMI (g.6), mai amb una foto.

## Riscos i mitigació

- Atura tot el CPD del grup: pacta l'hora i fes `vzdump` abans.
- Mai *Stop* ni *chassis power off* per a les proves: pot corrompre els discos (TrueNAS, bases de dades de Zabbix i Redmine).
- L'IPMI no ha de ser accessible des de la xarxa de l'aula ni amb la contrasenya per defecte.

## Si alguna cosa falla

| Símptoma | Què fer |
|---|---|
| Un convidat no arrenca sol | `onboot` a 0, o està a l'HA |
| Proxmox triga molt a apagar-se | Una VM no respon a l'ACPI i s'espera el `down` sencer: instal·la-hi l'agent |
| El servidor no s'apaga del tot | Revisa a la BIOS el suport ACPI; mira el SEL |
| El servidor es torna a engegar sol | Política de *restore on AC power loss* o una ordre de l'IPMI: revisa la BIOS |
