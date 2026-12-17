# Demo 6 · Administrar el DC: dcdiag, netdom, consoles i RDP simultani

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** i.1 · e.3 (el curs vinent, les sessions simultànies només a la RA4)  
    :lucide-clock-3: **Durada aproximada:** 35–45 min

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

Fer les quatre parts de l'i.1 en directe (dcdiag comentat, canvi de nom, nom alternatiu i taula de consoles) i obrir dues sessions RDP simultànies al DC.

## Què necessites

- WS1-DEMO amb una **instantània recent**: el canvi de nom és d'alt risc.
- WC1-DEMO i UD1-DEMO units al domini (demo 5).
- Dos comptes del domini diferents (apuig i bsoler).

## Passos

### Pas 1 · dcdiag complet i comentat (i.1, part a.1)

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
New-Item -Path C:\informes -ItemType Directory -Force
dcdiag /v > C:\informes\dcdiag.txt
notepad C:\informes\dcdiag.txt
```

<span class="etq etq-fa">Què fa</span> Executa totes les proves en mode detallat (`/v`) i desa la sortida en un fitxer que obrim amb el Bloc de notes.

<span class="etq etq-veure">Què has de veure</span> Busca (Ctrl + F) i comenta en veu alta: `Connectivity`, `Advertising`, `NetLogons`, `SYSVOLCheck` / `DFSREvent`, `Services` i `DNS`. Mostra com es justifica un avís (per exemple, de replicació amb un sol DC).

### Pas 2 · Afegir un nom alternatiu (i.1, part a.3)

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
netdom computername ws1-demo.demo.xxx.yyy /add:dc.demo.xxx.yyy
```

<span class="etq etq-fa">Què fa</span> Registra `dc.demo.xxx.yyy` com a segon nom del DC: crea el registre DNS i els SPN de Kerberos.

<span class="etq etq-veure">Què has de veure</span> `The command completed successfully.`

### Pas 3 · Comprovar el nom alternatiu

<span class="etq etq-maquina">Màquina</span> WS1-DEMO (PowerShell) i després WC1-DEMO (PowerShell).

```powershell
# A WS1-DEMO
netdom computername ws1-demo.demo.xxx.yyy /enumerate
netdom computername ws1-demo.demo.xxx.yyy /verify
```

```powershell
# A WC1-DEMO
nslookup dc.demo.xxx.yyy
```

<span class="etq etq-fa">Què fa</span> `/enumerate` llista tots els noms de l'equip; `/verify` comprova que els registres DNS i els SPN són correctes; `nslookup` resol l'àlies des d'un client.

<span class="etq etq-veure">Què has de veure</span> Els dos noms a la llista, cap error a `/verify` i l'adreça 192.168.6X.10 al `nslookup`.

### Pas 4 · Canvi de nom del DC (i.1, part a.2)

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador. **Abans: instantània.**

```powershell
netdom computername ws1-demo.demo.xxx.yyy /add:ws2-demo.demo.xxx.yyy
netdom computername ws1-demo.demo.xxx.yyy /makeprimary:ws2-demo.demo.xxx.yyy
Restart-Computer
```

Quan torni a arrencar, entra com a DEMO\Administrador i:

```powershell
netdom computername ws2-demo.demo.xxx.yyy /remove:ws1-demo.demo.xxx.yyy
hostname
netdom computername ws2-demo.demo.xxx.yyy /enumerate
```

<span class="etq etq-fa">Què fa</span> 1) afegeix el nom nou com a alternatiu; 2) el fa principal; 3) reinicia per aplicar-lo; 4) elimina el nom antic quan ja no es fa servir.

<span class="etq etq-veure">Què has de veure</span> `hostname` = WS2-DEMO i el nom antic ja no surt a `/enumerate`. **Si no hi ha temps**, explica'l amb el diagrama de la guia i torna a la instantània; si el fas, acaba **restaurant la instantània** perquè la resta de demos usen WS1-DEMO.

### Pas 5 · Taula de consoles (i.1, part b)

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell.

```powershell
where.exe dsa.msc gpmc.msc dnsmgmt.msc dhcpmgmt.msc dssite.msc domain.msc adsiedit.msc
```

<span class="etq etq-fa">Què fa</span> Busca cada fitxer de consola al PATH i en mostra la ruta absoluta (`dhcpmgmt.msc` només hi és si el rol DHCP està instal·lat).

<span class="etq etq-veure">Què has de veure</span> Rutes a `C:\Windows\System32\`. Obre cada consola (Windows + R → nom) i construeix amb la classe la taula *Títol de la finestra · Ruta · Utilitat*.

### Pas 6 · Activar l'Escriptori remot a WS1

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
Set-ItemProperty "HKLM:\System\CurrentControlSet\Control\Terminal Server" -Name fDenyTSConnections -Value 0
Enable-NetFirewallRule -DisplayGroup "Remote Desktop"
Add-ADGroupMember -Identity "Remote Desktop Users" -Members apuig, bsoler
```

<span class="etq etq-fa">Què fa</span> Permet connexions RDP, obre el tallafoc (si el Windows és en català, el grup de regles és *Escriptori remot*) i dona permís d'RDP als dos usuaris. En un DC, a més, cal el dret *Permet l'inici de sessió mitjançant Serveis d'Escriptori remot* a la directiva *Default Domain Controllers Policy* (`gpmc.msc` → *Configuració de l'equip → Directives → Configuració de Windows → Configuració de seguretat → Directives locals → Assignació de drets d'usuari*): afegeix-hi `Remote Desktop Users` i fes `gpupdate /force`.

<span class="etq etq-grafic">Alternativa gràfica</span> *Server Manager → Servidor local → Escriptori remot: Desactivat → Permet connexions remotes*.

<span class="etq etq-falla">Si no surt</span> Si en connectar surt «La connexió ha estat denegada perquè el compte no té autorització», falta el dret d'inici de sessió per RDP a la directiva dels controladors de domini: fes-ho i `gpupdate /force` a WS1-DEMO.

### Pas 7 · Primera sessió des de WC1-DEMO

<span class="etq etq-maquina">Màquina</span> WC1-DEMO. **Eina:** Windows + R → `mstsc`.

Ordinador: `ws1-demo.demo.xxx.yyy` → *Connecta* → usuari `DEMO\apuig`.

<span class="etq etq-veure">Què has de veure</span> L'escriptori de WS1-DEMO dins d'una finestra.

### Pas 8 · Segona sessió des d'UD1-DEMO i comprovació

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** Remmina (si no hi és: `sudo apt install -y remmina`).

Remmina → `+` → Protocol **RDP**, Servidor `192.168.6X.10`, Usuari `bsoler`, Domini `DEMO` → *Connecta*.

Després, a WS1-DEMO (en qualsevol de les dues sessions), PowerShell:

```powershell
qwinsta
```

<span class="etq etq-veure">Què has de veure</span> Dues sessions *Active* (`rdp-tcp#…`) de **apuig** i **bsoler** alhora (e.3).

### Pas 9 · El límit

<span class="etq etq-maquina">Màquina</span> Un tercer equip o la consola de WS1-DEMO: intenta una tercera connexió RDP amb un altre compte d'administrador.

<span class="etq etq-veure">Què has de veure</span> Windows demana desconnectar una de les sessions: sense el rol RDS hi ha **dues** connexions d'administració.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. dcdiag desat (pas 1): existeix `C:\informes\dcdiag.txt`.
2. Àlies afegit (passos 2–3): `netdom computername ws1-demo.demo.xxx.yyy /enumerate` mostra dc.demo.xxx.yyy.
3. Renom (pas 4): si l'has fet, restaura la instantània abans de continuar.
4. RDP actiu (pas 6): `Get-ItemProperty 'HKLM:\System\CurrentControlSet\Control\Terminal Server' -Name fDenyTSConnections` = 0.

## Què han d'entendre els alumnes

- dcdiag s'ha de llegir i comentar, no només enganxar.
- Un DC té el nom a l'AD, al DNS i als SPN: per això es renombra amb netdom en quatre passos.
- Nom alternatiu = registre DNS + SPN; `/verify` ho comprova.
- Sense RDS hi ha dues connexions d'administració.

## Riscos i mitigació

- Instantània abans del canvi de nom.
- RDP només a la Host-Only, amb NLA, i mai exposat a Internet.
- Només els grups necessaris amb dret d'inici de sessió per RDP al DC.

## Si alguna cosa falla

| Símptoma | Què fer |
|---|---|
| `/verify` dona error | Falta el registre DNS o l'SPN de l'àlies: torna a fer `/add` i espera uns segons |
| RDP: «La connexió ha estat denegada» | Falta el dret d'inici de sessió per RDP al DC (pas 6) o `gpupdate /force` |
| La segona sessió expulsa la primera | Estàs fent servir el mateix compte |
