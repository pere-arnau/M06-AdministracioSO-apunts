# Demo 6 · Administradors del domini i dues sessions remotes simultànies al DC (MSTSC i Remmina)

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** f.3 · f.4 · RA1 e.3 (aquest curs, la mateixa evidència) · e.1 · g.1  
    :lucide-clock-3: **Durada aproximada:** 45–60 min  
    :lucide-calendar: **Sessió 4 · Windows**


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

Fer **una sola vegada** l'evidència que aquest curs serveix per a la **RA1 e.3** i per a la **RA4 f.3 i f.4**: un usuari de domini **per membre** a *Administradors del domini* i **dues sessions d'Escriptori remot simultànies** de **comptes diferents** al DC, una des de **Windows (MSTSC)** i l'altra des de **Linux (Remmina)**, mantingudes uns minuts i documentades.

## Què necessites

- WS1-DEMO amb l'Escriptori remot i NLA activats (demo 4, passos 2–3).
- WC1-DEMO i UD1-DEMO al domini, amb WS1-DEMO com a DNS.

### Pas 1 · Un usuari per membre a Administradors del domini

<span class="etq etq-maquina">Màquina</span> WS1-DEMO (o WC1 amb RSAT). **Eina:** PowerShell com a administrador.

```powershell
Get-ADUser -Filter "SamAccountName -eq 'apuig' -or SamAccountName -eq 'bsoler'" | Select-Object SamAccountName, Enabled
```

Si en falta algun (si no, salta al bloc següent):

```powershell
New-ADUser -Name "Bernat Soler" -SamAccountName bsoler -UserPrincipalName bsoler@demo.xxx.yyy `
  -AccountPassword (Read-Host -AsSecureString "Contrasenya") -Enabled $true
```

Afegeix-los al grup:

```powershell
$admins = Get-ADGroup -Identity "$((Get-ADDomain).DomainSID)-512"
$admins.Name
Add-ADGroupMember -Identity $admins -Members apuig, bsoler
Get-ADGroupMember -Identity $admins | Select-Object SamAccountName
```

<span class="etq etq-fa">Què fa</span> Busca el grup *Administradors del domini* pel seu **SID** (acaba en **-512** en tots els dominis), perquè el nom canvia amb l'idioma; hi afegeix els dos usuaris i en llista els membres.

<span class="etq etq-veure">Què has de veure</span> El nom del grup (`Domain Admins`, `Admins. del dominio`...) i, a la llista, `Administrador`, `apuig` i `bsoler`.

<span class="etq etq-grafic">Alternativa gràfica</span> `dsa.msc` → *Users* → doble clic a *Administradors del domini* → *Membres → Afegeix* → `apuig; bsoler` → *Comprova els noms* → *D'acord*.

### Pas 2 · Comprovar la configuració de l'Escriptori remot

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
(Get-ItemProperty "HKLM:\System\CurrentControlSet\Control\Terminal Server").fDenyTSConnections
(Get-ItemProperty "HKLM:\System\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp").UserAuthentication
Get-NetFirewallRule -Name RemoteDesktop-UserMode-In-* | Select-Object Name, Enabled
```

<span class="etq etq-veure">Què has de veure</span> `0` (RDP permès), `1` (NLA) i les dues regles `True`. Si no, fes el pas 2 de la demo 4.

Explica el **límit**: sense el rol *Remote Desktop Session Host*, Windows Server admet **dues sessions remotes d'administració** alhora. Per a més, rol RDS i llicències (no es demana).

### Pas 3 · Primera sessió: WC1 amb MSTSC

<span class="etq etq-maquina">Màquina</span> WC1-DEMO. **Eina:** Connexió a Escriptori remot (Win + R → `mstsc`).

1. *Ordinador:* `ws1-demo.demo.xxx.yyy` → **Més opcions** → *Usuari:* `DEMO\apuig` → **Connecta**.
2. Contrasenya d'`apuig` → accepta el certificat si pregunta (*No tornis a preguntar...*).
3. Dins de la sessió de WS1, obre PowerShell i escriu `whoami; Get-Date`.

<span class="etq etq-veure">Què has de veure</span> L'escriptori de WS1-DEMO; `demo\apuig` i l'hora.

**No la tanquis.**

### Pas 4 · Segona sessió: UD1 amb Remmina

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal i Remmina.

```bash
sudo apt install -y remmina remmina-plugin-rdp
```

Obre **Remmina** (Activitats → *Remmina*) → botó **+** (perfil nou):

| Camp | Valor |
|---|---|
| Nom | `WS1-DEMO` |
| Protocol | **RDP - Remote Desktop Protocol** |
| Servidor | `ws1-demo.demo.xxx.yyy` |
| Nom d'usuari | `bsoler` |
| Domini | `DEMO` |
| Avançat → Protocol de seguretat | **NLA** |

**Desa i connecta** → accepta el certificat (comprova'n l'empremta) → contrasenya de `bsoler`. Dins, PowerShell: `whoami; Get-Date`.

<span class="etq etq-veure">Què has de veure</span> L'escriptori de WS1-DEMO a UD1 amb `demo\bsoler` i l'hora.

Alternativa per ordre: `remmina -c rdp://bsoler@ws1-demo.demo.xxx.yyy` (demana el domini a la pantalla de credencials).

<span class="etq etq-falla">Si no surt</span> *No es pot connectar al servidor RDP* → falta `remmina-plugin-rdp` o el DNS d'UD1 no és WS1-DEMO (`resolvectl status`); error d'autenticació → posa el domini `DEMO` al camp *Domini*, no al nom d'usuari.

### Pas 5 · Les dues sessions alhora

<span class="etq etq-maquina">Màquina</span> Qualsevol de les dues sessions a WS1 (o la consola de VirtualBox de WS1-DEMO). **Eina:** PowerShell.

```powershell
qwinsta
query user
```

<span class="etq etq-fa">Què fa</span> Llista les sessions del servidor amb l'usuari, l'ID, l'estat i l'hora d'inici.

<span class="etq etq-veure">Què has de veure</span> **dues** línies `rdp-tcp#N` en estat **Active**, una d'`apuig` i una de `bsoler` (i, si hi ha algú a la consola, `console`).

**Captura les dues finestres (WC1 i UD1) i aquesta sortida, amb l'hora visible.** És l'evidència de f.3 i f.4 (i de la RA1 e.3).

### Pas 6 · Mantenir-les: treballar i tornar a comprovar

<span class="etq etq-maquina">Màquina</span> Les dues sessions. **Eina:** `dsa.msc` a cada sessió.

Cada sessió fa una acció: `apuig` obre `dsa.msc` i mira *Users*; `bsoler` obre el *Gestor de DNS*. Espera **5 minuts** (explica mentrestant la teoria) i torna a fer `query user`.

<span class="etq etq-veure">Què has de veure</span> Les dues sessions continuen **Active**, amb el temps d'inactivitat (`IDLE TIME`) baix. Això és el «manteniment» que demana f.4.

### Pas 7 · Una tercera sessió

<span class="etq etq-maquina">Màquina</span> El portàtil (Windows) o un altre equip. **Eina:** `mstsc`.

Connecta a `ws1-demo.demo.xxx.yyy` (per la Host-Only) amb `DEMO\Administrador`.

<span class="etq etq-veure">Què has de veure</span> Un avís que **hi ha massa usuaris connectats** i la llista per triar-ne un a desconnectar. **Cancel·la**. Fes-ne la captura: demostra el límit de dues sessions.

### Pas 8 · Des d'on ve cada sessió

<span class="etq etq-maquina">Màquina</span> Consola de WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4624} -MaxEvents 80 |
  Where-Object { $_.Properties[8].Value -eq 10 } |
  Select-Object TimeCreated, @{n='Usuari';e={$_.Properties[5].Value}}, @{n='Origen';e={$_.Properties[18].Value}} -First 4
```

<span class="etq etq-fa">Què fa</span> Filtra els inicis de sessió correctes (4624) de tipus **10** (*RemoteInteractive*, Escriptori remot) i en mostra l'hora, l'usuari i l'adreça d'origen.

<span class="etq etq-veure">Què has de veure</span> `apuig` des de `192.168.60.20` (WC1) i `bsoler` des de `192.168.60.30` (UD1), amb les hores dels passos 3 i 4.

### Pas 9 · Gestionar les sessions (e.1)

<span class="etq etq-maquina">Màquina</span> Consola de WS1-DEMO. **Eina:** PowerShell com a administrador i Gestor de tasques.

```powershell
msg bsoler "Tanco la teva sessió en 1 minut (demo RA4)"
qwinsta
logoff <ID_de_bsoler>
```

<span class="etq etq-fa">Què fa</span> Envia un missatge a la sessió de `bsoler`, mostra l'ID de cada sessió i tanca la de `bsoler` (posa el número de la columna ID).

<span class="etq etq-veure">Què has de veure</span> A UD1, el missatge i després Remmina es tanca. `qwinsta` ja només mostra `apuig`.

Gràfic: *Gestor de tasques → Usuaris* → botó dret a un usuari → *Desconnecta* (la sessió continua oberta al servidor) o *Tanca la sessió* (la tanca). Explica la diferència.

Tanca també la sessió d'`apuig` (*Inici → Tanca la sessió*).

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. `Get-ADGroupMember` del grup -512 inclou `apuig` i `bsoler` → si no, pas 1.
2. RDP permès, NLA i regles de tallafoc actives → si no, pas 2 (o demo 4).
3. Sessió d'`apuig` des de WC1 oberta → si no, pas 3.
4. Sessió de `bsoler` des d'UD1 oberta → si no, pas 4.
5. `qwinsta` mostra dues `rdp-tcp` Active → passos 5 i 6.
6. Els 4624 de tipus 10 mostren `.20` i `.30` → pas 8.
