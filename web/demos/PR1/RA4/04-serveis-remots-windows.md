# Demo 4 · WS1: Escriptori remot amb NLA, PowerShell Remoting i OpenSSH, provats des de WC1 i UD1

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** c.1 · d.1 · e.1 · base de g.1  
    :lucide-clock-3: **Durada aproximada:** 60–75 min  
    :lucide-calendar: **Sessió 3 · Windows**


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

Deixar a **WS1-DEMO** els tres serveis d'administració remota de Windows (Escriptori remot amb **NLA**, **PowerShell Remoting** i **OpenSSH Server**), comprovar que arrenquen sols i que el tallafoc els deixa passar, i **provar-los des d'un altre equip**: WC1 (Windows) i UD1 (Linux). Al final, les ordres i eines gràfiques per **gestionar-los**.

## Què necessites

- WS1-DEMO, WC1-DEMO i UD1-DEMO de les demos de la RA1 engegades (domini `demo.xxx.yyy`).
- El compte `DEMO\apuig` (administrador del domini; si no hi és, crea'l al pas 1 de la demo 6).

### Pas 1 · Estat inicial dels serveis a WS1

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
Get-Service TermService, WinRM, sshd | Select-Object Name, Status, StartType
(Get-ItemProperty "HKLM:\System\CurrentControlSet\Control\Terminal Server").fDenyTSConnections
Get-NetTCPConnection -State Listen -LocalPort 22, 3389, 5985 -ErrorAction SilentlyContinue | Select-Object LocalPort, OwningProcess
```

<span class="etq etq-fa">Què fa</span> Mostra l'estat dels tres serveis; si l'Escriptori remot està denegat (`1`) o permès (`0`); i quins dels tres ports escolten.

<span class="etq etq-veure">Què has de veure</span> `TermService Running`, `WinRM Running Automatic` (Windows Server el porta engegat), `sshd Stopped Manual` (instal·lat però aturat); `fDenyTSConnections` = `1` (RDP encara no permès) o `0` si ja el vas activar a la RA1; i el 5985 escoltant.

<span class="etq etq-falla">Si no surt</span> `Cannot find any service with service name 'sshd'` → el component no hi és: `Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0`.

### Pas 2 · Escriptori remot amb NLA

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** Server Manager (gràfic) **o** PowerShell.

**Gràfic:** *Server Manager → Servidor local →* clic a **Escriptori remot: Deshabilitat** → **Permet les connexions remotes a aquest equip** → deixa marcada **Permet les connexions només d'equips que executin Escriptori remot amb autenticació a nivell de xarxa (recomanat)** → *D'acord* (accepta l'avís del tallafoc).

**PowerShell** (el mateix):

```powershell
Set-ItemProperty "HKLM:\System\CurrentControlSet\Control\Terminal Server" -Name fDenyTSConnections -Value 0
Set-ItemProperty "HKLM:\System\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" -Name UserAuthentication -Value 1
Enable-NetFirewallRule -Name RemoteDesktop-UserMode-In-TCP, RemoteDesktop-UserMode-In-UDP
Get-NetFirewallRule -Name RemoteDesktop-UserMode-In-* | Select-Object Name, Enabled
```

<span class="etq etq-fa">Què fa</span> Permet l'Escriptori remot, exigeix **NLA** (`UserAuthentication = 1`) i activa les regles de tallafoc del 3389 TCP i UDP, cridades pel nom intern (que no canvia amb l'idioma).

<span class="etq etq-veure">Què has de veure</span> Les dues regles amb `Enabled True`. A *Server Manager*, *Escriptori remot: Habilitat* (prem F5 si no s'actualitza).

### Pas 3 · Provar l'RDP des de WC1

<span class="etq etq-maquina">Màquina</span> WC1-DEMO (sessió `DEMO\apuig`). **Eina:** PowerShell (no cal administrador) i Connexió a Escriptori remot.

```powershell
Test-NetConnection ws1-demo.demo.xxx.yyy -Port 3389
mstsc /v:ws1-demo.demo.xxx.yyy
```

<span class="etq etq-fa">Què fa</span> Comprova que el port 3389 de WS1 respon i obre el client d'Escriptori remot.

<span class="etq etq-veure">Què has de veure</span> `TcpTestSucceeded : True`. A `mstsc`, *Més opcions → Usuari:* `DEMO\apuig` → contrasenya → l'escriptori de WS1-DEMO en una finestra.

Tanca la sessió de WS1 des de dins (*Inici → usuari → Tanca la sessió*). Les sessions simultànies són a la demo 6.

<span class="etq etq-falla">Si no surt</span> `TcpTestSucceeded : False` → regles del pas 2 o perfil de xarxa; *Error d'autenticació* amb NLA → WC1 no és al domini o el rellotge de WC1 i WS1 difereix més de 5 minuts (Kerberos).

### Pas 4 · PowerShell Remoting des de WC1

<span class="etq etq-maquina">Màquina</span> WC1-DEMO. **Eina:** PowerShell.

```powershell
Test-WSMan ws1-demo.demo.xxx.yyy
Enter-PSSession -ComputerName ws1-demo.demo.xxx.yyy
```

El prompt canvia a `[ws1-demo.demo.xxx.yyy]: PS C:\Users\apuig\Documents>`. Dins de la sessió:

```powershell
hostname
Get-Service NTDS, DNS, TermService | Select-Object Name, Status
Exit-PSSession
```

I sense sessió interactiva:

```powershell
Invoke-Command -ComputerName ws1-demo.demo.xxx.yyy -ScriptBlock { Get-Process lsass, dns | Select-Object Name, Id, WS }
```

<span class="etq etq-fa">Què fa</span> `Test-WSMan` comprova que el servei WinRM respon; `Enter-PSSession` obre una **sessió interactiva** (orientada a sessió); `Invoke-Command` **executa un bloc i torna** (no orientat a sessió).

<span class="etq etq-veure">Què has de veure</span> A `Test-WSMan`, `ProductVendor : Microsoft Corporation`; a la sessió, `WS1-DEMO` i els tres serveis `Running`; a `Invoke-Command`, els processos amb la columna `PSComputerName` = ws1-demo.

<span class="etq etq-falla">Si no surt</span> `WinRM cannot complete the operation` → a WS1, `Enable-PSRemoting -Force`.

Explica: dins del domini el contingut va **xifrat amb Kerberos** encara que sigui pel port 5985 (HTTP).

### Pas 5 · OpenSSH Server a WS1

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
Set-Service sshd -StartupType Automatic
Start-Service sshd
Get-Service sshd | Select-Object Name, Status, StartType
Get-NetFirewallRule -Name OpenSSH-Server-In-TCP | Select-Object Name, Enabled
New-ItemProperty -Path "HKLM:\SOFTWARE\OpenSSH" -Name DefaultShell -Value "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -PropertyType String -Force
```

<span class="etq etq-fa">Què fa</span> Deixa el servidor SSH engegat i automàtic, comprova la regla del tallafoc (la crea el component) i fa que en entrar per SSH s'obri **PowerShell** en lloc de `cmd`.

<span class="etq etq-veure">Què has de veure</span> `sshd Running Automatic` i la regla `Enabled True`.

<span class="etq etq-grafic">Alternativa gràfica</span> *Server Manager → Servidor local → Accés SSH remot* → *Habilitat*.

<span class="etq etq-falla">Si no surt</span> Si la regla no existeix: `New-NetFirewallRule -Name OpenSSH-Server-In-TCP -DisplayName "OpenSSH Server (sshd)" -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22`.

### Pas 6 · Administrar WS1 per SSH des d'UD1 (Linux → Windows)

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal (Ctrl + Alt + T).

```bash
ssh -l apuig@demo.xxx.yyy ws1-demo.demo.xxx.yyy
```

Accepta l'empremta (`yes`) i escriu la contrasenya d'`apuig`. Ja dins (prompt `PS C:\Users\apuig>`):

```powershell
hostname
Get-Service TermService, WinRM, sshd | Select-Object Name, Status
exit
```

<span class="etq etq-fa">Què fa</span> Entra a WS1 des de Linux amb un compte del domini (en format UPN, `usuari@domini`) i administra serveis amb PowerShell.

<span class="etq etq-veure">Què has de veure</span> `WS1-DEMO` i els tres serveis `Running`. **És una prova heterogènia per a g.1** (lliure, escriptori → propietari, servidor).

<span class="etq etq-falla">Si no surt</span> `Permission denied` → prova el format `ssh 'demo\apuig'@ws1-demo.demo.xxx.yyy`; `Could not resolve hostname` → el DNS d'UD1 ha de ser WS1-DEMO (`resolvectl status`).

### Pas 7 · Gestionar els serveis (e.1): sessions, registres i ports

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador i eines gràfiques.

Des de WC1, torna a obrir `mstsc` cap a WS1 (`DEMO\apuig`) i **deixa-la oberta**. A la consola de WS1-DEMO:

```powershell
qwinsta
Get-NetTCPConnection -State Established -LocalPort 3389, 22, 5985 -ErrorAction SilentlyContinue | Select-Object LocalPort, RemoteAddress
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4624} -MaxEvents 30 |
  Where-Object { $_.Properties[8].Value -in 3,10 } |
  Select-Object TimeCreated, @{n='Tipus';e={$_.Properties[8].Value}}, @{n='Usuari';e={$_.Properties[5].Value}}, @{n='Origen';e={$_.Properties[18].Value}} -First 8
```

<span class="etq etq-fa">Què fa</span> `qwinsta` llista les sessions; `Get-NetTCPConnection` mostra des d'on hi ha connexions als ports d'administració; `Get-WinEvent` llegeix el registre de seguretat: inicis correctes (4624) de tipus **10** (Escriptori remot) i **3** (xarxa: WinRM, SSH, RSAT), amb l'usuari i l'adreça d'origen.

<span class="etq etq-veure">Què has de veure</span> Una sessió `rdp-tcp#N  apuig  Active`; una connexió al 3389 des de `192.168.60.20` (WC1); esdeveniments d'`apuig` des de `.20` i `.30`.

Ara, el mateix amb les **eines gràfiques**:

1. **Gestor de tasques → Usuaris**: la sessió d'`apuig`; botó dret → *Envia un missatge* i, després, *Tanca la sessió*.
2. `services.msc`: *Serveis d'Escriptori remot*, *Administració remota de Windows (WS-Management)* i *OpenSSH SSH Server*: tipus d'inici **Automàtic**.
3. `eventvwr.msc` → *Registres de Windows → Seguretat* → *Filtra el registre actual* → `4624`.

<span class="etq etq-veure">Què has de veure</span> A WC1, el missatge i després *La sessió remota s'ha tancat*.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. A WS1, `fDenyTSConnections` = 0 i les regles RemoteDesktop amb `Enabled True` → si no, pas 2.
2. Des de WC1, `Test-NetConnection ws1-demo... -Port 3389` → True → si no, passos 2–3.
3. Des de WC1, `Enter-PSSession` funciona → si no, pas 4.
4. A WS1, `Get-Service sshd` → Running Automatic → si no, pas 5.
5. Des d'UD1, `ssh -l apuig@demo.xxx.yyy ws1-demo.demo.xxx.yyy` entra → si no, pas 6.
6. Saps llistar i tancar sessions i trobar els 4624 → pas 7.
