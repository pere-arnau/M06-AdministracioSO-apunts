# Demo 6 · US1 i US2: DNS primari i secundari, Apache i proxy invers

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** d.2 · g.2 · i.2  
    :lucide-clock-3: **Durada aproximada:** 60–75 min  
    :lucide-calendar: **Sessió 3 · Vagrant (2)**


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

Afegir per provisió el **DNS primari** a US1 (amb la delegació del 3r nivell a WS1 de la RA1), el **DNS secundari** a US2 amb **transferència de zona**, **Apache** amb `server-status` i `server-info` a US1 i **NGINX com a proxy invers** a US2. Ho provem des d'una altra màquina i veiem com US2 continua responent quan US1 cau.

## Què necessites

- `pr1-demo` amb US1 fent de DHCP i passarel·la (demo 5).
- Opcional: WS1-DEMO de la RA1 (domini `demo.xxx.yyy`) per comprovar la delegació, i UD1-DEMO com a client.

## Passos

### Pas 1 · Fitxers de BIND9 d'US1

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text. A `provision/fitxers/us1/` crea aquests quatre fitxers (substitueix la X a tot arreu, també al nom del fitxer de la zona inversa).

`named.conf.options`:

```text
options {
    directory "/var/cache/bind";
    listen-on { 127.0.0.1; 192.168.6X.11; 192.168.15X.11; };
    listen-on-v6 { none; };
    allow-query { localhost; 192.168.6X.0/24; 192.168.15X.0/24; };
    allow-recursion { localhost; 192.168.6X.0/24; 192.168.15X.0/24; };
    forwarders { 1.1.1.1; 8.8.8.8; };
    dnssec-validation auto;
};
```

`named.conf.local`:

```text
zone "xxx.yyy" {
    type primary;
    file "/etc/bind/db.xxx.yyy";
    allow-transfer { 192.168.6X.12; };
    also-notify { 192.168.6X.12; };
};
zone "6X.168.192.in-addr.arpa" {
    type primary;
    file "/etc/bind/db.192.168.6X";
    allow-transfer { 192.168.6X.12; };
    also-notify { 192.168.6X.12; };
};
```

`db.xxx.yyy`:

```text
$TTL 300
@        IN SOA us1.xxx.yyy. admin.xxx.yyy. ( 2026121001 3600 900 604800 300 )
         IN NS  us1.xxx.yyy.
         IN NS  us2.xxx.yyy.
us1      IN A   192.168.6X.11
us2      IN A   192.168.6X.12
us3      IN A   192.168.6X.13
us4      IN A   192.168.6X.14
ud1      IN A   192.168.6X.30
ud2      IN A   192.168.6X.40
www      IN CNAME us2
; delegació del 3r nivell a WS1-DEMO (RA1)
demo     IN NS  ws1-demo.demo.xxx.yyy.
ws1-demo.demo IN A 192.168.6X.10
```

`db.192.168.6X`:

```text
$TTL 300
@   IN SOA us1.xxx.yyy. admin.xxx.yyy. ( 2026121001 3600 900 604800 300 )
    IN NS  us1.xxx.yyy.
    IN NS  us2.xxx.yyy.
11  IN PTR us1.xxx.yyy.
12  IN PTR us2.xxx.yyy.
13  IN PTR us3.xxx.yyy.
14  IN PTR us4.xxx.yyy.
```

<span class="etq etq-fa">Què fa</span> `options` diu a quines adreces escolta el DNS, a qui respon i a qui fa recursió (només a les nostres xarxes), i on pregunta el que no sap. `named.conf.local` declara les dues zones com a **primàries** i autoritza US2 a copiar-les (`allow-transfer`) i a ser avisada quan canviïn (`also-notify`). Les zones tenen un registre per màquina (l'esquema diu que **tota IP no dinàmica ha de ser a la zona**), `www` apuntant a US2 (el proxy) i la **delegació** de `demo.xxx.yyy` a WS1-DEMO. El **serial** (2026121001) s'ha de pujar cada vegada que es canvia la zona.

### Pas 2 · Fitxers d'Apache d'US1

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text. `provision/fitxers/us1/pr1-estat.conf`:

```text
<Location "/server-status">
    SetHandler server-status
    Require ip 127.0.0.1 192.168.6X.0/24
</Location>
<Location "/server-info">
    SetHandler server-info
    Require ip 127.0.0.1 192.168.6X.0/24
</Location>
```

<span class="etq etq-fa">Què fa</span> Publica les pàgines d'estat (`mod_status`) i d'informació (`mod_info`) d'Apache, només per a la Host-Only. Són el *systemstatus* i el *systeminfo* de l'esquema.

### Pas 3 · Afegir-ho a `us1.sh`

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text. Afegeix aquest bloc al final de `provision/us1.sh`, **abans** de l'última línia `echo`:

```bash
# --- DNS primari (BIND9)
apt-get install -y bind9 bind9-utils
cp $F/named.conf.options $F/named.conf.local /etc/bind/
cp $F/db.xxx.yyy $F/db.192.168.6* /etc/bind/
named-checkconf
named-checkzone xxx.yyy /etc/bind/db.xxx.yyy
systemctl enable named
systemctl restart named

# --- Apache2 amb server-status i server-info
apt-get install -y apache2
a2enmod status info
cp $F/pr1-estat.conf /etc/apache2/conf-available/
a2enconf pr1-estat
echo "<h1>US1 · $(hostname) · PR1</h1>" > /var/www/html/index.html
apache2ctl configtest
systemctl enable apache2
systemctl reload apache2
```

I canvia l'última línia per:

```bash
echo "[us1] dhcp: $(systemctl is-active isc-dhcp-server) · dns: $(systemctl is-active named) · web: $(systemctl is-active apache2)"
```

<span class="etq etq-fa">Què fa</span> Instal·la BIND9, copia la configuració, **comprova la sintaxi** de la configuració i de la zona (si falla, l'script s'atura) i habilita i reinicia `named`. Després instal·la Apache, activa els dos mòduls i la configuració, crea una pàgina d'inici, comprova la sintaxi d'Apache i el recarrega.

```bash
vagrant provision us1 --provision-with serveis
```

<span class="etq etq-veure">Què has de veure</span> Al final, `[us1] dhcp: active · dns: active · web: active`.

<span class="etq etq-falla">Si no surt</span> `named-checkzone` diu exactament quina línia de la zona falla. Els errors típics: un nom sense el **punt final** (`us1.xxx.yyy.`), parèntesis del SOA mal tancats o el fitxer de la zona inversa amb un nom diferent del de `named.conf.local`.

### Pas 4 · Provar el DNS d'US1 des d'una altra màquina

<span class="etq etq-maquina">Màquina</span> US3-DEMO (fa de client). **Eina:** `vagrant ssh us3`.

```bash
dig @192.168.6X.11 us4.xxx.yyy +short
dig @192.168.6X.11 -x 192.168.6X.13 +short
dig @192.168.6X.11 www.xxx.yyy +short
dig @192.168.6X.11 www.debian.org +short
dig @192.168.6X.11 demo.xxx.yyy NS
```

<span class="etq etq-fa">Què fa</span> Pregunta **explícitament a US1** (`@192.168.6X.11`) per un nom, per una adreça (resolució inversa, `-x`), pel CNAME, per un nom d'Internet (recursió amb reenviadors) i per la delegació del 3r nivell.

<span class="etq etq-veure">Què has de veure</span> `192.168.6X.14`; `us3.xxx.yyy.`; `us2.xxx.yyy.` i `192.168.6X.12`; adreces públiques; i, a la secció d'autoritat, `demo.xxx.yyy. NS ws1-demo.demo.xxx.yyy.` (si WS1-DEMO està engegada, la secció de resposta també). Explica per què sempre posem `@servidor`: si no, respon qualsevol altre DNS i no saps qui ha contestat.

<span class="etq etq-falla">Si no surt</span> `status: REFUSED` vol dir que la IP del client no és a `allow-query`/`allow-recursion`. Cap resposta (*connection timed out*): `named` no escolta a aquella IP (`listen-on`) o no està actiu.

### Pas 5 · El DNS secundari a US2

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text.

`provision/fitxers/us2/named.conf.local`:

```text
zone "xxx.yyy" {
    type secondary;
    primaries { 192.168.6X.11; };
    file "/var/lib/bind/db.xxx.yyy";
};
zone "6X.168.192.in-addr.arpa" {
    type secondary;
    primaries { 192.168.6X.11; };
    file "/var/lib/bind/db.192.168.6X";
};
```

`provision/fitxers/us2/named.conf.options`: com el d'US1, però canviant `192.168.6X.11; 192.168.15X.11;` per `192.168.6X.12; 192.168.15X.12;` a `listen-on`.

Substitueix el contingut de `provision/us2.sh`:

```bash
#!/usr/bin/env bash
# US2 · DNS secundari + NGINX proxy invers
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
F=/vagrant/provision/fitxers/us2

apt-get install -y bind9 bind9-utils
cp $F/named.conf.options $F/named.conf.local /etc/bind/
named-checkconf
systemctl enable named
systemctl restart named
sleep 5
echo "[us2] zones copiades: $(ls /var/lib/bind/ | tr '\n' ' ')"
```

```bash
vagrant provision us2 --provision-with serveis
```

<span class="etq etq-fa">Què fa</span> Declara les dues zones com a **secundàries** (`type secondary`), amb US1 com a primari. El fitxer va a `/var/lib/bind/`, on l'usuari `bind` pot escriure. En engegar, US2 demana la zona a US1 (**transferència de zona**, AXFR) i la desa.

<span class="etq etq-veure">Què has de veure</span> `[us2] zones copiades: db.192.168.6X db.xxx.yyy`.

<span class="etq etq-falla">Si no surt</span> Si la carpeta és buida, mira el registre d'US2 (`journalctl -u named | grep -i transfer`): *refused* vol dir que US1 no té la IP d'US2 a `allow-transfer`. En versions molt antigues de BIND, `secondary`/`primaries` s'escriuen `slave`/`masters`.

### Pas 6 · Comprovar la transferència i la notificació

<span class="etq etq-maquina">Màquina</span> US3-DEMO. **Eina:** `vagrant ssh us3`.

```bash
dig @192.168.6X.11 xxx.yyy SOA +short
dig @192.168.6X.12 xxx.yyy SOA +short
dig @192.168.6X.12 us4.xxx.yyy +short
```

<span class="etq etq-veure">Què has de veure</span> **el mateix serial** (2026121001) a tots dos servidors i US2 resolent `us4.xxx.yyy`.

Ara fes un canvi a la zona. Al **portàtil**, edita `provision/fitxers/us1/db.xxx.yyy`: afegeix `proves   IN A   192.168.6X.99` i puja el serial a **2026121002**. Llavors:

```bash
vagrant provision us1 --provision-with serveis
vagrant ssh us2 -c "sudo journalctl -u named --since '-2 min' --no-pager | grep -iE 'notify|transfer'"
vagrant ssh us3 -c "dig @192.168.6X.12 proves.xxx.yyy +short"
```

<span class="etq etq-veure">Què has de veure</span> Al registre d'US2, *received notify* i *Transfer completed*; i US2 ja resol `proves.xxx.yyy`. Pregunta: *què passaria si no haguessis pujat el serial?* (US2 no copiaria els canvis).

**Per explicar (sense fer-ho a la demo):** a l'alumnat, cada membre del grup té la seva pròpia zona `xxx.yyy` (diferent per a cadascú, p. ex. amb les inicials), i el seu US2 també ha de ser secundari de les zones dels **companys**. Com que tots tenen les mateixes IP a la Host-Only, la transferència va per la **xarxa Bridge de l'aula**: a `primaries` hi va la IP de la Bridge de l'US1 del company, i el company ha de posar la IP de la Bridge del teu US1 a `allow-transfer` i a `also-notify`. Ho explica la guia (pàgina d'US2, «Secundari de les zones dels companys»).

### Pas 7 · NGINX com a proxy invers a US2

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text.

`provision/fitxers/us2/pr1-proxy`:

```text
server {
    listen 80 default_server;
    server_name www.xxx.yyy;
    location / {
        proxy_pass http://192.168.6X.11;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
    location /lamp/ {
        proxy_pass http://192.168.6X.13/;
    }
}
```

Afegeix a `provision/us2.sh`, abans de l'últim `echo`:

```bash
apt-get install -y nginx
cp $F/pr1-proxy /etc/nginx/sites-available/pr1-proxy
ln -sf /etc/nginx/sites-available/pr1-proxy /etc/nginx/sites-enabled/pr1-proxy
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl enable nginx
systemctl reload nginx
```

```bash
vagrant provision us2 --provision-with serveis
```

<span class="etq etq-fa">Què fa</span> Instal·la NGINX, activa el lloc `pr1-proxy` i desactiva el de per defecte. Tot el que arriba a US2 pel port 80 es passa a l'Apache d'US1, excepte el que comença per `/lamp/`, que va a l'Apache d'US3. `nginx -t` comprova la sintaxi.

### Pas 8 · Provar el web i el proxy

<span class="etq etq-maquina">Màquina</span> US3-DEMO i portàtil. **Eina:** `vagrant ssh us3` i el navegador del portàtil.

```bash
curl -I http://192.168.6X.11/
curl -s http://192.168.6X.12/
curl -sI http://192.168.6X.12/ | grep -i server
curl -s http://192.168.6X.12/lamp/info.php | grep -o 'PHP Version [0-9.]*' | head -1
curl -s "http://192.168.6X.11/server-status?auto" | head -8
```

<span class="etq etq-fa">Què fa</span> Demana la pàgina directament a Apache d'US1, a través del proxy d'US2, mira la capçalera `Server`, el phpinfo d'US3 a través del proxy i la pàgina d'estat d'Apache en format curt.

<span class="etq etq-veure">Què has de veure</span> `HTTP/1.1 200 OK`; el text *US1 · us1 · PR1* servit per US2; `Server: nginx`; la versió de PHP; i línies com `Total Accesses`, `BusyWorkers`, `IdleWorkers`. Al navegador del portàtil, obre `http://192.168.6X.11/server-status`: mostra **els processos fills d'Apache, amb el seu PID** i què fa cadascun. És un bon enllaç amb la teoria de processos.

A US2, la relació pare-fill d'NGINX:

```bash
vagrant ssh us2 -c "ps -o pid,ppid,user,cmd -C nginx"
```

<span class="etq etq-veure">Què has de veure</span> Un `nginx: master process` amb usuari **root** i diversos `nginx: worker process` amb usuari **www-data** i el PPID del mestre.

### Pas 9 · Quan US1 cau, US2 respon

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal.

```bash
vagrant ssh us1 -c "sudo systemctl stop named"
vagrant ssh us3 -c "dig @192.168.6X.11 us4.xxx.yyy +short +time=2 +tries=1"
vagrant ssh us3 -c "dig @192.168.6X.12 us4.xxx.yyy +short"
vagrant ssh us1 -c "sudo systemctl start named"
```

<span class="etq etq-fa">Què fa</span> Atura el DNS primari, pregunta al primari (falla) i al secundari (respon), i torna a engegar el primari.

<span class="etq etq-veure">Què has de veure</span> El primer `dig` diu *connection timed out* o *no servers could be reached*; el segon retorna **192.168.6X.14**. Aquesta és una **fallada controlada** com la que demana l'i.2. Explica el camp *expire* del SOA (604800 s = 7 dies): és el temps que US2 continuarà responent sense US1.

### Pas 10 · Reinici i cadena d'arrencada

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal.

```bash
vagrant reload us1 us2
vagrant ssh us1 -c "systemctl is-active named apache2 isc-dhcp-server; systemd-analyze critical-chain named.service"
vagrant ssh us2 -c "systemctl is-active named nginx"
```

<span class="etq etq-veure">Què has de veure</span> Tot `active` després del reinici i la cadena d'arrencada del DNS.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. Fitxers de BIND i Apache a `provision/fitxers/us1/` (passos 1–2).
2. US1 amb dns i web actius (pas 3): `vagrant ssh us1 -c "systemctl is-active named apache2"`.
3. US2 amb les zones copiades (pas 5): `vagrant ssh us2 -c "ls /var/lib/bind"`.
4. Serial igual a US1 i US2 (pas 6).
5. Proxy funcionant (passos 7–8): `vagrant ssh us3 -c "curl -sI http://192.168.6X.12/"`.
6. `named` d'US1 tornat a engegar després del pas 9.

## Què han d'entendre els alumnes

- Primari i secundari: la zona s'edita només al primari; el secundari la copia (AXFR) quan rep un NOTIFY o quan toca, si el serial ha pujat.
- La delegació (NS + registre de cola) connecta la zona d'US1 amb el domini de WS1 (RA1).
- Un proxy invers separa el que veu el client del servidor real.
- A NGINX i Apache, el procés pare és root i els fills no: mínim privilegi.

## Riscos i mitigació

- `allow-recursion` obert a tothom converteix el DNS en un servidor obert (s'utilitza en atacs d'amplificació).
- `server-status` i `server-info` donen molta informació: restringeix-los a la Host-Only.
- `info.php` d'US3: esborra'l o protegeix-lo quan ja no calgui.

## Si alguna cosa falla

| Símptoma | Què fer |
|---|---|
| `named-checkzone`: *not loaded due to errors* | Llegeix la línia indicada: punt final, serial, parèntesis |
| US2 no rep la zona | `allow-transfer` d'US1 sense la IP d'US2, o US2 no arriba a US1 (`ping 192.168.6X.11`) |
| Els canvis de la zona no arriben a US2 | No has pujat el serial |
| `curl` a US2 dona *502 Bad Gateway* | NGINX no arriba al servidor de darrere: comprova `curl http://192.168.6X.11` des d'US2 |
