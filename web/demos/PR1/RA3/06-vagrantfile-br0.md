# Demo 6 · Vagrantfile general: quatre màquines, quatre xarxes i el pont br0

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** d.1 · I.1 (i la capa 1 d'I.2)  
    :lucide-clock-3: **Durada aproximada:** 75–90 min  
    :lucide-calendar: **Sessió 5 · Vagrant**


!!! warning "Avís"
    Les ordres d'aquesta demo s'han contrastat amb la documentació oficial, però **no s'han provat al laboratori**. Fes-la sencera una vegada abans de la classe, amb el teu portàtil, i apunta qualsevol diferència.

## Valors d'aquesta demo

Substitueix-los pels del teu laboratori abans de començar. Al text, el que has de canviar va entre `< >` o porta una **X**.

| Element | Valor de la demo | Comentari |
|---|---|---|
| Número de grup (X) | `0` per al laboratori del professor | Host-Only **192.168.6X.0/24** (aquí 192.168.60.0) i interna **192.168.15X.0/24** (aquí 192.168.150.0) |
| Número d'alumne (k) | `1` | Bloc de la xarxa interna: .11–.14 per a l'alumne 1 |
| Portàtil (adaptador Host-Only) | `192.168.6X.1` | La posa VirtualBox: cap VM la fa servir |
| US1-DEMO | `192.168.6X.11` (Host-Only) · `192.168.15X.11` (br0) | DHCP, DNS, gateway, controlador Ansible |
| US2-DEMO · US3-DEMO · US4-DEMO | `.12` · `.13` · `.14` (Host-Only, per reserva) · `192.168.15X.12–14` (interna) | MAC Host-Only `08:00:27:00:00:12` · `:13` · `:14` |
| Zona DNS d'US1 | `xxx.yyy` *[FICTÍCIA]* | El domini propi de cada alumne |
| Carpeta del projecte Vagrant | `pr1-ra3` | Al portàtil del professor |
| Box | `pr1/ubuntu-server` | La box de l'institut (RA2, demo 3) |
| Targeta RJ45 del portàtil | `<TARGETA_RJ45>` | `VBoxManage list bridgedifs` → camp `Name` |
| Node Proxmox | `https://<IP_PROXMOX>:8006` | El node del grup (o el del professor) |
| TrueNAS | `<IP_TRUENAS>` · exportació `/mnt/<pool>/BackUps` | Recurs NFS de còpies (RA6) |

<span class="etq etq-seguretat">Seguretat del laboratori</span> Les demos de Vagrant es fan amb xarxes Host-Only i internes. El pont br0 surt pel cable del portàtil: **connecta'l al switch del grup, mai a la xarxa de l'aula** sense haver comprovat que el DHCP d'US1 només escolta a la Host-Only.

## Com obrir les eines

- **Terminal del portàtil (on hi ha Vagrant):** a Windows, botó dret a Inici → *Terminal* o *Windows PowerShell* (no cal administrador). A Linux o macOS, l'aplicació *Terminal*. Les ordres `vagrant` s'executen **dins de la carpeta del projecte** (`cd pr1-ra3`).
- **Terminal d'una VM de Vagrant:** des del terminal del portàtil, dins de la carpeta del projecte, `vagrant ssh us1` (o us2, us3, us4). El prompt canvia a `vagrant@us1:~$`. Per sortir, `exit`. Les ordres amb `sudo` no demanen contrasenya.
- **Usuari d'Ansible dins d'US1:** `sudo -iu ansible`. El prompt canvia a `ansible@us1:~$`. Per tornar, `exit`.
- **Editor de text dins d'una VM:** `sudo nano <fitxer>`. Desar: Ctrl + O i Enter. Sortir: Ctrl + X.
- **Editor de text al portàtil:** el Bloc de notes, VS Code o el que facis servir. Desa els fitxers `.sh` amb finals de línia **LF** (a VS Code, a baix a la dreta: *CRLF* → *LF*): amb CRLF els scripts fallen a Linux.
- **Shell del node Proxmox:** navegador → `https://<IP_PROXMOX>:8006` → selecciona el node → botó **>_ Shell**. També `ssh root@<IP_PROXMOX>`.
- **PowerShell com a administrador (Windows Server):** botó dret a Inici → *Terminal (administrador)*.

## Objectiu

Crear des de zero un projecte Vagrant **complet i autònom** amb US1–US4, les quatre xarxes de l'esquema (NAT, Host-Only, Interna i Bridge RJ45) i el **pont br0** a US1, amb la **capa 1** de provisió: xarxa, passarel·la i DHCP per reserva. Les demos 7, 8 i 9 hi afegiran Ansible i els serveis.

Aquesta demo **no depèn** de les demos de la RA2: tots els fitxers que calen són aquí. Només cal la box.

## Què necessites

- VirtualBox i Vagrant al portàtil, i la box registrada: `vagrant box list` ha de mostrar `pr1/ubuntu-server` (RA2, demo 3).
- 8 GB de RAM lliures (les quatre VM fan 6 GB).
- Un **cable** de xarxa del portàtil a un switch (el del grup o un de petit sobre la taula). Sense cable, br0 funciona igual, però no arribaràs al Proxmox.
- Un editor que desi amb finals de línia **LF** (VS Code: a baix a la dreta).

### Pas 1 · El nom de la targeta RJ45

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal del portàtil.

```bash
VBoxManage list bridgedifs | grep "^Name"
```

A Windows, si `VBoxManage` no es troba:

```powershell
& "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe" list bridgedifs | Select-String "^Name"
```

<span class="etq etq-fa">Què fa</span> Llista les targetes del portàtil que VirtualBox pot fer servir en mode Bridge.

<span class="etq etq-veure">Què has de veure</span> Una línia per targeta, per exemple `Name: Realtek PCIe GbE Family Controller` (Windows) o `Name: enp2s0` (Linux). **Copia exactament** el nom de la targeta amb cable (no la Wi-Fi): és `<TARGETA_RJ45>`.

### Pas 2 · L'estructura del projecte

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal del portàtil.

```bash
mkdir pr1-ra3
cd pr1-ra3
mkdir -p provision/fitxers/us1 provision/fitxers/us2 provision/fitxers/us3 provision/fitxers/us4 ansible/fitxers
```

<span class="etq etq-veure">Què has de veure</span> La carpeta `pr1-ra3` amb `provision` i `ansible` a dins. A partir d'ara, **totes les ordres `vagrant` es fan dins de `pr1-ra3`**.

### Pas 3 · El Vagrantfile

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text.

Crea el fitxer `pr1-ra3/Vagrantfile` (sense extensió) amb el contingut de la guia de l'alumnat, pàgina **I.1, apartat *El Vagrantfile complet***, amb aquests canvis:

1. `GRUP = 0`, `ALUMNE = 1` i `BRIDGE = "<TARGETA_RJ45>"` (el nom del pas 1, entre cometes).
2. **Comenta** (posa `#` al davant) les línies de la capa 2, que farem a la demo 7: la línia `m.vm.provision "ansible-client" ...` i el bloc de `controlador` i `desplegament` (de `if mq[:nom] == "us1"` fins al seu `end`, **el segon `if`**).

Després:

```bash
vagrant validate
```

<span class="etq etq-veure">Què has de veure</span> `Vagrantfile validated successfully.`

<span class="etq etq-falla">Si no surt</span> L'error diu la línia. El més habitual: un `end` que sobra o falta en comentar el bloc, o cometes tipogràfiques copiades d'un PDF.

Explica el fitxer a la classe de dalt a baix: variables, bucle de les quatre màquines, xarxes d'US1 (Host-Only fixa, Interna i Bridge sense configurar, perquè seran de br0), xarxes d'US2–US4 (Host-Only amb MAC fixa i sense IP: la donarà el DHCP), recursos, mode promiscu de les targetes 3 i 4 d'US1 i provisions.

### Pas 4 · Els scripts comuns

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text.

`provision/comu.sh`:

```bash
#!/usr/bin/env bash
# Base comuna de les quatre màquines (capa 1)
set -e
timedatectl set-timezone Europe/Madrid
export DEBIAN_FRONTEND=noninteractive
apt-get update -q
apt-get install -y -q curl dnsutils net-tools
```

`provision/client-xarxa.sh` (US2–US4):

```bash
#!/usr/bin/env bash
# US2-US4: la Host-Only (enp0s8) per DHCP (reserva a US1), amb US1 com a passarel·la preferida
set -e
cat > /etc/netplan/60-pr1.yaml <<'YAML'
network:
  version: 2
  ethernets:
    enp0s8:
      dhcp4: true
      dhcp4-overrides:
        route-metric: 50
YAML
chmod 600 /etc/netplan/60-pr1.yaml
netplan apply
sleep 8
echo "[$(hostname)] $(ip -4 -br address show enp0s8)"
```

<span class="etq etq-fa">Què fa</span> `comu.sh` posa la zona horària i les eines bàsiques. `client-xarxa.sh` fa que la Host-Only de cada client demani la IP per **DHCP** (la reserva d'US1) i faci servir US1 de passarel·la (mètrica 50, més prioritària que la NAT).

### Pas 5 · Els fitxers d'US1: pont, passarel·la i DHCP

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text.

`provision/fitxers/us1/60-br0.yaml`:

```yaml
network:
  version: 2
  ethernets:
    enp0s9:  { dhcp4: false }
    enp0s10: { dhcp4: false }
  bridges:
    br0:
      interfaces: [enp0s9, enp0s10]
      addresses: [192.168.150.11/24]
      parameters:
        stp: false
        forward-delay: 0
```

`provision/fitxers/us1/dhcpd.conf`:

```text
# US1 · DHCP de la Host-Only · només reserves per MAC (cap rang dinàmic, sense authoritative)
option domain-name "xxx.yyy";
option domain-name-servers 192.168.60.11;
default-lease-time 3600;
max-lease-time 7200;

subnet 192.168.60.0 netmask 255.255.255.0 {
  option routers 192.168.60.11;
}
host us2 { hardware ethernet 08:00:27:00:00:12; fixed-address 192.168.60.12; }
host us3 { hardware ethernet 08:00:27:00:00:13; fixed-address 192.168.60.13; }
host us4 { hardware ethernet 08:00:27:00:00:14; fixed-address 192.168.60.14; }
```

`provision/us1-xarxa.sh`:

```bash
#!/usr/bin/env bash
# US1 (capa 1): pont br0, passarel·la i DHCP de la Host-Only
set -e
export DEBIAN_FRONTEND=noninteractive
F=/vagrant/provision/fitxers/us1
# 1) Pont br0 entre la Interna (enp0s9) i el Bridge RJ45 (enp0s10)
install -m 600 $F/60-br0.yaml /etc/netplan/60-br0.yaml
netplan generate && netplan apply
sleep 5
# 2) Passarel·la: reenviament i emmascarament cap a la NAT (idempotent: -C abans de -A)
echo "net.ipv4.ip_forward=1" > /etc/sysctl.d/99-pr1-router.conf
sysctl -q --system
apt-get install -y -q iptables-persistent isc-dhcp-server
iptables -t nat -C POSTROUTING -o enp0s3 -j MASQUERADE 2>/dev/null || iptables -t nat -A POSTROUTING -o enp0s3 -j MASQUERADE
netfilter-persistent save
# 3) DHCP: només a la Host-Only (enp0s8) i només reserves
install -m 644 $F/dhcpd.conf /etc/dhcp/dhcpd.conf
echo 'INTERFACESv4="enp0s8"' > /etc/default/isc-dhcp-server
dhcpd -t -cf /etc/dhcp/dhcpd.conf
systemctl enable isc-dhcp-server
systemctl restart isc-dhcp-server
echo "[us1] $(ip -4 -br address show br0)"
```

<span class="etq etq-fa">Què fa cada bloc</span> (1) copia el pont amb permisos **600** (netplan ho exigeix) i l'aplica; (2) fa d'US1 una passarel·la persistent; (3) instal·la el DHCP i el fa escoltar **només** a la Host-Only.

### Pas 6 · Aixecar US1 i comprovar br0

<span class="etq etq-maquina">Màquina</span> Portàtil i US1-DEMO. **Eina:** terminal del portàtil.

```bash
vagrant up us1
```

<span class="etq etq-veure">Què has de veure</span> Al final, `[us1] br0  UP  192.168.150.11/24`. Triga uns minuts la primera vegada.

<span class="etq etq-falla">Si no surt</span> Si Vagrant pregunta *Which interface should the network bridge to?*, el nom de `BRIDGE` no és exacte: tria la targeta amb cable i corregeix el Vagrantfile.

```bash
vagrant ssh us1
ip -br address
bridge link
systemctl is-active isc-dhcp-server
exit
```

<span class="etq etq-veure">Què has de veure</span> `enp0s8` amb 192.168.60.11; `enp0s9` i `enp0s10` **sense IP**; `br0` amb 192.168.150.11; a `bridge link`, `enp0s9` i `enp0s10` amb `master br0 state forwarding`; i `active`.

<span class="etq etq-falla">Si no surt</span> Si els noms de targeta no són `enp0s9`/`enp0s10`, corregeix `60-br0.yaml` amb els que mostra `ip -br address` i fes `vagrant provision us1 --provision-with xarxa`.

### Pas 7 · El DHCP de VirtualBox, apagat

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal del portàtil.

```bash
VBoxManage list hostonlyifs | grep -E "^Name|IPAddress|DHCP"
VBoxManage list dhcpservers
```

<span class="etq etq-fa">Què fa</span> Mostra les xarxes Host-Only i els servidors DHCP de VirtualBox.

<span class="etq etq-veure">Què has de veure</span> La Host-Only amb `IPAddress: 192.168.60.1` i `DHCP: Disabled`. Si a `dhcpservers` n'hi ha un **Enabled** per a aquesta xarxa, desactiva'l (amb el nom que mostra): `VBoxManage dhcpserver modify --network=<NetworkName> --disable`.

<span class="etq etq-grafic">Alternativa gràfica</span> VirtualBox → *Fitxer → Eines → Gestor de xarxa* → *Xarxes només amfitrió* → la xarxa 192.168.60.1 → pestanya *Servidor DHCP* → desmarca *Habilita el servidor*.

### Pas 8 · Aixecar US2–US4

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal del portàtil.

```bash
vagrant up
vagrant status
```

<span class="etq etq-fa">Què fa</span> Aixeca les màquines que falten, en ordre. Cada una demana la IP al DHCP d'US1.

<span class="etq etq-veure">Què has de veure</span> `[us2] enp0s8  UP  192.168.60.12/24` (i .13, .14) durant la provisió, i les quatre màquines `running (virtualbox)`.

Al registre d'US1, les reserves lliurades:

```bash
vagrant ssh us1 -c "journalctl -u isc-dhcp-server --no-pager | grep DHCPACK"
```

<span class="etq etq-veure">Què has de veure</span> `DHCPACK on 192.168.60.12 to 08:00:27:00:00:12`, i el mateix per a .13 i .14.

<span class="etq etq-falla">Si no surt</span> Si un client no té IP, compara la MAC: `vagrant ssh us2 -c "ip link show enp0s8"` ha de dir `08:00:27:00:00:12`.

### Pas 9 · Trànsit a través del pont

<span class="etq etq-maquina">Màquina</span> US2-DEMO. **Eina:** terminal.

```bash
vagrant ssh us2
ip -br address show enp0s9
ping -c2 192.168.150.11
ip route get 1.1.1.1
ping -c2 <IP_PROXMOX>
exit
```

<span class="etq etq-fa">Què fa</span> Mostra la IP d'US2 a la interna (192.168.150.12), fa ping a br0 d'US1 per la interna, mostra per on surt cap a Internet i, si el cable és connectat al switch del CPD, fa ping al Proxmox **a través de br0**.

<span class="etq etq-veure">Què has de veure</span> Respostes de 192.168.150.11; `via 192.168.60.11 dev enp0s8` (US1 és la passarel·la); i, amb cable, respostes del Proxmox.

<span class="etq etq-falla">Si no surt</span> US1 respon però el Proxmox no → el mode promiscu (`vagrant reload us1`), el cable o la targeta de `BRIDGE`.

### Pas 10 · La prova de d.1: refer una màquina des de zero

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal del portàtil.

```bash
vagrant ssh us3 -c "hostname; nproc; free -m | head -2"
vagrant destroy -f us4
vagrant up us4
vagrant ssh us4 -c "ip -4 -br address show enp0s8"
```

<span class="etq etq-fa">Què fa</span> Comprova que US3 té el nom, les CPU i la memòria del Vagrantfile; després **esborra US4 sencera** i la torna a crear.

<span class="etq etq-veure">Què has de veure</span> `us3`, `2`, uns 2000 MB; i US4 torna amb **la mateixa IP** (192.168.60.14), sense tocar res a mà. Explica que l'alumnat ho ha de fer amb **totes** les màquines (`vagrant destroy -f && vagrant up`).

### Pas 11 · Instantània per a les demos següents

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal del portàtil.

```bash
vagrant snapshot save capa1
vagrant snapshot list
```

<span class="etq etq-veure">Què has de veure</span> `capa1` a les quatre màquines. Si una demo posterior es complica, `vagrant snapshot restore capa1` torna aquí.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. `vagrant validate` → *validated successfully* → si no, pas 3.
2. `vagrant ssh us1 -c "bridge link"` mostra enp0s9 i enp0s10 dins de br0 → si no, passos 5–6.
3. `VBoxManage list dhcpservers` no té cap servidor actiu per a 192.168.60.0 → si no, pas 7.
4. `vagrant status` → quatre màquines *running* → si no, pas 8.
5. US2 té 192.168.60.12 i fa ping a 192.168.150.11 → si no, passos 8–9.
6. Existeix la instantània `capa1` → si no, pas 11.
