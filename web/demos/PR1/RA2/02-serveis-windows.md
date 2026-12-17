# Demo 2 · Serveis i processos a Windows Server

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** d.1 · g.1  
    :lucide-clock-3: **Durada aproximada:** 35–45 min  
    :lucide-calendar: **Sessió 1 · Processos**


!!! warning "Avís"
    Les ordres d'aquesta demo s'han contrastat amb la documentació oficial, però **no s'han provat al laboratori**. Fes-la sencera una vegada abans de la classe, amb el teu portàtil, i apunta qualsevol diferència.

## Valors d'aquesta demo

Substitueix-los pels del teu laboratori abans de començar. Al text, el que has de canviar va entre `< >` o porta una **X**.

| Element | Valor de la demo | Comentari |
|---|---|---|
| Número de grup (X) | `0` per al laboratori del professor | La Host-Only és **192.168.6X.0** segons l'esquema; aquí, 192.168.60.0 |
| Màscara Host-Only | `/24` (255.255.255.0) | L'esquema admet de /22 a /25; /24 és vàlida per a qualsevol grup |
| Portàtil (adaptador Host-Only) | `192.168.6X.1` | VirtualBox se la posa quan crea la xarxa: **no la facis servir per a cap VM** |
| WS1-DEMO | `192.168.6X.10` | Windows Server 2025 (de les demos de la RA1) |
| US1-DEMO | `192.168.6X.11` | IP fixa: és el DHCP, el DNS i la passarel·la |
| US2-DEMO · US3-DEMO · US4-DEMO | `192.168.6X.12` · `.13` · `.14` | Per reserva al DHCP d'US1 |
| MAC d'US2 · US3 · US4 | `08:00:27:00:00:12` · `:13` · `:14` | Al Vagrantfile s'escriuen sense dos punts: `080027000012` |
| UD1-DEMO · UD2-DEMO | `192.168.6X.30` · `192.168.6X.40` | Per reserva al DHCP d'US1 |
| Xarxa interna | `192.168.15X.0/24` · nom `pr1-interna-X` | Aquí, 192.168.150.0/24 |
| Zona DNS d'US1 | `xxx.yyy` *[FICTÍCIA]* | El domini propi de cada alumne (diferent per a cada membre del grup, p. ex. amb les inicials). A la demo, la mateixa zona pare de les demos de la RA1 |
| Domini de WS1 | `demo.xxx.yyy` *[FICTÍCIA]* | Delegat des d'US1 (RA1) |
| Carpeta del projecte Vagrant | `pr1-demo` | Al portàtil del professor |
| Box | `pr1/ubuntu-server` · `<URL_BOX_INSTITUT>` | Ubuntu Server (p. ex. 22.04), penjada al servidor en línia de l'institut. Vegeu la demo 3 |

!!! note "Igual que a les demos de la RA1 (v1.3)"
    US1-DEMO és la **.11**, perquè la .1 la pren el portàtil quan VirtualBox crea la xarxa Host-Only. Si vas fer la RA1 amb una versió anterior de les demos (US1 a la .1), canvia l'adreça d'US1 al reenviador de WS1-DEMO: `Set-DnsServerForwarder -IPAddress 192.168.6X.11`.

<span class="etq etq-seguretat">Seguretat del laboratori</span> Tot es fa amb màquines de laboratori en xarxes Host-Only, internes o privades. Mai engeguis un DHCP en una xarxa connectada a la de l'aula (Bridge) sense comprovar abans la interfície.

## Com obrir les eines

- **Terminal del portàtil (on hi ha Vagrant):** a Windows, botó dret a Inici → *Terminal* o *Windows PowerShell* (no cal administrador). A Linux o macOS, l'aplicació *Terminal*. Totes les ordres `vagrant` s'han d'executar **dins de la carpeta del projecte** (`cd pr1-demo`).
- **Terminal d'una VM de Vagrant:** des del terminal del portàtil, dins de la carpeta del projecte, `vagrant ssh us1` (o us2, us3, us4). El prompt canvia a `vagrant@us1:~$`. Per sortir, `exit`. Les ordres amb `sudo` no demanen contrasenya.
- **Editor de text dins d'una VM:** `sudo nano <fitxer>`. Per desar: Ctrl + O i Enter. Per sortir: Ctrl + X.
- **Editor de text al portàtil:** el Bloc de notes, VS Code o el que facis servir. El Vagrantfile no té extensió.
- **PowerShell com a administrador (Windows Server):** botó dret a Inici → *Terminal (administrador)*. El títol de la finestra ha de dir *Administrador*.
- **Terminal d'Ubuntu Desktop:** Ctrl + Alt + T.
- **VirtualBox:** l'aplicació *Oracle VirtualBox* del portàtil. Hi veuràs les VM que crea Vagrant (amb el nom que posa `vb.name`).

## Objectiu

Fer a Windows el mateix que a la demo 1 a Linux: trobar el **procés** que hi ha darrere de cada servei de WS1, el **tipus d'inici**, les **dependències**, la **prioritat** i la **seqüència d'arrencada**, i provar els serveis **des d'un client**. És exactament el que demanen d.1 i g.1.

## Què necessites

- WS1-DEMO de la RA1: controlador de domini `demo.xxx.yyy` amb DNS. Si hi tens el rol DHCP, millor (si no, el pas 6 es fa només amb DNS i AD).
- WC1-DEMO unit al domini (RA1), amb WS1-DEMO com a DNS.

## Passos

### Pas 1 · Inventari de serveis i tipus d'inici

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
Get-Service NTDS, DNS, DHCPServer, Netlogon, Kdc, W32Time, TermService |
  Format-Table Name, DisplayName, Status, StartType -AutoSize
```

<span class="etq etq-fa">Què fa</span> Mostra, per a cada servei (pel seu **nom curt**), el nom visible, l'estat (*Running*, *Stopped*) i el tipus d'inici (*Automatic*, *Manual*, *Disabled*).

<span class="etq etq-grafic">Alternativa gràfica</span> Windows + R → `services.msc`. Columnes *Nom*, *Estat*, *Tipus d'inici*. Doble clic al servei *Servidor DNS*: a la pestanya *General* hi ha el **nom del servei** (`DNS`) i el camí de l'executable.

<span class="etq etq-veure">Què has de veure</span> Tots en *Running* i *Automatic*. Si `DHCPServer` dona error, és que el rol DHCP no està instal·lat: continua sense.

### Pas 2 · Quin procés hi ha darrere de cada servei

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
Get-CimInstance Win32_Service -Filter "Name='DNS' OR Name='NTDS' OR Name='Kdc' OR Name='Netlogon' OR Name='DHCPServer'" |
  Format-Table Name, State, StartMode, ProcessId, PathName -AutoSize
```

Apunta el `ProcessId` del DNS = `<PID_DNS>` i el de NTDS = `<PID_NTDS>`.

```powershell
Get-Process -Id <PID_DNS> | Format-List Id, ProcessName, Path, StartTime, PriorityClass, @{n='Fils';e={$_.Threads.Count}}
Get-Process -Id <PID_NTDS> | Format-List Id, ProcessName, Path
Get-CimInstance Win32_Process -Filter "ProcessId=<PID_DNS>" | Format-List ProcessId, ParentProcessId, Name
Get-Process -Id (Get-CimInstance Win32_Process -Filter "ProcessId=<PID_DNS>").ParentProcessId
```

<span class="etq etq-fa">Què fa</span> 

- La primera ordre treu, de la llista de serveis del sistema (`Win32_Service`), el PID i l'executable de cada servei.
- `Get-Process -Id`: mostra el procés: nom, camí, hora d'inici, classe de prioritat i nombre de fils.
- `Win32_Process ... ParentProcessId`: el PID del **pare** del procés.
- L'última ordre mostra quin procés és aquest pare.

<span class="etq etq-veure">Què has de veure</span> El DNS té procés propi, **`dns.exe`**, amb molts fils. **NTDS, Kdc i Netlogon tenen el mateix PID**: són dins de **`lsass.exe`**. El pare de `dns.exe` és **`services.exe`** (el *Service Control Manager*). És l'equivalent del PPID 1 de Linux.

<span class="etq etq-grafic">Alternativa gràfica</span> *Gestor de tasques* (Ctrl + Maj + Esc) → *Més detalls* → pestanya **Serveis**: columna PID. Botó dret a *DNS* → **Vés als detalls**: et porta a `dns.exe` a la pestanya *Detalls*. Afegeix-hi la columna *Fils* (botó dret a les capçaleres → *Selecciona columnes*).

### Pas 3 · Dependències

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
Get-Service DNS -RequiredServices
Get-Service Netlogon -RequiredServices
Get-Service NTDS -DependentServices
```

<span class="etq etq-fa">Què fa</span> `-RequiredServices` diu de quins serveis depèn; `-DependentServices`, quins depenen d'aquest.

<span class="etq etq-grafic">Alternativa gràfica</span> `services.msc` → doble clic al servei → pestanya **Dependències**.

<span class="etq etq-veure">Què has de veure</span> Les dependències **declarades** (per exemple, Netlogon depèn de LanmanWorkstation). Explica que hi ha dependències que **no** surten aquí: l'AD necessita el DNS per funcionar, però no està declarat. Per això a l'i.2 cal un mapa fet per tu.

### Pas 4 · Aturar, engegar i fixar l'inici automàtic

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
Stop-Service DNS
Get-Service DNS
Set-Service DNS -StartupType Manual
Start-Service DNS
Get-Service DNS | Format-List Status, StartType
Get-CimInstance Win32_Service -Filter "Name='DNS'" | Select-Object ProcessId
Set-Service DNS -StartupType Automatic
```

<span class="etq etq-fa">Què fa</span> Atura el servei, el posa en *Manual*, el torna a engegar, mostra que ara té un **PID nou** i el torna a deixar en *Automatic*.

<span class="etq etq-veure">Què has de veure</span> Després de `Start-Service`, el PID ha canviat (és un procés nou). Explica: si l'haguessis deixat en *Manual*, després d'un reinici **no hi seria**. Igual que el `disable` de la demo 1.

<span class="etq etq-falla">Si no surt</span> Si `Stop-Service DNS` demana confirmació perquè té serveis dependents, afegeix `-Force` o respon *S*. Torna'l a engegar de seguida: sense DNS, el domini deixa de funcionar.

### Pas 5 · La seqüència d'arrencada

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
(Get-CimInstance Win32_OperatingSystem).LastBootUpTime
Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Service Control Manager'; Id=7036} -MaxEvents 60 |
  Where-Object Message -match 'DNS|Active Directory|Netlogon|Kerberos|DHCP' |
  Sort-Object TimeCreated | Format-Table TimeCreated, Message -Wrap
```

<span class="etq etq-fa">Què fa</span> La primera ordre diu quan va arrencar el servidor. La segona busca al registre *Sistema* els esdeveniments **7036** del *Service Control Manager* («el servei X ha entrat en estat d'execució») dels serveis que ens interessen i els ordena per hora.

<span class="etq etq-grafic">Alternativa gràfica</span> *Visor d'esdeveniments* (Windows + R → `eventvwr.msc`) → *Registres de Windows → Sistema* → *Filtra el registre actual* → *Orígens*: Service Control Manager, ID 7036.

<span class="etq etq-veure">Què has de veure</span> Les hores en què cada servei ha arrencat (i el pas 4, l'aturada i l'engegada del DNS). Si el servidor fa poc que ha arrencat, veuràs l'ordre de l'arrencada. És l'evidència de la lletra G per a WS1.

<span class="etq etq-falla">Si no surt</span> Si no surt cap línia, el registre és massa llarg: puja `-MaxEvents` a 300.

### Pas 6 · Provar els serveis des del client

<span class="etq etq-maquina">Màquina</span> WC1-DEMO, sessió amb un usuari del domini. **Eina:** PowerShell (no cal administrador).

```powershell
Resolve-DnsName ws1-demo.demo.xxx.yyy
Resolve-DnsName www.debian.org
nltest /dsgetdc:demo.xxx.yyy
ipconfig /all | Select-String "Servidor DHCP|DHCP Server|Servidors DNS|DNS Servers"
```

<span class="etq etq-fa">Què fa</span> Resol el nom del DC (DNS del domini), un nom d'Internet (reenviador cap a US1), localitza el DC del domini (AD) i mostra quin DHCP i quin DNS fa servir el client.

<span class="etq etq-veure">Què has de veure</span> La IP de WS1-DEMO, una IP pública per a `www.debian.org`, `DC: \\WS1-DEMO...` i, si WC1 té la IP per DHCP, el **servidor DHCP = 192.168.6X.10**. Insisteix: aquestes proves són les del g.1, i es fan **des del client**.

<span class="etq etq-falla">Si no surt</span> Si `www.debian.org` no resol, el reenviador de WS1-DEMO apunta a una adreça antiga d'US1 (a les demos de la RA1 anteriors a la v1.3 era la .1). A WS1-DEMO: `Set-DnsServerForwarder -IPAddress 192.168.6X.11`.

### Pas 7 · Prioritat a Windows (breu)

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** Gestor de tasques.

Pestanya *Detalls* → botó dret a `notepad.exe` (obre'l abans) → *Defineix la prioritat* → *Per sota del normal*. A PowerShell:

```powershell
Get-Process notepad | Format-Table Id, ProcessName, PriorityClass
```

<span class="etq etq-veure">Què has de veure</span> `BelowNormal`. Compara-ho amb el `nice` de Linux.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. Tots els serveis de WS1-DEMO en *Running* i *Automatic* (passos 1 i 4): `Get-Service DNS,NTDS | Format-Table Name,Status,StartType`.
2. El DNS torna a estar en *Automatic* (pas 4).
3. WC1-DEMO resol el domini i Internet (pas 6).

## Què han d'entendre els alumnes

- A Windows, el pare dels serveis és `services.exe` (SCM); a Linux, `systemd`.
- Diversos serveis poden compartir procés (`lsass.exe`, `svchost.exe`): un PID no és un servei.
- *Automatic* és l'equivalent d'`enable`; *Manual* no torna després d'un reinici.
- Les proves del g.1 es fan des del client.

## Riscos i mitigació

- Aturar el DNS o NTDS deixa el domini sense servei: fes-ho uns segons i torna'l a engegar.
- No canviïs el tipus d'inici de serveis que no coneixes.

## Si alguna cosa falla

| Símptoma | Què fer |
|---|---|
| `Get-Service DHCPServer` dona error | El rol DHCP no és instal·lat: continua sense |
| `Stop-Service` diu que té serveis dependents | Afegeix `-Force` i torna'l a engegar de seguida |
| `nltest` no troba el DC | WC1-DEMO no té WS1-DEMO com a DNS: `Get-DnsClientServerAddress` |
