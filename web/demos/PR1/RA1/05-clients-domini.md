# Demo 5 · Unir clients Windows i Linux i iniciar sessió

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** g.1 · g.2 · h.1 · h.2  
    :lucide-clock-3: **Durada aproximada:** 40–50 min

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

Unir un Windows 11 i un Ubuntu Desktop al domini, iniciar-hi sessió amb un compte del domini i demostrar la integració des dels dos costats.

## Què necessites

- WS1-DEMO amb els usuaris de la demo 3 (apuig, bsoler).
- WC1-DEMO (Windows 11 Pro/Enterprise) i UD1-DEMO (Ubuntu Desktop), cadascun amb un adaptador a la Host-Only.
- Hora correcta a les tres màquines.

## Part A · Client Windows (WC1-DEMO)

### Pas 1 · Configurar la xarxa de WC1

<span class="etq etq-maquina">Màquina</span> WC1-DEMO, amb el compte local d'administrador. **Eina:** PowerShell com a administrador.

```powershell
Get-NetAdapter | Format-Table Name, Status, MacAddress
New-NetIPAddress -InterfaceAlias "<NIC_HOSTONLY>" -IPAddress 192.168.6X.20 -PrefixLength 24
Set-DnsClientServerAddress -InterfaceAlias "<NIC_HOSTONLY>" -ServerAddresses 192.168.6X.10
```

<span class="etq etq-fa">Què fa</span> Igual que a la demo 1: identifica l'adaptador Host-Only, hi posa la IP i fa que el **DNS sigui WS1-DEMO**. Si la NAT dona un altre DNS, no passa res mentre la Host-Only tingui WS1 primer; si dubtes, desactiva temporalment l'adaptador NAT.

### Pas 2 · Comprovar que troba el domini

<span class="etq etq-maquina">Màquina</span> WC1-DEMO. **Eina:** PowerShell.

```powershell
Resolve-DnsName demo.xxx.yyy
Test-NetConnection 192.168.6X.10 -Port 389
```

<span class="etq etq-fa">Què fa</span> La primera comprova que el DNS resol el domini; la segona, que arriba al port LDAP del DC.

<span class="etq etq-veure">Què has de veure</span> L'adreça 192.168.6X.10 i `TcpTestSucceeded : True`. Si falla, **no continuïs**: el join fallarà.

### Pas 3 · Unir WC1 al domini

<span class="etq etq-maquina">Màquina</span> WC1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
Add-Computer -DomainName demo.xxx.yyy -Credential DEMO\Administrador -Restart
```

<span class="etq etq-fa">Què fa</span> Demana la contrasenya del compte del domini, crea el compte d'equip WC1-DEMO a l'AD i reinicia.

<span class="etq etq-grafic">Alternativa gràfica</span> *Configuració → Sistema → Quant a → Domini o grup de treball → Canvia → Membre de: Domini → demo.xxx.yyy*.

<span class="etq etq-veure">Què has de veure</span> «Benvingut al domini demo.xxx.yyy» (si es fa per GUI) i el reinici.

<span class="etq etq-falla">Si no surt</span> Si diu que no es pot contactar amb el domini, torna al pas 2: és gairebé sempre el DNS.

### Pas 4 · Iniciar sessió amb un usuari del domini

<span class="etq etq-maquina">Màquina</span> WC1-DEMO, pantalla d'inici. Tria *Un altre usuari* i escriu `DEMO\apuig` i la contrasenya.

Després, a PowerShell (no cal administrador):

```powershell
whoami
$env:LOGONSERVER
klist
```

<span class="etq etq-fa">Què fa</span> `whoami` diu amb quin compte has entrat; `LOGONSERVER` diu quin DC t'ha autenticat; `klist` llista els tiquets Kerberos.

<span class="etq etq-veure">Què has de veure</span> `demo\apuig`, `\\WS1-DEMO` i un tiquet `krbtgt/DEMO.XXX.YYY`.

### Pas 5 · Comprovar la integració des dels dos costats (h.1)

<span class="etq etq-maquina">Màquina</span> Primer WS1-DEMO (PowerShell) i després WC1-DEMO (PowerShell com a administrador).

```powershell
# A WS1-DEMO
Get-ADComputer WC1-DEMO -Properties OperatingSystem, LastLogonDate
Resolve-DnsName wc1-demo.demo.xxx.yyy
```

```powershell
# A WC1-DEMO
Get-CimInstance Win32_ComputerSystem | Select-Object Name, Domain, PartOfDomain
Test-ComputerSecureChannel -Verbose
```

<span class="etq etq-veure">Què has de veure</span> Al DC, l'objecte WC1-DEMO amb Windows 11 i el seu registre DNS; al client, `PartOfDomain : True` i `True` al canal segur.

## Part B · Client Linux (UD1-DEMO)

### Pas 6 · Preparar DNS i hora

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal.

Si no ho has fet a la demo 2, configura la xarxa (vegeu demo 2, pas 3). Després:

```bash
resolvectl status
timedatectl
sudo apt update
sudo apt install -y sssd-ad sssd-tools realmd adcli
```

<span class="etq etq-fa">Què fa</span> Comprova que el DNS de la Host-Only és 192.168.6X.10 i que l'hora està sincronitzada (`System clock synchronized: yes`); instal·la els paquets per unir-se a l'AD.

<span class="etq etq-veure">Què has de veure</span> DNS = 192.168.6X.10 i rellotge sincronitzat. Si l'hora difereix més de 5 minuts de WS1, Kerberos fallarà.

### Pas 7 · Descobrir i unir-se al domini

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal.

```bash
sudo realm discover demo.xxx.yyy
sudo realm join -v -U Administrador demo.xxx.yyy
```

<span class="etq etq-fa">Què fa</span> `discover` pregunta al DNS pels SRV i mostra què cal per unir-se; `join` demana la contrasenya del domini, crea el compte d'equip UD1-DEMO, configura Kerberos i SSSD i desa la clau de l'equip a `/etc/krb5.keytab`.

<span class="etq etq-veure">Què has de veure</span> `type: kerberos`, `server-software: active-directory`, `required-packages` tots instal·lats; el `join` acaba amb `Successfully enrolled machine in realm`.

<span class="etq etq-falla">Si no surt</span> Si `discover` no retorna res, el DNS no és WS1-DEMO (`resolvectl status`). Si `join` diu *Couldn't authenticate* o *Clock skew*, revisa l'hora amb `timedatectl` i torna-ho a provar.

### Pas 8 · Usuaris del domini a Linux

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal.

```bash
sudo pam-auth-update --enable mkhomedir
id apuig@demo.xxx.yyy
getent passwd apuig@demo.xxx.yyy
```

<span class="etq etq-fa">Què fa</span> Activa la creació automàtica de la carpeta personal en el primer inici de sessió; `id` i `getent` pregunten a SSSD per l'usuari del domini.

<span class="etq etq-veure">Què has de veure</span> Un UID alt i, als grups, `gg_tecnics@demo.xxx.yyy`.

### Pas 9 · Iniciar sessió gràfica

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. Tanca la sessió. A la pantalla d'inici, *No hi sou? / Not listed?* i escriu `apuig@demo.xxx.yyy` i la contrasenya.

Un cop dins, al terminal:

```bash
whoami
pwd
klist
```

<span class="etq etq-veure">Què has de veure</span> `apuig@demo.xxx.yyy`, la carpeta `/home/apuig@demo.xxx.yyy` acabada de crear i un tiquet Kerberos.

### Pas 10 · Comprovar la integració des dels dos costats (h.2)

<span class="etq etq-maquina">Màquina</span> UD1-DEMO (terminal, amb un usuari amb `sudo`) i WS1-DEMO (PowerShell).

```bash
realm list
sudo sssctl domain-status demo.xxx.yyy
sudo klist -k
```

```powershell
# A WS1-DEMO
Get-ADComputer UD1-DEMO -Properties OperatingSystem, DNSHostName
```

<span class="etq etq-veure">Què has de veure</span> `configured: kerberos-member` a `realm list`, `Online status: Online` a sssctl, les claus de l'equip al keytab i l'objecte UD1-DEMO a l'AD.

### Pas 11 · El parany de la memòria cau

<span class="etq etq-maquina">Màquina</span> VirtualBox: atura WS1-DEMO. Després, a WC1-DEMO, tanca la sessió i torna a entrar com a `DEMO\apuig`. A PowerShell: `$env:LOGONSERVER`.

<span class="etq etq-veure">Què has de veure</span> Entra igualment (credencials en memòria cau), però `LOGONSERVER` ja no és WS1-DEMO. Per això a g.1 cal mostrar-lo. Torna a engegar WS1-DEMO.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. WC1 al domini (passos 1–3): `(Get-CimInstance Win32_ComputerSystem).Domain` = demo.xxx.yyy.
2. Sessió de domini a WC1 (pas 4): `whoami` = demo\apuig.
3. UD1 al domini (passos 6–7): `realm list` mostra demo.xxx.yyy.
4. Sessió de domini a UD1 (passos 8–9): `id apuig@demo.xxx.yyy`.

## Què han d'entendre els alumnes

- Unir crea un compte d'equip amb contrasenya pròpia (canal segur; keytab a Linux).
- Sense DNS = WS1 i hora sincronitzada no funciona res.
- g.x és «un usuari pot entrar»; h.x és «l'equip és membre», provat des del DC i des del client.
- Les credencials en memòria cau poden enganyar la prova.

## Riscos i mitigació

- Restringir qui pot entrar a UD1: `sudo realm permit -g gg_tecnics@demo.xxx.yyy`.
- `sudo` només per a grups concrets, amb un fitxer a `/etc/sudoers.d/`.
- No revertir clients a instantànies antigues: es trenca el canal segur (`Test-ComputerSecureChannel -Repair`).

## Si alguna cosa falla

| Símptoma | Què fer |
|---|---|
| `realm discover` no troba res | El DNS d'UD1 no és WS1-DEMO: `resolvectl status` |
| `realm join`: error d'autenticació | Hora desfasada > 5 min o contrasenya incorrecta |
| L'usuari no pot entrar a la pantalla gràfica | Prova `su - apuig@demo.xxx.yyy` al terminal per veure l'error; revisa `sudo journalctl -u sssd -n 30` |
