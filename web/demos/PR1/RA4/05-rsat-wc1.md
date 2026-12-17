# Demo 5 · RSAT a Windows 11: instal·lar-les amb PowerShell i administrar WS1 des de WC1

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** d.2 · c.1 · g.1 (prova homogènia)  
    :lucide-clock-3: **Durada aproximada:** 45–60 min (la instal·lació triga)  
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

Instal·lar a **WC1-DEMO** les eines **RSAT** amb PowerShell (com diu l'esquema: *rsat powershell*), connectar-les a **WS1-DEMO** i demostrar que **el que canvies des de WC1 passa a WS1**. Això és el que puntua a d.2: no n'hi ha prou que estiguin instal·lades.

## Què necessites

- WC1-DEMO **al domini** i amb **Internet** (les RSAT es baixen de Windows Update), amb la sessió iniciada com a `DEMO\apuig`.
- WS1-DEMO engegat.
- **Comença la instal·lació (pas 3) abans d'explicar**: pot trigar 5–15 minuts.

### Pas 1 · WC1 és al domini i troba el DC

<span class="etq etq-maquina">Màquina</span> WC1-DEMO. **Eina:** PowerShell (no cal administrador).

```powershell
whoami
(Get-CimInstance Win32_ComputerSystem).Domain
nltest /dsgetdc:demo.xxx.yyy
Get-DnsClientServerAddress -AddressFamily IPv4 | Where-Object ServerAddresses
```

<span class="etq etq-fa">Què fa</span> Mostra l'usuari actual, el domini de l'equip, quin DC troba i quin DNS fa servir cada targeta.

<span class="etq etq-veure">Què has de veure</span> `demo\apuig`, `demo.xxx.yyy`, `DC: \\WS1-DEMO.demo.xxx.yyy` i, a la targeta Host-Only, `192.168.60.10`.

<span class="etq etq-falla">Si no surt</span> `whoami` diu `wc1-demo\...` → has entrat amb un compte **local**: tanca la sessió i entra com a `DEMO\apuig`.

### Pas 2 · Quines RSAT hi ha

<span class="etq etq-maquina">Màquina</span> WC1-DEMO. **Eina:** PowerShell **com a administrador**.

```powershell
Get-WindowsCapability -Online -Name "Rsat*" | Select-Object Name, State | Format-Table -AutoSize
```

<span class="etq etq-veure">Què has de veure</span> Una llista de ~20 capacitats `Rsat.<nom>~~~~0.0.1.0`, totes `NotPresent`. Copia els noms exactes d'aquí si els del pas 3 no coincideixen.

### Pas 3 · Instal·lar les que calen

<span class="etq etq-maquina">Màquina</span> WC1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
Add-WindowsCapability -Online -Name "Rsat.ActiveDirectory.DS-LDS.Tools~~~~0.0.1.0"
Add-WindowsCapability -Online -Name "Rsat.Dns.Tools~~~~0.0.1.0"
Add-WindowsCapability -Online -Name "Rsat.GroupPolicy.Management.Tools~~~~0.0.1.0"
Add-WindowsCapability -Online -Name "Rsat.ServerManager.Tools~~~~0.0.1.0"
```

<span class="etq etq-fa">Què fa</span> Instal·la les consoles i els mòduls de PowerShell de l'AD, el DNS, les directives de grup i el Server Manager.

<span class="etq etq-veure">Què has de veure</span> Després de cada ordre (triga), `Online : True` i `RestartNeeded : False`.

<span class="etq etq-grafic">Alternativa gràfica</span> *Configuració → Sistema → Característiques opcionals → Visualitza les característiques* → cerca **RSAT** → marca *Eines dels Serveis de domini d'Active Directory...*, *Eines del servidor DNS*, *Eines d'administració de directives de grup*, *Administrador del servidor* → *Següent* → *Instal·la*.

<span class="etq etq-falla">Si no surt</span> Error `0x800f0954` → WC1 no arriba a Windows Update (o una política l'envia a un WSUS): comprova Internet i torna-hi.

### Pas 4 · Comprovar la instal·lació

<span class="etq etq-maquina">Màquina</span> WC1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
Get-WindowsCapability -Online -Name "Rsat*" | Where-Object State -eq Installed | Select-Object Name
Get-Module -ListAvailable ActiveDirectory, DnsServer, GroupPolicy | Select-Object Name, Version
```

<span class="etq etq-veure">Què has de veure</span> Les quatre capacitats `Installed` i els tres mòduls de PowerShell.

### Pas 5 · Crear un usuari a l'AD des de WC1 (gràfic)

<span class="etq etq-maquina">Màquina</span> WC1-DEMO. **Eina:** Usuaris i equips de l'Active Directory (Win + R → `dsa.msc`).

1. Comprova a dalt que diu **demo.xxx.yyy [WS1-DEMO.demo.xxx.yyy]**: és la consola de WC1 connectada al DC.
2. Botó dret a **Users** → *Nou → Usuari* → Nom: `Prova RSAT`, inici de sessió: `prova.rsat` → contrasenya de laboratori → *Finalitza*.

<span class="etq etq-veure">Què has de veure</span> L'usuari `Prova RSAT` a la llista. Fes la captura amb el nom del DC visible.

### Pas 6 · Comprovar-ho al servidor

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell (o `dsa.msc` a WS1).

```powershell
Get-ADUser prova.rsat -Properties whenCreated | Select-Object SamAccountName, whenCreated
```

<span class="etq etq-veure">Què has de veure</span> L'usuari, amb l'hora de fa un moment. **El canvi fet a WC1 és al DC.**

### Pas 7 · El DNS de WS1 des de WC1

<span class="etq etq-maquina">Màquina</span> WC1-DEMO. **Eina:** Administrador de DNS (Win + R → `dnsmgmt.msc`) i PowerShell.

1. Si pregunta a quin servidor connectar: *L'equip següent:* `ws1-demo.demo.xxx.yyy`.
2. *Zones de cerca directa → demo.xxx.yyy* → botó dret → *Host nou (A o AAAA)* → nom `prova`, IP `192.168.60.99` → *Afegeix el host*.

```powershell
Get-DnsServerResourceRecord -ComputerName ws1-demo -ZoneName demo.xxx.yyy -Name prova
Resolve-DnsName prova.demo.xxx.yyy
```

<span class="etq etq-veure">Què has de veure</span> El registre `A 192.168.60.99` des de la consola, des del mòdul de PowerShell i resolt pel client.

### Pas 8 · Directives i Server Manager

<span class="etq etq-maquina">Màquina</span> WC1-DEMO. **Eina:** `gpmc.msc` i Server Manager.

1. `gpmc.msc` → *Bosc: demo.xxx.yyy → Dominis → demo.xxx.yyy → Objectes de directiva de grup*: les GPO de la RA1. Obre'n una per veure-la (no la canviïs).
2. *Server Manager* (Inici → *Administrador del servidor*) → *Gestiona → Afegeix servidors* → *Active Directory → Cerca ara* → **WS1-DEMO** → *D'acord*. A *Tots els servidors*, WS1-DEMO amb l'estat de l'AD DS i el DNS; botó dret → *Connexió a Escriptori remot*, *PowerShell de Windows*...

<span class="etq etq-veure">Què has de veure</span> WS1-DEMO a *Tots els servidors* amb *Capacitat de gestió: En línia*.

### Pas 9 · Netejar

<span class="etq etq-maquina">Màquina</span> WC1-DEMO. **Eina:** PowerShell.

```powershell
Remove-ADUser prova.rsat -Confirm:$false
Remove-DnsServerResourceRecord -ComputerName ws1-demo -ZoneName demo.xxx.yyy -Name prova -RRType A -Force
Get-ADUser -Filter "SamAccountName -eq 'prova.rsat'"
```

<span class="etq etq-veure">Què has de veure</span> La darrera ordre no torna res: l'usuari ja no hi és.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. `whoami` a WC1 → `demo\apuig` i `nltest` troba WS1-DEMO → si no, pas 1.
2. `Get-WindowsCapability ... Installed` → les quatre RSAT → si no, passos 3–4.
3. `Get-ADUser prova.rsat` a WS1 → existeix → si no, passos 5–6.
4. `Resolve-DnsName prova.demo.xxx.yyy` → 192.168.60.99 → si no, pas 7.
5. En acabar, l'usuari i el registre de prova esborrats → pas 9.
