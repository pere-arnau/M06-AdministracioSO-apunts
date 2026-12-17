# Demo 2 · DNS integrat: registres SRV, delegació i reenviador

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** e.1  
    :lucide-clock-3: **Durada aproximada:** 25–35 min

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

Demostrar que l'Active Directory depèn del DNS: veure els registres SRV que publica el DC, configurar la delegació a US1 i el reenviador a WS1, i provar-ho des de diversos nodes.

## Què necessites

- WS1-DEMO promogut (demo 1).
- US1-DEMO (Ubuntu Server) amb BIND9 i la zona pare `xxx.yyy` funcionant.
- UD1-DEMO a la Host-Only amb DNS = 192.168.6X.10 (es configura al pas 3 si cal).

## Passos

### Pas 1 · Veure les zones i els registres SRV a la consola

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** consola DNS (Windows + R → `dnsmgmt.msc`).

1. Desplega *WS1-DEMO → Zones de cerca directa*.
2. Obre `demo.xxx.yyy` i les carpetes `_tcp`, `_udp`, `_sites`.
3. Obre també `_msdcs.demo.xxx.yyy → dc → _tcp`.

<span class="etq etq-veure">Què has de veure</span> Registres `_ldap`, `_kerberos`, `_gc`, `_kpasswd` de tipus **Ubicació del servei (SRV)** que ningú ha creat a mà. Explica que els crea el servei **Netlogon** del DC.

### Pas 2 · Consultar un SRV des de WS1

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell.

```powershell
Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.demo.xxx.yyy
```

<span class="etq etq-fa">Què fa</span> Pregunta al DNS quin servidor ofereix LDAP de controlador de domini per a `demo.xxx.yyy`.

<span class="etq etq-veure">Què has de veure</span> `NameTarget : WS1-DEMO.demo.xxx.yyy`, `Port : 389`. Això és el que fan tots els clients per trobar el DC.

### Pas 3 · Preparar UD1 i provar el domini des de fora

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal (Ctrl + Alt + T).

1. Posa WS1-DEMO com a DNS de la connexió Host-Only. Per veure el nom de la connexió:

```bash
nmcli connection show
```

Apunta el nom de la connexió de l'adaptador Host-Only (per exemple `Wired connection 2`) = `<CON_HOSTONLY>`.

```bash
sudo nmcli connection modify "<CON_HOSTONLY>" ipv4.method manual ipv4.addresses 192.168.6X.30/24 ipv4.dns 192.168.6X.10 ipv4.dns-search demo.xxx.yyy
sudo nmcli connection up "<CON_HOSTONLY>"
resolvectl status
```

<span class="etq etq-fa">Què fa</span> Fixa la IP d'UD1, li diu que el DNS és WS1-DEMO i que busqui dins de `demo.xxx.yyy`; `resolvectl status` mostra quin DNS fa servir cada interfície.

<span class="etq etq-grafic">Alternativa gràfica</span> *Configuració → Xarxa → engranatge de la connexió → IPv4 → Manual*, i omple adreça, màscara i DNS.

2. Pregunta a US1 pel subdomini (encara sense delegació):

```bash
dig @192.168.6X.11 demo.xxx.yyy NS
```

<span class="etq etq-veure">Què has de veure</span> `status: NXDOMAIN` o cap resposta a `ANSWER SECTION`: **US1 no sap que el subdomini existeix**.

### Pas 4 · Crear la delegació a US1

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal (consola de la VM o `vagrant ssh us1`).

1. Troba el fitxer de la zona pare:

```bash
grep -A3 'zone "xxx.yyy"' /etc/bind/named.conf.local
```

La línia `file` diu el camí, per exemple `/etc/bind/db.xxx.yyy` = `<FITXER_ZONA>`.

2. Edita'l:

```bash
sudo nano <FITXER_ZONA>
```

- Puja una unitat el número de **serial** del registre SOA (per exemple de `2026121001` a `2026121002`).
- Afegeix al final aquestes dues línies:

```text
demo        IN  NS  ws1-demo.demo.xxx.yyy.
ws1-demo.demo   IN  A   192.168.6X.10
```

Desa amb Ctrl + O, Enter, i surt amb Ctrl + X.

3. Comprova la sintaxi i recarrega:

```bash
sudo named-checkzone xxx.yyy <FITXER_ZONA>
sudo rndc reload
```

<span class="etq etq-fa">Què fa</span> La línia **NS** diu «del subdomini demo, pregunta a ws1-demo»; la línia **A** (*glue*) diu on és ws1-demo, perquè si no, el pare no el podria trobar. `named-checkzone` valida el fitxer i `rndc reload` el carrega sense aturar el servei.

<span class="etq etq-veure">Què has de veure</span> `OK` a `named-checkzone` i `server reload successful`.

<span class="etq etq-falla">Si no surt</span> Si `named-checkzone` dona error, torna a obrir el fitxer i revisa que `ws1-demo.demo.xxx.yyy.` acabi amb **punt** i que hagis pujat el serial.

### Pas 5 · Repetir la prova des d'UD1

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal.

```bash
dig @192.168.6X.11 demo.xxx.yyy NS
dig @192.168.6X.11 _ldap._tcp.dc._msdcs.demo.xxx.yyy SRV
```

<span class="etq etq-veure">Què has de veure</span> A la primera, `ws1-demo.demo.xxx.yyy` a la secció d'autoritat o de resposta i la IP 192.168.6X.10 a la secció addicional (el *glue*). A la segona, el registre SRV: US1 ha seguit la delegació fins a WS1.

<span class="etq etq-falla">Si no surt</span> Si encara surt NXDOMAIN, a US1 executa `sudo rndc reload` una altra vegada i `sudo journalctl -u named -n 20` per veure l'error.

### Pas 6 · Configurar el reenviador a WS1

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
Add-DnsServerForwarder -IPAddress 192.168.6X.11
Get-DnsServerForwarder
```

<span class="etq etq-fa">Què fa</span> Tot el que WS1 no sap resoldre (no és de `demo.xxx.yyy`) ho pregunta a US1.

<span class="etq etq-grafic">Alternativa gràfica</span> `dnsmgmt.msc` → botó dret a *WS1-DEMO* → *Propietats* → pestanya *Reenviadors* → *Edita* → 192.168.6X.11.

<span class="etq etq-veure">Què has de veure</span> `IPAddress : {192.168.6X.11}`.

### Pas 7 · Resolució cap avall i cap amunt des d'UD1

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal.

```bash
resolvectl query ws1-demo.demo.xxx.yyy
resolvectl query us1.xxx.yyy
```

<span class="etq etq-veure">Què has de veure</span> Totes dues resolen. La primera la respon WS1 perquè n'és l'autoritat; la segona, WS1 l'ha reenviada a US1. Dibuixa els dos camins a la pissarra.

### Pas 8 · Veure que Netlogon regenera els SRV

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** consola DNS i PowerShell com a administrador.

1. A `dnsmgmt.msc`, dins de `demo.xxx.yyy → _tcp`, esborra el registre `_ldap` (botó dret → *Suprimeix*).
2. Executa:

```powershell
Restart-Service Netlogon
Resolve-DnsName -Type SRV _ldap._tcp.demo.xxx.yyy
```

3. A la consola, F5 per refrescar.

<span class="etq etq-veure">Què has de veure</span> El registre torna a aparèixer. Missatge: **és Netlogon qui manté els SRV**.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. SRV visibles a WS1 (passos 1–2): `Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.demo.xxx.yyy`.
2. UD1 amb DNS = WS1 (pas 3): `resolvectl status`.
3. Delegació a US1 feta (passos 4–5): `dig @192.168.6X.11 demo.xxx.yyy NS` retorna ws1-demo.
4. Reenviador fet (passos 6–7): `Get-DnsServerForwarder` mostra 192.168.6X.11.

## Què han d'entendre els alumnes

- Els clients troben el DC per SRV, no pel nom.
- Delegació = autoritat cap avall (NS + glue al pare). Reenviador = consultes cap amunt.
- Cal provar des de més d'un node: des de WS1 tot sembla funcionar.
- Un client amb un DNS extern no trobarà mai el domini.

## Riscos i mitigació

- Transferències de zona només als secundaris autoritzats.
- Zones integrades a l'AD amb actualitzacions dinàmiques **segures**.
- Un atacant que controla el DNS del client el pot enviar a un DC fals: el DNS del client és un element de seguretat.

## Si alguna cosa falla

| Símptoma | Què fer |
|---|---|
| `named-checkzone` dona error | Revisa el punt final de `ws1-demo.demo.xxx.yyy.` i que no hi hagi tabulacions estranyes |
| El `dig` del pas 5 no canvia | No has pujat el serial o no has fet `rndc reload`; mira `sudo journalctl -u named -n 20` |
| No es regenera el SRV | Espera uns segons o executa `nltest /dsregdns` |
