# Demo 1 · Preparar i promoure el controlador de domini

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** c.1 · d.1  
    :lucide-clock-3: **Durada aproximada:** 30–40 min

!!! warning "Material de suport per a les classes"
    Aquestes demos són el guió pas a pas que segueix el professorat a l'aula. Les ordres s'han contrastat
    amb la documentació oficial, però **no totes s'han provat encara al laboratori**. Fes servir sempre
    els valors del teu grup i fes una instantània de les màquines abans de les accions de risc.

## Valors d'aquesta demo

Substitueix-los pels del teu laboratori abans de començar. Al text, el que has de canviar va entre `< >` o porta una **X**.

| Element | Valor de la demo | Comentari |
|---|---|---|
| Número de grup (X) | `0` per al laboratori del professor | La Host-Only és **192.168.6X.0** segons l'esquema (X = grup); aquí, 192.168.60.0 |
| Màscara | `/24` (255.255.255.0) | L'esquema admet de /22 a /25: fes servir la que hagis configurat a VirtualBox |
| WS1-DEMO | `192.168.6X.10` | Windows Server 2025, controlador de domini |
| Portàtil (adaptador Host-Only) | `192.168.6X.1` | VirtualBox se la posa quan crea la xarxa Host-Only: **no la facis servir per a cap VM** |
| US1-DEMO | `192.168.6X.11` | Ubuntu Server amb BIND9, gateway i DNS del domini pare. És la mateixa adreça que a les demos de la RA2 (Vagrant) |
| WC1-DEMO | `192.168.6X.20` | Windows 11 Pro/Enterprise |
| UD1-DEMO | `192.168.6X.30` | Ubuntu Desktop |
| Domini | `demo.xxx.yyy` · NetBIOS `DEMO` | *[FICTÍCIA]*: als alumnes, `grupX.xxx.yyy` |
| Administrador del domini | `DEMO\Administrador` | Hereta el nom de l'administrador local de WS1: si el Windows és en anglès, `DEMO\Administrator` |

<span class="etq etq-seguretat">Seguretat del laboratori</span> Tot es fa contra màquines de laboratori en una xarxa Host-Only aïllada, mai contra sistemes aliens ni contra la xarxa del centre. **Fes una instantània de totes les VM abans de començar** (VirtualBox → selecciona la VM → *Instantànies* → *Pren*).

## Com obrir les eines

- **PowerShell com a administrador (Windows):** botó dret al botó Inici → *Terminal (administrador)* o *Windows PowerShell (administrador)*. Si surt el control de comptes d'usuari, *Sí*. El títol de la finestra ha de dir *Administrador*.
- **Consola de Windows (MMC):** tecla Windows + R, escriu el nom de la consola (per exemple `dsa.msc`) i Enter. També des del *Server Manager → Eines*.
- **Terminal d'Ubuntu Desktop:** Ctrl + Alt + T. Les ordres amb `sudo` et demanen la contrasenya del teu usuari.
- **Terminal d'Ubuntu Server (US1):** inicia sessió a la consola de la VM o, des del portàtil amfitrió, `vagrant ssh us1` dins de la carpeta del Vagrantfile.

## Objectiu

Convertir un Windows Server 2025 acabat d'instal·lar en el controlador de domini d'un bosc nou i llegir-ne la configuració, perquè l'alumnat vegi què passa en cada pas i per què cal preparar el servidor abans.

## Què necessites

- WS1-DEMO: Windows Server 2025 Datacenter (Experiència d'escriptori), sense rols. Adaptador 1 a la **NAT** i adaptador 2 a la **Host-Only**.
- Instantània «net» presa.
- La pantalla del servidor projectada.

## Passos

### Pas 1 · Mostrar l'estat inicial del servidor

<span class="etq etq-maquina">Màquina</span> WS1-DEMO, sessió com a *Administrador* local. **Eina:** PowerShell com a administrador.

```powershell
hostname
Get-NetIPConfiguration
w32tm /query /status
```

<span class="etq etq-fa">Què fa</span> `hostname` mostra el nom de l'equip; `Get-NetIPConfiguration` mostra, per a cada adaptador, el nom (InterfaceAlias), l'adreça IPv4, la porta d'enllaç i els DNS; `w32tm /query /status` diu d'on treu l'hora.

<span class="etq etq-veure">Què has de veure</span> Un nom generat (WIN-XXXXXXX), adreces per DHCP i, potser, cap DNS a la Host-Only. Explica que **així no es pot promoure**: el nom quedaria fixat al domini i la IP canviaria.

### Pas 2 · Posar nom definitiu, IP fixa i DNS

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

1. Identifica l'adaptador de la Host-Only (el que té, o hauria de tenir, una 192.168.6X.x):

```powershell
Get-NetAdapter | Format-Table Name, InterfaceDescription, Status, MacAddress
```

Apunta el valor de la columna **Name** (per exemple `Ethernet 2`). D'ara endavant és `<NIC_HOSTONLY>`. Si dubtes, compara la MAC amb la de VirtualBox (*Configuració → Xarxa → Adaptador 2 → Avançat*).

2. Posa-hi la IP fixa i el DNS (el DNS apunta a si mateix, perquè serà el servidor DNS del domini):

```powershell
New-NetIPAddress -InterfaceAlias "<NIC_HOSTONLY>" -IPAddress 192.168.6X.10 -PrefixLength 24
Set-DnsClientServerAddress -InterfaceAlias "<NIC_HOSTONLY>" -ServerAddresses 192.168.6X.10
```

<span class="etq etq-fa">Què fa</span> `New-NetIPAddress` assigna l'adreça estàtica i `-PrefixLength 24` és la màscara /24 (canvia-la si fas servir /22, /23 o /25). No hi posem porta d'enllaç: la sortida a Internet és per la NAT. `Set-DnsClientServerAddress` defineix el servidor DNS de l'adaptador.

Si l'adaptador ja tenia una IP per DHCP i dona error, primer: `Set-NetIPInterface -InterfaceAlias "<NIC_HOSTONLY>" -Dhcp Disabled`.

3. Canvia el nom i reinicia:

```powershell
Rename-Computer -NewName WS1-DEMO -Restart
```

<span class="etq etq-grafic">Alternativa gràfica</span> IP i DNS a *Tauler de control → Xarxa i Internet → Centre de xarxes → Canvia la configuració de l'adaptador → botó dret a l'adaptador Host-Only → Propietats → Protocol d'Internet versió 4 → Propietats*. Nom a *Server Manager → Servidor local → clic al nom de l'equip → Canvia*.

<span class="etq etq-veure">Què has de veure</span> Després del reinici, `hostname` retorna WS1-DEMO i `Get-NetIPConfiguration` mostra 192.168.6X.10 i el DNS 192.168.6X.10 a la Host-Only.

<span class="etq etq-falla">Si no surt</span> Si `Get-NetIPConfiguration` encara mostra una IP 169.254.x.x o de DHCP a la Host-Only, torna a executar les ordres del punt 2 comprovant que `<NIC_HOSTONLY>` és el nom exacte (amb espais i majúscules) que surt a `Get-NetAdapter`.

### Pas 3 · Instal·lar els rols AD DS i DNS

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
Install-WindowsFeature AD-Domain-Services, DNS -IncludeManagementTools
Get-ADDomainController
```

<span class="etq etq-fa">Què fa</span> Instal·la el rol de Serveis de domini d'Active Directory i el servidor DNS, amb les consoles d'administració (`-IncludeManagementTools`). La segona ordre intenta llegir el DC.

<span class="etq etq-grafic">Alternativa gràfica</span> *Server Manager → Administra → Afegeix rols i característiques → Instal·lació basada en rols → WS1-DEMO → marca «Serveis de domini d'Active Directory» i «Servidor DNS» → Instal·la*.

<span class="etq etq-veure">Què has de veure</span> `Success : True` i `Exit Code : Success`. `Get-ADDomainController` **falla**: el rol hi és, però el servidor encara **no** és controlador de domini. Aquest és el missatge clau del pas.

### Pas 4 · Comprovar els requisits de la promoció

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
Test-ADDSForestInstallation -DomainName demo.xxx.yyy -DomainNetbiosName DEMO -InstallDns
```

<span class="etq etq-fa">Què fa</span> Simula la promoció sense fer-la. Demana la contrasenya del mode de restauració (DSRM): escriu-la, no es guarda.

<span class="etq etq-veure">Què has de veure</span> `Status : Success` i alguns avisos. Llegeix en veu alta l'avís de **delegació DNS** (no troba la zona pare per crear-hi la delegació): és normal, perquè la delegació la farem a US1 a la demo 2.

### Pas 5 · Promoure el servidor (bosc nou)

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
Install-ADDSForest -DomainName demo.xxx.yyy -DomainNetbiosName DEMO -InstallDns -CreateDnsDelegation:$false
```

<span class="etq etq-fa">Què fa</span> Crea el bosc i el domini `demo.xxx.yyy`, instal·la el DNS integrat i **no** intenta crear la delegació al pare (`-CreateDnsDelegation:$false`). Demana la contrasenya DSRM dues vegades i confirmació (`S`/`A`). El servidor es reinicia sol.

<span class="etq etq-grafic">Alternativa gràfica</span> Al *Server Manager*, la bandera groga → *Promou aquest servidor a controlador de domini → Afegeix un bosc nou → demo.xxx.yyy → contrasenya DSRM → (avís de delegació: continua) → NetBIOS DEMO → rutes per defecte → Instal·la*.

<span class="etq etq-veure">Què has de veure</span> El reinici triga una mica més. La pantalla d'inici ja proposa **DEMO\Administrador**.

<span class="etq etq-falla">Si no surt</span> Si s'atura amb un error vermell (no groc), no continuïs: torna a la instantània «net» i repeteix des del pas 2. Els avisos grocs són normals.

### Pas 6 · Entrar i llegir la configuració del domini

<span class="etq etq-maquina">Màquina</span> WS1-DEMO, entrant com a **DEMO\Administrador** (la mateixa contrasenya que tenia l'Administrador local). **Eina:** PowerShell com a administrador.

```powershell
Get-ADDomain | Format-List DNSRoot, NetBIOSName, DomainMode, PDCEmulator
Get-ADForest | Format-List ForestMode, SchemaMaster, GlobalCatalogs
netdom query fsmo
```

<span class="etq etq-fa">Què fa</span> Mostra el nom DNS i NetBIOS del domini, els nivells funcionals i qui té els cinc rols FSMO.

<span class="etq etq-veure">Què has de veure</span> `DNSRoot : demo.xxx.yyy`, `NetBIOSName : DEMO`, `DomainMode : Windows2025Domain` (o el que s'hagi triat) i els cinc rols FSMO a WS1-DEMO. Pregunta a la classe per què, amb un sol DC, tots els rols són al mateix servidor.

### Pas 7 · Veure on es guarden les dades

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Services\NTDS\Parameters | Select-Object "DSA Database file"
net share
```

<span class="etq etq-fa">Què fa</span> La primera ordre llegeix del registre on és la base de dades del directori; `net share` llista els recursos compartits.

<span class="etq etq-veure">Què has de veure</span> `C:\Windows\NTDS\ntds.dit` i els recursos **SYSVOL** i **NETLOGON** compartits.

### Pas 8 · Comprovar la salut del DC

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
dcdiag
```

<span class="etq etq-fa">Què fa</span> Executa les proves bàsiques de diagnòstic del controlador de domini.

<span class="etq etq-veure">Què has de veure</span> `passed test Connectivity`, `passed test Advertising`, `passed test Services`. Llegeix-ne tres en veu alta i explica què vol dir cadascuna. Pot sortir algun avís d'esdeveniments recents de la promoció: és normal els primers minuts.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. WS1-DEMO té nom, IP 192.168.6X.10 i DNS propi (passos 1–2): `hostname` i `Get-NetIPConfiguration`.
2. Rols instal·lats (pas 3): `Get-WindowsFeature AD-Domain-Services` diu *Installed*.
3. És DC (passos 4–5): `Get-ADDomainController` respon.
4. Configuració llegida (passos 6–8): `Get-ADDomain` i `dcdiag`.

## Què han d'entendre els alumnes

- Instal·lar el rol i promoure són dues coses diferents.
- Sense nom definitiu, IP fixa, DNS i hora correctes, la promoció falla o dona problemes després.
- El nivell funcional i el nom NetBIOS són decisions que s'han de justificar (d.1).
- DSRM és la porta de recuperació del directori.

## Riscos i mitigació

- La contrasenya DSRM es guarda fora del servidor i no surt a cap captura.
- Instantània abans de promoure. Mai no es reverteix un DC en producció (USN rollback).
- El compte Administrador només per a emergències: a la demo 3 es creen comptes nominals.

## Si alguna cosa falla

| Símptoma | Què fer |
|---|---|
| `New-NetIPAddress` diu que l'adreça ja existeix | Ja tenia una IP: `Get-NetIPAddress -InterfaceAlias "<NIC_HOSTONLY>"` i, si cal, `Remove-NetIPAddress` abans |
| `Test-ADDSForestInstallation` dona error (no avís) | Normalment IP dinàmica o DNS extern: torna al pas 2 |
| Després del reinici no deixa entrar | Espera que acabi «Preparant Windows»; entra com a `DEMO\Administrador` |
