# Demo 7 · L'AD vist per un atacant: reconeixement i mitigació

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** transversal (a.1 · e.1 · f.1 · seguretat)  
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

Mostrar, des d'un client del laboratori, quanta informació del domini es pot obtenir amb un compte d'usuari normal, seguint les primeres fases del cicle d'un atac (reconeixement i enumeració), i aplicar-hi mitigacions. Lliga la RA1 amb el perfil de ciberseguretat del mòdul.

## Què necessites

- Laboratori aïllat: WS1-DEMO i UD1-DEMO a la Host-Only, **sense** connexió a la xarxa del centre.
- UD1-DEMO unit al domini (demo 5).
- L'usuari normal `apuig`, sense privilegis.

## Passos

### Pas 0 · Instal·lar les eines

<span class="etq etq-maquina">Màquina</span> UD1-DEMO, usuari local amb `sudo`. **Eina:** terminal.

```bash
sudo apt install -y nmap ldap-utils libsasl2-modules-gssapi-mit tcpdump
ip -br addr
```

<span class="etq etq-fa">Què fa</span> Instal·la l'escàner de ports, el client LDAP, el mòdul per autenticar-se a LDAP amb Kerberos i el capturador de trànsit. `ip -br addr` mostra el nom de la interfície Host-Only (per exemple `enp0s8`) = `<NIC>`.

### Pas 1 · Reconeixement de xarxa

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal.

```bash
nmap -sV -p 53,88,135,389,445,636,3268,3389 192.168.6X.10
```

<span class="etq etq-fa">Què fa</span> Comprova quins d'aquests ports estan oberts al DC i quin servei hi respon (`-sV`).

<span class="etq etq-veure">Què has de veure</span> 53 (DNS), 88 (Kerberos), 389 (LDAP), 445 (SMB), 3268 (catàleg global), 3389 (RDP) oberts. Remarca que **aquest conjunt de ports delata un DC**.

### Pas 2 · Reconeixement DNS

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal.

```bash
dig @192.168.6X.10 _ldap._tcp.dc._msdcs.demo.xxx.yyy SRV +short
```

<span class="etq etq-veure">Què has de veure</span> `0 100 389 ws1-demo.demo.xxx.yyy.`: el mateix mecanisme que fan servir els clients legítims serveix per localitzar el DC.

### Pas 3 · RootDSE sense credencials

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal.

```bash
ldapsearch -x -H ldap://192.168.6X.10 -s base -b "" namingContexts dnsHostName
```

<span class="etq etq-fa">Què fa</span> Consulta anònima (`-x` sense usuari) de l'entrada arrel del servidor LDAP.

<span class="etq etq-veure">Què has de veure</span> El nom del domini (`DC=demo,DC=xxx,DC=yyy`) i del DC sense autenticar-se. És normal i necessari; la resta del directori ja no es pot llegir anònimament.

### Pas 4 · Enumeració amb un usuari normal

<span class="etq etq-maquina">Màquina</span> UD1-DEMO, sessió de l'usuari del domini `apuig@demo.xxx.yyy` (o `kinit` des d'un usuari local). **Eina:** terminal.

```bash
kinit apuig@DEMO.XXX.YYY
klist
ldapsearch -LLL -Y GSSAPI -H ldap://ws1-demo.demo.xxx.yyy -b "DC=demo,DC=xxx,DC=yyy" "(objectClass=user)" sAMAccountName memberOf
```

<span class="etq etq-fa">Què fa</span> `kinit` obté un tiquet Kerberos de l'usuari (el domini va en **majúscules**); `ldapsearch -Y GSSAPI` s'autentica amb aquest tiquet (signat, com exigeix WS2025) i llista tots els usuaris amb els seus grups. Cal fer servir el **nom** del DC, no la IP, perquè Kerberos funciona amb noms.

<span class="etq etq-veure">Què has de veure</span> Tots els usuaris del domini i els seus grups. **Qualsevol usuari del domini pot llegir gairebé tot el directori.**

### Pas 5 · Objectius valuosos

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal.

```bash
ldapsearch -LLL -Y GSSAPI -H ldap://ws1-demo.demo.xxx.yyy -b "DC=demo,DC=xxx,DC=yyy" "(memberOf=CN=Domain Admins,CN=Users,DC=demo,DC=xxx,DC=yyy)" sAMAccountName
```

<span class="etq etq-fa">Què fa</span> El mateix, però filtrant els membres de Domain Admins.

<span class="etq etq-veure">Què has de veure</span> Els comptes que un atacant intentaria comprometre primer. Relaciona-ho amb la cerca i de f.1.

### Pas 6 · Per què WS2025 no deixa enviar la contrasenya en clar

<span class="etq etq-maquina">Màquina</span> UD1-DEMO, **dos terminals**. **Eina:** terminal.

Al terminal 1:

```bash
sudo tcpdump -i <NIC> -A port 389
```

Al terminal 2:

```bash
ldapsearch -x -H ldap://192.168.6X.10 -D apuig@demo.xxx.yyy -W -b "DC=demo,DC=xxx,DC=yyy" "(cn=*)" cn
```

<span class="etq etq-fa">Què fa</span> `tcpdump -A` mostra el contingut dels paquets LDAP; el segon `ldapsearch` intenta una autenticació **simple** (usuari i contrasenya) pel port 389 sense xifrar.

<span class="etq etq-veure">Què has de veure</span> El DC la **rebutja** (`Strong(er) authentication required`): Windows Server 2025 exigeix LDAP signat per defecte en desplegaments nous. Explica, amb el tcpdump davant, que si s'hagués acceptat la contrasenya hauria viatjat llegible. Atura el tcpdump amb Ctrl + C.

### Pas 7 · Mitigació 1: on es configura

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** `gpmc.msc` i Visor d'esdeveniments.

1. `gpmc.msc` → *Default Domain Controllers Policy* → *Edita* → *Configuració de l'equip → Directives → Configuració de Windows → Configuració de seguretat → Directives locals → Opcions de seguretat* → *Controlador de domini: requisits de signatura del servidor LDAP*.
2. *Visor d'esdeveniments → Registres d'aplicacions i serveis → Directory Service*: busca l'esdeveniment **2889** (intents d'enllaç sense signar) o **2888** (resum diari).

<span class="etq etq-veure">Què has de veure</span> On es controla la mesura. En dominis actualitzats des de versions antigues no ve activada i s'ha d'activar a mà.

### Pas 8 · Mitigació 2: reduir objectius i superfície

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
Get-ADGroupMember -Identity ((Get-ADDomain).DomainSID.Value + "-512") | Select-Object Name
Get-NetFirewallRule -DisplayGroup "Remote Desktop" | Select-Object DisplayName, Enabled, Profile
```

<span class="etq etq-fa">Què fa</span> Revisa qui és administrador del domini i a quins perfils de xarxa està obert l'RDP.

<span class="etq etq-veure">Què has de veure / decidir amb la classe</span> Deixar a Domain Admins només els comptes nominals necessaris i limitar els serveis del DC a la Host-Only (cap regla oberta cap a la xarxa Bridge).

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. Eines a UD1 (pas 0): `which nmap ldapsearch`.
2. Tiquet de l'usuari (pas 4): `klist` mostra krbtgt/DEMO.XXX.YYY (si ha caducat, torna a fer `kinit`).
3. Captura aturada (pas 6): cap `tcpdump` en marxa (Ctrl + C).

## Què han d'entendre els alumnes

- Un DC s'identifica fàcilment pels ports i pels SRV: amagar-lo no és la defensa.
- Qualsevol compte del domini pot llegir molt del directori: protegir els comptes d'usuari és protegir el domini.
- LDAP 389 sense signatura ni xifratge exposa credencials: per això WS2025 l'exigeix per defecte.
- Les cerques de f.1 són les mateixes que fa un atacant: la diferència és qui les fa i per a què.

## Riscos i mitigació

- Mínim privilegi i grups privilegiats petits; comptes d'administració separats dels d'ús diari.
- LDAP signing i channel binding; LDAPS si el DC té certificat.
- Tallafoc: serveis del DC només a la Host-Only.
- Context C037/C038 (no avaluable a la RA1): Windows LAPS, Protected Users, model de nivells (tiering), auditoria d'enumeració.

## Si alguna cosa falla

| Símptoma | Què fer |
|---|---|
| nmap no veu res | Tallafoc de WS1-DEMO o adaptador incorrecte: comprova la Host-Only |
| `ldapsearch -Y GSSAPI` falla | Falta el tiquet (`klist`), el paquet libsasl2-modules-gssapi-mit, o has posat la IP en lloc del nom |
| `kinit` diu que no troba el domini | El domini ha d'anar en majúscules i el DNS d'UD1 ha de ser WS1-DEMO |
