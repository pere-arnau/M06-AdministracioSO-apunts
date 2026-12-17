# Demo 5 · US1: DHCP per reserva MAC i passarel·la de totes les màquines

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** d.2 · g.2 · i.2  
    :lucide-clock-3: **Durada aproximada:** 50–60 min  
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

Convertir US1 en el **servidor DHCP** de la Host-Only (només reserves per MAC, tal com diu l'esquema) i en la **passarel·la** de les altres màquines, tot **per provisió**. Al final, US2–US4 tenen la seva IP reservada, surten a Internet a través d'US1 i ho comprovem amb el registre del DHCP i amb `tcpdump`.

## Què necessites

- El projecte `pr1-demo` de la demo 4, amb les quatre màquines aixecades.
- Els noms de les interfícies d'US1 (pas 6 de la demo 4). Aquí: `enp0s3` NAT, `enp0s8` Host-Only.

## Passos

### Pas 1 · Els fitxers de configuració del DHCP

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text.

`provision/fitxers/us1/isc-dhcp-server` (sense extensió):

```text
INTERFACESv4="enp0s8"
INTERFACESv6=""
```

`provision/fitxers/us1/dhcpd.conf` (substitueix la X):

```text
# US1 · DHCP de la Host-Only · només reserves per MAC
option domain-name "xxx.yyy";
option domain-name-servers 192.168.6X.11;
default-lease-time 600;
max-lease-time 7200;
# Sense "authoritative": WS1 també fa DHCP a la Host-Only per als Windows

subnet 192.168.6X.0 netmask 255.255.255.0 {
  option routers 192.168.6X.11;
}

host us2 { hardware ethernet 08:00:27:00:00:12; fixed-address 192.168.6X.12; }
host us3 { hardware ethernet 08:00:27:00:00:13; fixed-address 192.168.6X.13; }
host us4 { hardware ethernet 08:00:27:00:00:14; fixed-address 192.168.6X.14; }
host ud1 { hardware ethernet <MAC_UD1>;         fixed-address 192.168.6X.30; }
```

<span class="etq etq-fa">Què fa</span> El primer fitxer diu a quina interfície escolta el servidor (només la Host-Only). El segon defineix la subxarxa **sense rang** (només respon a les MAC conegudes), la passarel·la i el DNS que rebran els clients (US1) i una reserva per màquina. `default-lease-time 600` (10 minuts) fa que a classe es vegin renovacions; en un servidor real es posaria més alt.

Per saber `<MAC_UD1>`: a UD1-DEMO, `ip -br link`, o a VirtualBox *Configuració → Xarxa → adaptador de la Host-Only → Avançat*. Si avui no faràs servir UD1, esborra la línia.

### Pas 2 · L'script d'US1

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text. Substitueix el contingut de `provision/us1.sh`:

```bash
#!/usr/bin/env bash
# US1 · DHCP (reserves MAC) i passarel·la
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
F=/vagrant/provision/fitxers/us1

# --- DHCP
apt-get install -y isc-dhcp-server
cp $F/isc-dhcp-server /etc/default/isc-dhcp-server
cp $F/dhcpd.conf /etc/dhcp/dhcpd.conf
dhcpd -t -cf /etc/dhcp/dhcpd.conf
systemctl enable isc-dhcp-server
systemctl restart isc-dhcp-server

# --- Passarel·la: reenviament + emmascarament per la NAT (enp0s3)
echo 'net.ipv4.ip_forward=1' > /etc/sysctl.d/90-pr1-router.conf
sysctl --system > /dev/null
iptables -t nat -C POSTROUTING -o enp0s3 -j MASQUERADE 2>/dev/null || \
  iptables -t nat -A POSTROUTING -o enp0s3 -j MASQUERADE
apt-get install -y iptables-persistent
netfilter-persistent save

echo "[us1] dhcp: $(systemctl is-active isc-dhcp-server) · ip_forward: $(cat /proc/sys/net/ipv4/ip_forward)"
```

<span class="etq etq-fa">Què fa (bloc a bloc)</span> 

- `F=...`: la carpeta dels fitxers, vista des de dins de la VM.
- `dhcpd -t -cf`: **comprova la sintaxi** abans d'engegar; si hi ha un error, `set -e` atura l'script i Vagrant t'ho mostra.
- `systemctl enable` + `restart`: l'habilita per a les arrencades i l'engega ara amb la configuració nova.
- `ip_forward=1` al fitxer de `/etc/sysctl.d/`: el nucli passa paquets entre interfícies, també després d'un reinici. `sysctl --system` ho aplica ara.
- `iptables -C ... || iptables -A ...`: afegeix la regla d'emmascarament **només si no hi és** (`-C` comprova), perquè si reprovisionem no es dupliqui.
- `iptables-persistent` + `netfilter-persistent save`: desa les regles perquè es carreguin a l'arrencada.

### Pas 3 · Provisionar US1

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal, dins de `pr1-demo`.

```bash
vagrant provision us1 --provision-with serveis
```

<span class="etq etq-fa">Què fa</span> Executa **només** la provisió anomenada `serveis` d'US1 (la `base` ja es va fer).

<span class="etq etq-veure">Què has de veure</span> Al final, `[us1] dhcp: active · ip_forward: 1`.

<span class="etq etq-falla">Si no surt</span> Si `dhcpd -t` dona error, Vagrant mostra la línia del `dhcpd.conf` que falla (sovint un `;` o una `}` que falta). Corregeix-la al portàtil i torna a executar l'ordre. Si `isc-dhcp-server` no arrenca, mira-ho: `vagrant ssh us1 -c "journalctl -u isc-dhcp-server -n 20 --no-pager"`. El motiu més habitual és que la interfície de `INTERFACESv4` no té IP o no es diu així.

### Pas 4 · El servei i el seu procés

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** `vagrant ssh us1`.

```bash
systemctl status isc-dhcp-server --no-pager
ps -o pid,ppid,user,cmd -C dhcpd
sudo ss -ulpn | grep ':67'
```

<span class="etq etq-fa">Què fa</span> Estat del servei, el procés `dhcpd` amb el seu usuari, i el port 67/UDP on escolta.

<span class="etq etq-veure">Què has de veure</span> `active (running)`, el procés `dhcpd` amb usuari **`dhcpd`** (no root) i escoltant al port 67. Deixa aquest terminal obert.

### Pas 5 · Fer que US2–US4 demanin adreça

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text.

Crea `provision/client-ho.sh`:

```bash
#!/usr/bin/env bash
# US2-US4 · la Host-Only per DHCP (reserva a US1) i US1 com a passarel·la preferida
set -euo pipefail
cat > /etc/netplan/60-pr1.yaml <<'EOF'
network:
  version: 2
  ethernets:
    enp0s8:
      dhcp4: true
      dhcp4-overrides:
        route-metric: 50
EOF
chmod 600 /etc/netplan/60-pr1.yaml
netplan apply
sleep 5
echo "[$(hostname)] $(ip -4 -br address show enp0s8)"
```

I al Vagrantfile, dins del bucle d'US2–US4, **entre** la provisió `base` i la `serveis`, afegeix:

```ruby
      m.vm.provision "xarxa", type: "shell", path: "provision/client-ho.sh"
```

<span class="etq etq-fa">Què fa</span> Escriu un fitxer de netplan propi que posa la Host-Only (`enp0s8`) en DHCP i dona a la seva ruta per defecte la **mètrica 50**, més preferent que la de la NAT (100). Així el trànsit cap a Internet surt per US1. No toca la NAT: `vagrant ssh` continua funcionant.

### Pas 6 · Aplicar-ho i mirar el registre del DHCP en directe

<span class="etq etq-maquina">Màquina</span> Dos terminals. **Eina:** al primer, `vagrant ssh us1`; al segon, el terminal del portàtil.

Al **primer** terminal (US1):

```bash
sudo journalctl -u isc-dhcp-server -f
```

Al **segon** terminal (portàtil):

```bash
vagrant provision us2 --provision-with xarxa
vagrant provision us3 --provision-with xarxa
vagrant provision us4 --provision-with xarxa
```

<span class="etq etq-fa">Què fa</span> `journalctl -f` segueix el registre en directe. Al portàtil, s'executa la provisió nova a cada màquina.

<span class="etq etq-veure">Què has de veure</span> Al registre d'US1, per a cada màquina, la seqüència **DHCPDISCOVER → DHCPOFFER → DHCPREQUEST → DHCPACK** amb la MAC `08:00:27:00:00:1N` i la IP `192.168.6X.1N`. Al portàtil, `[us2] enp0s8 UP 192.168.6X.12/24`, etc. Atura el `journalctl` amb Ctrl + C.

<span class="etq etq-falla">Si no surt</span> Si no arriba cap DHCPDISCOVER, comprova que US2 i US1 són a la **mateixa** Host-Only (VirtualBox → adaptador 2 de cada VM). Si arriba però no hi ha OFFER, la MAC del `dhcpd.conf` no coincideix amb la de la VM (`vagrant ssh us2 -c "ip -br link"`). Si surt *no free leases*, és el mateix: MAC desconeguda.

### Pas 7 · Comprovar la passarel·la des d'US2

<span class="etq etq-maquina">Màquina</span> US2-DEMO. **Eina:** `vagrant ssh us2`.

```bash
ip route
ip route get 1.1.1.1
tracepath -n -m 3 1.1.1.1
ping -c2 deb.debian.org
```

<span class="etq etq-fa">Què fa</span> Mostra la taula de rutes, quina ruta faria servir per anar a 1.1.1.1, els primers salts cap a Internet i una prova de connectivitat.

<span class="etq etq-veure">Què has de veure</span> Dues rutes `default`: una **via 192.168.6X.11 dev enp0s8 metric 50** i una via 10.0.2.2 (NAT) amb metric 100. `ip route get` tria la de **US1**. El primer salt del `tracepath` és **192.168.6X.11**. El ping respon.

Mentrestant, a US1:

```bash
sudo iptables -t nat -L POSTROUTING -n -v
```

<span class="etq etq-veure">Què has de veure</span> Els comptadors (`pkts`, `bytes`) de la regla MASQUERADE **pugen** quan US2 fa ping.

<span class="etq etq-falla">Si no surt</span> Si `ip route get` encara diu 10.0.2.2, a US2 fes `sudo netplan apply` i torna-ho a mirar. Si tracepath s'atura a US1, a US1 `cat /proc/sys/net/ipv4/ip_forward` ha de ser 1.

### Pas 8 · Veure els paquets (opcional, molt visual)

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** `vagrant ssh us1`.

```bash
sudo tcpdump -ni enp0s8 port 67 or port 68
```

Al portàtil, en un altre terminal: `vagrant ssh us3 -c "sudo networkctl renew enp0s8"`.

<span class="etq etq-fa">Què fa</span> Captura els paquets DHCP de la Host-Only; `networkctl renew` fa que US3 renovi l'adreça.

<span class="etq etq-veure">Què has de veure</span> Les línies `BOOTP/DHCP, Request from 08:00:27:00:00:13` i `Reply`. Atura amb Ctrl + C.

### Pas 9 · La prova de foc: sobreviu a un reinici?

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal.

```bash
vagrant reload us1 us2
vagrant ssh us1 -c "systemctl is-enabled isc-dhcp-server; systemctl is-active isc-dhcp-server; cat /proc/sys/net/ipv4/ip_forward; sudo iptables -t nat -S POSTROUTING"
vagrant ssh us1 -c "systemd-analyze critical-chain isc-dhcp-server.service"
vagrant ssh us2 -c "ip -4 -br address show enp0s8; ip route get 1.1.1.1"
```

<span class="etq etq-fa">Què fa</span> Reinicia US1 i US2 i comprova que el DHCP està habilitat i actiu, que el reenviament i la regla d'emmascarament hi són (s'han recarregat sols) i que US2 torna a tenir la seva IP i la seva ruta. `critical-chain` mostra què ha esperat el DHCP per arrencar.

<span class="etq etq-veure">Què has de veure</span> `enabled`, `active`, `1`, la regla `-A POSTROUTING -o enp0s3 -j MASQUERADE` i, a US2, 192.168.6X.12 i `via 192.168.6X.11`. A `critical-chain`, el DHCP espera la xarxa (`network-online.target` o `network.target`).

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. Fitxers del DHCP a `provision/fitxers/us1/` i `us1.sh` nou (passos 1–2).
2. DHCP actiu a US1 (passos 3–4): `vagrant ssh us1 -c "systemctl is-active isc-dhcp-server"`.
3. Provisió `xarxa` al Vagrantfile i aplicada (passos 5–6): `vagrant ssh us2 -c "ip -br a show enp0s8"` dona la .12.
4. US2 surt per US1 (pas 7): `vagrant ssh us2 -c "ip route get 1.1.1.1"`.
5. Tot persisteix després del `reload` (pas 9).

## Què han d'entendre els alumnes

- Un DHCP sense rang i amb reserves només respon a les MAC conegudes: per això pot conviure amb el de WS1.
- La seqüència DISCOVER/OFFER/REQUEST/ACK és l'evidència del DHCP (g.2).
- Ser passarel·la vol dir dues coses: reenviar (`ip_forward`) i emmascarar (MASQUERADE), i totes dues han de ser persistents.
- Les altres màquines depenen d'US1 per tenir adreça i per sortir a Internet (i.2).

## Riscos i mitigació

- Mai poses `INTERFACESv4` a la interfície Bridge: donaries adreces a la xarxa de l'aula.
- No toquis la configuració de la NAT de les VM (enp0s3): perdries `vagrant ssh`.

## Si alguna cosa falla

| Símptoma | Què fer |
|---|---|
| `isc-dhcp-server` no arrenca: *Not configured to listen on any interfaces* | `INTERFACESv4` amb un nom d'interfície que no existeix: revisa `ip -br a` |
| DHCPDISCOVER sense resposta | MAC diferent a `dhcpd.conf`, o el DHCP de VirtualBox respon abans (desactiva'l, demo 4 pas 5) |
| US2 té IP però no surt a Internet | `ip_forward` a 0 o falta la regla MASQUERADE a US1 |
| Després de `netplan apply`, avís *Permissions for /etc/netplan/60-pr1.yaml are too open* | Falta el `chmod 600` |
