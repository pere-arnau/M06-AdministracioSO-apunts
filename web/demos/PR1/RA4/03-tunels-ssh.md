# Demo 3 · Túnels SSH: la web de Proxmox a 127.0.0.1:4444

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** a.2 · e.1 (eines gràfiques externes) · h.1  
    :lucide-clock-3: **Durada aproximada:** 40–50 min  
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

Fer i **entendre** un túnel SSH local (`-L`): veure la web de Proxmox (port 8006 del node) al navegador del portàtil com si fos `https://127.0.0.1:4444`, passant per US1. Es fa amb ordres i amb **PuTTY** (eina gràfica). Si no tens el CPD a mà, el pas 8 fa el mateix amb un servei que només escolta dins d'US1.

## Què necessites

- US1-DEMO engegada, amb **br0** a la interna (RA3) i la teva clau desplegada (demo 2).
- El Proxmox del grup engegat a la vmbr0 (`<IP_PROXMOX>`), o fer només el pas 8.

### Pas 1 · Dibuixar el túnel

<span class="etq etq-maquina">Màquina</span> Pissarra.

```text
 [Navegador]  →  127.0.0.1:4444  →  [ssh al portàtil]  ══ túnel xifrat (22) ══>  [US1]  →  <IP_PROXMOX>:8006
   (1) ENTRADA: port local                                (2) PONT: servidor SSH    (3) SORTIDA: la fa el pont
```

Escriu l'ordre a sota i fes correspondre cada part: `ssh -N -L 4444:<IP_PROXMOX>:8006 apuig@192.168.60.11`. Remarca: **el destí s'escriu tal com el veu el pont (US1)**, no el portàtil.

### Pas 2 · El pont arriba al destí?

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal del portàtil (`ssh apuig@192.168.60.11`).

```bash
ip -br address show br0
curl -k -s -o /dev/null -w "%{http_code}\n" https://<IP_PROXMOX>:8006
```

<span class="etq etq-fa">Què fa</span> Mostra la IP d'US1 a la interna i demana la pàgina de Proxmox (`-k`: accepta el certificat autosignat) mostrant només el codi HTTP.

<span class="etq etq-veure">Què has de veure</span> `br0  UP  192.168.150.11/24` i `200`.

<span class="etq etq-falla">Si no surt</span> `000` → US1 no arriba al Proxmox: comprova el cable del portàtil (switch del grup), `ping <IP_PROXMOX>` i la br0 (RA3, demo 6). Si avui no hi ha CPD, salta al pas 8.

Surt d'US1 (`exit`).

### Pas 3 · Obrir el túnel

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal del portàtil (finestra A).

```bash
ssh -N -L 4444:<IP_PROXMOX>:8006 apuig@192.168.60.11
```

<span class="etq etq-fa">Què fa</span> Connecta a US1 amb la teva clau i obre el port **4444** al portàtil; tot el que hi entri sortirà d'US1 cap a `<IP_PROXMOX>:8006`. `-N`: no obre cap terminal.

<span class="etq etq-veure">Què has de veure</span> **res**: el cursor es queda parat. És normal: el túnel és obert mentre aquesta finestra no es tanqui.

<span class="etq etq-falla">Si no surt</span> `bind [127.0.0.1]:4444: Address already in use` → ja hi ha un altre túnel obert: tanca'l o fes servir `4445`.

### Pas 4 · El túnel escolta

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** un **altre** terminal del portàtil (finestra B).

A **Windows**:

```powershell
netstat -ano | findstr :4444
```

A **Linux o macOS**:

```bash
ss -tlnp | grep 4444
```

<span class="etq etq-veure">Què has de veure</span> `127.0.0.1:4444 ... LISTENING` (Windows) o `LISTEN ... 127.0.0.1:4444 ... ssh` (Linux).

### Pas 5 · Obrir la web pel túnel

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** navegador.

Adreça: **`https://127.0.0.1:4444`** → avís del certificat → *Avançat → Continua*.

<span class="etq etq-veure">Què has de veure</span> La pantalla d'inici de sessió de **Proxmox VE**, amb `127.0.0.1:4444` a la barra d'adreces. Entra-hi amb un usuari (demo 7) i ensenya que funciona tot, també la consola noVNC d'una VM.

**Aquesta captura és l'evidència de l'a.2.**

### Pas 6 · Qui fa la connexió final

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** finestra B → `ssh apuig@192.168.60.11`.

```bash
sudo ss -tnp | grep 8006
```

<span class="etq etq-veure">Què has de veure</span> Una connexió `ESTAB` de `192.168.150.11:<port>` cap a `<IP_PROXMOX>:8006`, del procés `sshd`. **És US1 qui parla amb el Proxmox**: el Proxmox veu la connexió com si vingués d'US1.

### Pas 7 · Tancar el túnel

<span class="etq etq-maquina">Màquina</span> Portàtil, finestra A. **Eina:** terminal.

Prem **Ctrl + C**. Recarrega el navegador.

<span class="etq etq-veure">Què has de veure</span> El navegador ja no carrega (*no es pot accedir al lloc*). Explica: **tanca els túnels en acabar** (seguretat).

### Pas 8 · Alternativa sense CPD: un servei que només escolta dins d'US1

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** finestra B (`ssh apuig@192.168.60.11`).

```bash
mkdir -p /tmp/web && echo "<h1>Servei intern d'US1</h1>" > /tmp/web/index.html
cd /tmp/web && python3 -m http.server 8000 --bind 127.0.0.1
```

<span class="etq etq-fa">Què fa</span> Engega un servidor web mínim que **només escolta a 127.0.0.1** d'US1: des del portàtil, `http://192.168.60.11:8000` no hi arriba.

Al portàtil, finestra A:

```bash
ssh -N -L 8000:127.0.0.1:8000 apuig@192.168.60.11
```

Navegador: `http://127.0.0.1:8000`.

<span class="etq etq-veure">Què has de veure</span> *Servei intern d'US1*. I, per contrast, `http://192.168.60.11:8000` no carrega. Explica el `127.0.0.1` del destí: **vist des d'US1**, és ella mateixa.

Atura-ho tot amb Ctrl + C a les dues finestres.

### Pas 9 · El mateix amb PuTTY (eina gràfica, Windows)

<span class="etq etq-maquina">Màquina</span> Portàtil Windows. **Eina:** PuTTY (si no hi és, `winget install PuTTY.PuTTY`).

1. **Connection → SSH → Auth → Credentials:** *Private key file* → la clau en format PuTTY (`.ppk`). Si només tens la d'OpenSSH: obre **PuTTYgen** → *Load* → `id_ed25519` → *Save private key* → `apuig.ppk`.
2. **Connection → SSH → Tunnels:** *Source port* `4444`, *Destination* `<IP_PROXMOX>:8006`, **Local** → **Add**. A la llista surt `L4444 <IP_PROXMOX>:8006`.
3. **Session:** *Host Name* `apuig@192.168.60.11`, port 22 → *Saved Sessions*: `tunel-proxmox` → **Save** → **Open**.

<span class="etq etq-veure">Què has de veure</span> Una finestra de terminal d'US1 i, al navegador, `https://127.0.0.1:4444` torna a funcionar.

### Pas 10 · Altres túnels (pissarra)

| Ordre | Què fa |
|---|---|
| `vagrant ssh us1 -- -N -L 4444:<IP_PROXMOX>:8006` | El mateix túnel amb la clau de Vagrant |
| `ssh -N -L 4444:127.0.0.1:8006 apuig@<IP_PROXMOX>` | El pont és el mateix Proxmox (si hi tens SSH) |
| `ssh -N -R 9000:127.0.0.1:80 apuig@us1` | Túnel **invers**: obre el 9000 a US1 cap al port 80 del teu equip |
| `ssh -N -D 1080 apuig@us1` | Proxy SOCKS: el navegador «surt» des d'US1 |

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. Des d'US1, `curl -k ... https://<IP_PROXMOX>:8006` torna `200` → si no, pas 2 (o fes el pas 8).
2. `netstat`/`ss` al portàtil mostra el 4444 escoltant → si no, pas 3.
3. `https://127.0.0.1:4444` mostra Proxmox → si no, passos 3–5.
4. A US1, `ss -tnp | grep 8006` mostra la connexió de `sshd` → pas 6.
5. Tots els túnels tancats en acabar → passos 7 i 8.
