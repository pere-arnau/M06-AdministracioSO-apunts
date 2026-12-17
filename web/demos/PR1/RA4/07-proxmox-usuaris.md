# Demo 7 · Proxmox: usuaris per persona, grup d'administradors amb profe, ACL i consoles web

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** f.2 · f.1 · c.1 · e.1 · a.1 (BMC)  
    :lucide-clock-3: **Durada aproximada:** 45–60 min  
    :lucide-calendar: **Sessió 5 · CPD**


!!! warning "Avís"
    Les ordres d'aquesta demo s'han contrastat amb la documentació oficial, però **no s'han provat al laboratori**. Fes-la sencera una vegada abans de la classe, amb el teu portàtil, i apunta qualsevol diferència. Les demos són perquè les facis davant de la classe i, després, l'alumnat les repeteixi amb les seves màquines.

## Valors d'aquesta demo

| Element | Valor de la demo | Comentari |
|---|---|---|
| Node Proxmox | `https://<IP_PROXMOX>:8006` (p. ex. `192.168.150.100`) | El node del grup o el del professor |
| Administrador inicial | `root@pam` | Només per crear el que segueix; després, per a emergències |
| Grup d'administradors | `admins` | El que demana l'esquema |
| Usuaris | `apuig@pve`, `bsoler@pve` (un per membre) i `profe@pve` (contrasenya `profe`) | Realm **pve** (*Proxmox VE authentication server*) |
| Usuari de prova de mínim privilegi | `convidat@pve` | Es crea al pas 7 i s'esborra al final |
| BMC del Supermicro (opcional) | `https://<IP_IPMI>` · usuari `<USUARI_BMC>` | Xarxa de gestió |

<span class="etq etq-seguretat">Seguretat</span> Cap pas d'aquesta demo atura ni esborra VM. Si el node és compartit, avisa el grup: veuran els usuaris nous. La contrasenya `profe` és feble i només es fa servir perquè ho demana l'esquema per a la correcció.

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

Fer el que demana l'esquema per a cada Proxmox: **un usuari per persona** i **un grup amb permisos d'administrador amb l'usuari `profe`/`profe`**. Primer amb la **interfície web**, després amb **ordres** (`pveum`). S'explica el model de permisos (realm, usuari, grup, rol, ACL) i el **mínim privilegi** amb un usuari de només lectura. Al final, les consoles web (noVNC, Shell) i, si n'hi ha, el BMC.

## Què necessites

- Accés a la web del Proxmox del grup amb `root@pam`.
- Un segon navegador o una **finestra privada** per entrar amb els usuaris nous sense tancar la sessió de root.

### Pas 1 · El model de permisos (pissarra)

<span class="etq etq-maquina">Màquina</span> Pissarra.

```text
PERMÍS (ACL) =  QUI (usuari o GRUP)  +  ROL (conjunt de privilegis)  +  ON (camí)
                admins                  Administrator                  /   (tot)
USUARI = nom@realm   ·  pam = usuari Linux del node   ·  pve = usuari propi de Proxmox
```

Pregunta: *per què posem el permís al grup i no a cada usuari?* (quan arriba un company nou, només l'afegeixes al grup).

### Pas 2 · Crear el grup (web)

<span class="etq etq-maquina">Màquina</span> Navegador del portàtil → `https://<IP_PROXMOX>:8006` amb `root@pam`. **Eina:** web de Proxmox.

*Centre de dades* (Datacenter) → *Permisos* → **Grups** → **Crea** → ID: `admins`, Comentari: `Administradors del grup 0` → **Crea**.

<span class="etq etq-veure">Què has de veure</span> `admins` a la llista de grups.

Si la interfície és en anglès: *Datacenter → Permissions → Groups → Create*. L'idioma es canvia a la pantalla d'inici de sessió.

### Pas 3 · Crear un usuari (web)

<span class="etq etq-maquina">Màquina</span> Web de Proxmox. **Eina:** *Centre de dades → Permisos → **Usuaris** → **Afegeix***.

| Camp | Valor |
|---|---|
| Nom d'usuari | `apuig` |
| Realm | **Proxmox VE authentication server** |
| Grup | `admins` |
| Contrasenya / Confirma | una de laboratori |
| Nom / Cognom | `Anna` / `Puig` |

→ **Afegeix**.

<span class="etq etq-veure">Què has de veure</span> `apuig@pve` a la llista, amb el grup `admins`.

### Pas 4 · La resta d'usuaris, amb ordres

<span class="etq etq-maquina">Màquina</span> Web de Proxmox → selecciona el **node** → **>_ Shell**. **Eina:** shell del node (com a root).

```bash
pveum user add bsoler@pve --groups admins --firstname Bernat --lastname Soler --password
pveum user add profe@pve --groups admins --comment "Professorat" --password
```

<span class="etq etq-fa">Què fa</span> Crea `bsoler@pve` i `profe@pve` dins del grup `admins`. `--password` sense valor **demana la contrasenya pel teclat** (dues vegades) i no queda a l'historial. Per a `profe`, escriu `profe`.

<span class="etq etq-veure">Què has de veure</span> Cap missatge d'error (Proxmox no diu res quan va bé).

<span class="etq etq-falla">Si no surt</span> `unknown option 'groups'` → versió antiga: fes servir la forma curta `-group admins`. `password is too short` → Proxmox demana com a mínim 5 caràcters (`profe` en té 5).

### Pas 5 · El permís al grup (ACL)

<span class="etq etq-maquina">Màquina</span> Web de Proxmox. **Eina:** *Centre de dades → **Permisos** → **Afegeix** → **Permís de grup***.

| Camp | Valor |
|---|---|
| Camí | `/` |
| Grup | `admins` |
| Rol | **Administrator** |
| Propaga | marcat |

→ **Afegeix**.

El mateix amb ordres (no cal si ja ho has fet a la web):

```bash
pveum acl modify / --groups admins --roles Administrator
```

### Pas 6 · Comprovar-ho amb ordres

<span class="etq etq-maquina">Màquina</span> Shell del node. **Eina:** terminal.

```bash
pveum user list
pveum group list
pveum acl list
pveum user permissions apuig@pve --path /
```

<span class="etq etq-fa">Què fa</span> Llista usuaris, grups i permisos, i mostra els privilegis **efectius** d'`apuig` a `/`.

<span class="etq etq-veure">Què has de veure</span> `apuig@pve`, `bsoler@pve` i `profe@pve` amb `admins`; el grup amb els tres usuaris; la línia `/ | @admins | Administrator | 1` (propagat); i una llista llarga de privilegis (`Sys.PowerMgmt`, `VM.Allocate`, ...).

### Pas 7 · Mínim privilegi: un usuari només de lectura

<span class="etq etq-maquina">Màquina</span> Shell del node. **Eina:** terminal.

```bash
pveum user add convidat@pve --comment "Prova de minim privilegi" --password
pveum acl modify / --users convidat@pve --roles PVEAuditor
```

<span class="etq etq-fa">Què fa</span> Crea un usuari amb el rol **PVEAuditor** (només veure).

Entra a la **finestra privada** com a `convidat` (realm *Proxmox VE authentication server*), selecciona una VM i prova d'aturar-la.

<span class="etq etq-veure">Què has de veure</span> Ho veu tot, però els botons d'acció (*Inicia*, *Atura*, *Consola*...) estan **desactivats** o donen *Permission check failed*. Explica: **cada compte, el mínim que necessita** (f.1).

Tanca la sessió de `convidat` i esborra'l:

```bash
pveum user delete convidat@pve
```

### Pas 8 · Entrar com a membre del grup i com a profe

<span class="etq etq-maquina">Màquina</span> Finestra privada. **Eina:** web de Proxmox.

Entra com a `apuig` (realm **Proxmox VE authentication server**). Obre la **Consola** (noVNC) d'una VM i el **>_ Shell** del node. Tanca la sessió i entra com a `profe` / `profe`.

<span class="etq etq-veure">Què has de veure</span> A dalt a la dreta, `apuig@pve` (i després `profe@pve`); la consola de la VM i la shell funcionen: tenen el rol Administrator. **Captura per a f.2.**

<span class="etq etq-falla">Si no surt</span> *Login failed* → has deixat el realm a *Linux PAM standard authentication*: tria *Proxmox VE authentication server*.

### Pas 9 · Qui ha entrat i què ha fet (e.1)

<span class="etq etq-maquina">Màquina</span> Web (sessió de root) i Shell del node. **Eina:** web i terminal.

A la web, panell inferior → **Tasques**: la columna *Usuari* diu qui ha fet cada acció. Al Shell:

```bash
journalctl -u pvedaemon -u pveproxy --since "-1 hour" --no-pager | grep -i "auth" | tail -n 10
```

<span class="etq etq-veure">Què has de veure</span> Línies `successful auth for user 'apuig@pve'`, `'profe@pve'` i, si n'hi ha, `authentication failure` (el realm equivocat del pas 8).

### Pas 10 · Dos factors i BMC (opcional)

<span class="etq etq-maquina">Màquina</span> Web de Proxmox i navegador.

- **2FA:** *Centre de dades → Permisos → **Dos factors** → Afegeix → TOTP* per a `apuig@pve`, i escaneja el QR amb una app d'autenticació. Recomanació, no requisit (no ho facis amb `profe`).
- **BMC del Supermicro:** `https://<IP_IPMI>` → *Remote Control → iKVM/HTML5*: la pantalla del servidor encara que el Proxmox estigui aturat (fora de banda). Per ordres, des d'UD1: `ipmitool -I lanplus -H <IP_IPMI> -U <USUARI_BMC> -a chassis power status` (`-a` demana la contrasenya). **No** facis cap `power off`.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. El grup `admins` existeix → si no, pas 2.
2. `pveum user list` mostra `apuig@pve`, `bsoler@pve` i `profe@pve` amb `admins` → si no, passos 3–4.
3. `pveum acl list` mostra `/ @admins Administrator` → si no, pas 5.
4. `apuig` i `profe` entren i obren una consola → si no, pas 8 (realm).
5. `convidat@pve` esborrat → pas 7.
