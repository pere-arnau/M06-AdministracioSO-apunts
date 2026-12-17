# Demo 4 · El Vagrantfile del PR1: quatre màquines i les seves xarxes

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** d.2 · i.1 · i.2  
    :lucide-clock-3: **Durada aproximada:** 50–60 min  
    :lucide-calendar: **Sessió 2 · Vagrant (1)**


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

Muntar l'**esquelet** del projecte Vagrant del PR1: la carpeta amb els scripts, el Vagrantfile amb US1–US4 i les seves xarxes (NAT, Host-Only, Interna i Bridge), una provisió comuna i un primer servei real (Apache + MariaDB + PHP a US3). Al final, l'alumnat ha de veure que US2–US4 **encara no tenen IP a la Host-Only**: la hi donarà el DHCP d'US1 a la demo 5. Aquesta és la primera dependència entre màquines.

## Què necessites

- La box `pr1/ubuntu-server` registrada (demo 3, pas 2).
- Uns 8 GB de RAM lliures al portàtil per a les quatre VM (US1 amb 1,5 GB i les altres amb 1 GB). Si no en tens tants, a la demo pots aixecar només US1 i US3.

## Passos

### Pas 1 · Crear la carpeta del projecte

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal del portàtil.

```bash
mkdir pr1-demo
cd pr1-demo
mkdir -p provision/fitxers/us1 provision/fitxers/us2 provision/fitxers/us3 provision/fitxers/us4
```

<span class="etq etq-fa">Què fa</span> Crea la carpeta del projecte i, dins, `provision/` per als scripts i `provision/fitxers/usN/` per als fitxers de configuració de cada màquina.

<span class="etq etq-veure">Què has de veure</span> Amb `dir` (Windows) o `ls -R` (Linux/macOS), l'estructura de carpetes.

### Pas 2 · El Vagrantfile

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text. Crea `pr1-demo/Vagrantfile`:

```ruby
# -*- mode: ruby -*-
# PR1 · M06 · RA2 · Vagrantfile de la demo (grup X)
GRUP = 0                                   # <- número de grup (X)
HO   = "192.168.6#{GRUP}"                  # Host-Only 192.168.6X.0/24
INT  = "192.168.15#{GRUP}"                 # Interna   192.168.15X.0/24
INTNET = "pr1-interna-#{GRUP}"

Vagrant.configure("2") do |config|
  config.vm.box = "pr1/ubuntu-server"

  # ---------------- US1 · DHCP, DNS primari, web, passarel·la (IP fixa)
  config.vm.define "us1", primary: true do |m|
    m.vm.hostname = "us1"
    m.vm.network "private_network", ip: "#{HO}.11", netmask: "255.255.255.0"
    m.vm.network "private_network", ip: "#{INT}.11", netmask: "255.255.255.0", virtualbox__intnet: INTNET
    m.vm.network "public_network", auto_config: false
    m.vm.provider "virtualbox" do |vb|
      vb.name = "US1-G#{GRUP}"
      vb.memory = 1536
      vb.cpus = 2
    end
    m.vm.provision "base", type: "shell", path: "provision/comu.sh"
    m.vm.provision "serveis", type: "shell", path: "provision/us1.sh", args: [GRUP]
  end

  # ---------------- US2, US3, US4 · IP per reserva MAC al DHCP d'US1
  { "us2" => 12, "us3" => 13, "us4" => 14 }.each do |nom, n|
    config.vm.define nom do |m|
      m.vm.hostname = nom
      m.vm.network "private_network", ip: "#{HO}.#{n}", mac: format("0800270000%02d", n), auto_config: false
      m.vm.network "private_network", ip: "#{INT}.#{n}", netmask: "255.255.255.0", virtualbox__intnet: INTNET
      m.vm.provider "virtualbox" do |vb|
        vb.name = "#{nom.upcase}-G#{GRUP}"
        vb.memory = 1024
        vb.cpus = 1
      end
      m.vm.provision "base", type: "shell", path: "provision/comu.sh"
      m.vm.provision "serveis", type: "shell", path: "provision/#{nom}.sh", args: [GRUP]
    end
  end
end
```

<span class="etq etq-fa">Què fa (explica-ho a la pissarra)</span> 

- Les tres primeres variables fan que tot el fitxer s'adapti al número de grup.
- **US1** té IP fixa a la Host-Only (`.11`) i a la Interna, i un adaptador **Bridge** sense IP (`auto_config: false`) que farà servir per sortir a l'aula. És la primera perquè **les altres en depenen**.
- **US2–US4** es defineixen amb un bucle. A la Host-Only porten una **MAC fixa** (`080027000012`, `...13`, `...14`: el `format` escriu el número amb dos dígits) i `auto_config: false`: Vagrant connecta l'adaptador a la xarxa però **no hi posa IP**. La IP `#{HO}.#{n}` només serveix perquè Vagrant sàpiga **a quina** Host-Only connectar-lo.
- Cada màquina té dues provisions amb nom: `base` (comuna) i `serveis` (la seva).

```bash
vagrant validate
```

<span class="etq etq-veure">Què has de veure</span> `Vagrantfile validated successfully.` (Encara falten els scripts, però `validate` no ho comprova.)

### Pas 3 · Els scripts de provisió

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text. Crea aquests fitxers dins de `pr1-demo/provision/`. **Important a Windows:** desa'ls amb finals de línia **LF** (a VS Code, a baix a la dreta, canvia `CRLF` per `LF`). Amb `CRLF`, bash dona errors estranys com `$'\r': command not found`.

`provision/comu.sh` (totes les màquines):

```bash
#!/usr/bin/env bash
# Provisió comuna: paquets bàsics i zona horària
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y curl dnsutils net-tools tcpdump psmisc traceroute
timedatectl set-timezone Europe/Madrid
echo "[comu] $(hostname) preparada"
```

`provision/us3.sh` (el primer servei real: LAMP):

```bash
#!/usr/bin/env bash
# US3 · Apache2 + MariaDB + PHP (phpinfo)
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get install -y apache2 mariadb-server php libapache2-mod-php php-mysql
echo '<?php phpinfo();' > /var/www/html/info.php
systemctl enable --now apache2 mariadb
echo "[us3] apache2: $(systemctl is-active apache2) · mariadb: $(systemctl is-active mariadb)"
```

`provision/us1.sh`, `provision/us2.sh` i `provision/us4.sh` (de moment, buits; els omplirem a les demos 5, 6 i 7):

```bash
#!/usr/bin/env bash
set -euo pipefail
echo "[$(hostname)] encara sense serveis"
```

<span class="etq etq-fa">Què fa</span> `set -euo pipefail` atura l'script al primer error (si no, continuaria i no te n'adonaries). `DEBIAN_FRONTEND=noninteractive` evita que `apt` faci preguntes. L'últim `echo` de cada script és una línia de control que veuràs a la sortida de `vagrant up`.

### Pas 4 · Aixecar-ho tot

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal, dins de `pr1-demo`.

```bash
vagrant up
```

Triga uns minuts (quatre VM). Vagrant et preguntarà **quina interfície fer servir per al Bridge d'US1**: tria la targeta de xarxa del portàtil connectada a l'aula (la Wi-Fi o la Ethernet que tingui IP).

<span class="etq etq-veure">Què has de veure</span> Les màquines s'aixequen **en ordre** (us1, us2, us3, us4), cadascuna amb les línies `[comu] ... preparada` i la seva línia de serveis. A US3: `[us3] apache2: active · mariadb: active`.

<span class="etq etq-falla">Si no surt</span> Si una provisió falla, Vagrant s'atura i ensenya la línia de l'error. Corregeix l'script i fes `vagrant provision <màquina>` (no cal tornar a començar).

### Pas 5 · Les xarxes a VirtualBox i el DHCP de VirtualBox

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** VirtualBox i terminal.

1. A VirtualBox, selecciona `US1-G0` → *Configuració → Xarxa*: adaptador 1 **NAT**, 2 **Adaptador només amfitrió**, 3 **Xarxa interna** (`pr1-interna-0`), 4 **Adaptador pont**. Selecciona `US2-G0`: adaptador 2 a la mateixa Host-Only i, a *Avançat*, l'adreça MAC `080027000012`.
2. La xarxa Host-Only **no pot tenir el DHCP de VirtualBox activat** (US1 serà el DHCP):

```bash
VBoxManage list hostonlyifs
VBoxManage list dhcpservers
```

Si a `dhcpservers` n'hi ha un amb `Enabled: Yes` per a la Host-Only de la 192.168.6X.0 (el `NetworkName` acaba amb el nom de l'adaptador, p. ex. `vboxnet0` o `VirtualBox Host-Only Ethernet Adapter #2`):

```bash
VBoxManage dhcpserver modify --interface="<NOM_ADAPTADOR_HOSTONLY>" --disable
```

<span class="etq etq-fa">Què fa</span> `list hostonlyifs` llista les xarxes Host-Only del portàtil (nom i IP); `list dhcpservers`, els servidors DHCP interns de VirtualBox; `dhcpserver modify ... --disable` en desactiva un.

<span class="etq etq-grafic">Alternativa gràfica</span> *VirtualBox → Fitxer → Eines → Gestor de xarxa → Xarxes només amfitrió* → la xarxa 192.168.6X.1 → pestanya **Servidor DHCP** → desmarca *Habilita el servidor*.

<span class="etq etq-veure">Què has de veure</span> La Host-Only amb `IPAddress: 192.168.6X.1` i el seu DHCP `Enabled: No` (o inexistent).

### Pas 6 · Mirar dins: qui té IP i qui no

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal.

```bash
vagrant status
vagrant ssh us1 -c "ip -br address"
vagrant ssh us3 -c "ip -br address; ip -br link"
vagrant ssh us3 -c "curl -s http://localhost/info.php | grep -o 'PHP Version [0-9.]*' | head -1"
```

<span class="etq etq-fa">Què fa</span> Mostra l'estat de les quatre màquines, les interfícies d'US1 i d'US3 (adreces i MAC) i comprova el phpinfo d'US3 des de dins.

<span class="etq etq-veure">Què has de veure</span> 

- US1: `enp0s8` amb **192.168.6X.11**, `enp0s9` amb 192.168.15X.11 i `enp0s10` sense IP (Bridge).
- US3: `enp0s8` **sense IP a la Host-Only** però amb la MAC `08:00:27:00:00:13` (a `ip -br link`), i `enp0s9` amb 192.168.15X.13.
- La versió de PHP.

Pregunta a la classe: **per què US3 no té IP a la Host-Only?** (Perquè l'ha de donar el DHCP d'US1, que encara no existeix.) Aquesta és la primera fila de la matriu de dependències de l'i.2.

<span class="etq etq-falla">Si no surt</span> Si els noms de les interfícies no són `enp0s3/8/9/10`, no passa res: fes servir els que surtin, però apunta'ls, perquè els necessitaràs a les demos següents.

### Pas 7 · Comença la fitxa de l'i.1

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal.

```bash
vagrant ssh us3 -c "for s in apache2 mariadb; do echo \$s: PID \$(systemctl show -p MainPID --value \$s) \$(systemctl is-enabled \$s); done"
vagrant ssh us3 -c "sudo ss -tlpn | grep -E ':80|:3306'"
```

<span class="etq etq-fa">Què fa</span> Per a cada servei d'US3, el PID principal i si està habilitat; després, els ports on escolten (80 Apache, 3306 MariaDB) i el procés de cada port.

<span class="etq etq-veure">Què has de veure</span> Dues files de la fitxa de l'i.1: servei, PID, `enabled`, port i procés. Remarca que **MariaDB escolta només a 127.0.0.1**: és el comportament per defecte i és segur.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. Carpeta i Vagrantfile (passos 1–2): `vagrant validate` dins de `pr1-demo`.
2. Les quatre màquines aixecades (pas 4): `vagrant status`.
3. DHCP de VirtualBox desactivat a la Host-Only (pas 5): `VBoxManage list dhcpservers`.
4. US3 amb el LAMP en marxa (pas 6).

## Què han d'entendre els alumnes

- Un sol Vagrantfile descriu les quatre màquines; l'ordre d'escriptura és l'ordre d'arrencada.
- La Host-Only la fan servir totes; la MAC fixa és la clau de la reserva DHCP.
- US2–US4 depenen d'US1 per tenir adreça: és una dependència real que cal documentar.
- Cada script acaba habilitant (`enable --now`) els seus serveis.

## Riscos i mitigació

- Finals de línia CRLF als scripts (Windows): `$'\r': command not found`.
- Un DHCP de VirtualBox actiu a la Host-Only donaria adreces que no toquen.
- Pocs recursos al portàtil: aixeca les màquines d'una en una (`vagrant up us1`, `vagrant up us3`...).

## Si alguna cosa falla

| Símptoma | Què fer |
|---|---|
| `$'\r': command not found` | Converteix els scripts a LF i `vagrant provision <màquina>` |
| `vagrant up` pregunta pel Bridge cada vegada | Afegeix `bridge: "<nom exacte de la targeta>"` a la línia `public_network` |
| Una VM no arrenca per falta de memòria | Baixa `vb.memory` o aixeca menys màquines |
| `info.php` mostra el codi en lloc de la pàgina | Falta `libapache2-mod-php`: revisa la línia d'`apt-get` d'`us3.sh` |
