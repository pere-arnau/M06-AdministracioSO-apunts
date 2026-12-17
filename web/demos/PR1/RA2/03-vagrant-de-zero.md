# Demo 3 · Vagrant des de zero: la primera màquina

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** d.2 · i.1  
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

Que l'alumnat entengui **què fa Vagrant** abans de veure el Vagrantfile gran del PR1: una box, un Vagrantfile de deu línies, `vagrant up`, `vagrant ssh`, una xarxa Host-Only, una provisió que instal·la un servei, la diferència entre provisió *once* i *always*, les instantànies i el `destroy` + `up` que ho reprodueix tot.

## Què necessites

- Al portàtil del professor: **VirtualBox** i **Vagrant** instal·lats (darreres versions estables), amb el portàtil projectat.
- La box d'Ubuntu Server (`pr1-ubuntu-server.box`) penjada al **servidor en línia de l'institut**, amb la seva adreça (`<URL_BOX_INSTITUT>`). Vegeu el pas 0.
- Uns 3 GB lliures de disc.

## Passos

### Pas 0 · (Abans de classe) Aconseguir i guardar la box

> El registre públic de boxes de HashiCorp (**Vagrant Cloud / HCP Vagrant**) **tanca el 31/12/2026**. L'equip docent ha decidit **guardar la box al servidor en línia de l'institut**: es baixa una vegada, s'empaqueta en un fitxer i es penja allà. L'alumnat l'afegeix des d'aquesta adreça. **Fes-ho abans del 31/12/2026.**

<span class="etq etq-maquina">Màquina</span> El teu portàtil. **Eina:** terminal del portàtil.

```bash
vagrant box add ubuntu/jammy64 --provider virtualbox
vagrant box list
vagrant box repackage ubuntu/jammy64 virtualbox <VERSIO>
```

<span class="etq etq-fa">Què fa</span> 

- `vagrant box add ubuntu/jammy64`: baixa la box oficial d'Ubuntu 22.04 de Canonical per a VirtualBox (uns 600 MB).
- `vagrant box list`: llista les boxes que tens, amb la versió entre parèntesis. Apunta la versió = `<VERSIO>`.
- `vagrant box repackage NOM PROVIDER VERSIO`: crea el fitxer **`package.box`** a la carpeta on ets, amb la box que ja tens baixada.

Canvia el nom de `package.box` a `pr1-ubuntu-server.box` i **penja'l al servidor en línia de l'institut**. Apunta l'adreça de descàrrega directa (ha d'acabar en `.box` i baixar el fitxer, no una pàgina web): és `<URL_BOX_INSTITUT>`, i és la que donaràs a l'alumnat. Calcula'n també la suma SHA-256 perquè l'alumnat pugui comprovar que s'ha baixat bé: a Windows, `Get-FileHash pr1-ubuntu-server.box` (PowerShell); a Linux, `sha256sum pr1-ubuntu-server.box`. És `<SHA256_BOX>`. (Si preferiu una versió més nova d'Ubuntu, Canonical no publica boxes oficials després de la 22.04; una alternativa coneguda és `bento/ubuntu-24.04`, que es baixa i es guarda igual.)

<span class="etq etq-veure">Què has de veure</span> `package.box` d'uns 500–700 MB i, un cop penjat, que l'adreça `<URL_BOX_INSTITUT>` el descarrega des d'un navegador d'un altre equip.

### Pas 1 · Comprovar la instal·lació

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal del portàtil.

```bash
vagrant --version
VBoxManage --version
```

<span class="etq etq-fa">Què fa</span> Mostra la versió de Vagrant i de VirtualBox. A Windows, si `VBoxManage` no es troba, fes servir el camí complet: `& "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe" --version`.

<span class="etq etq-veure">Què has de veure</span> `Vagrant 2.x.x` i un número de versió de VirtualBox 7.x.

**Portàtil amb Linux o macOS:** VirtualBox només deixa crear xarxes Host-Only dins de 192.168.56.0/21 si no ho canvies. Per als grups amb X de 0 a 3 no cal res; per als altres:

```bash
sudo mkdir -p /etc/vbox
echo '* 192.168.0.0/16' | sudo tee /etc/vbox/networks.conf
```

### Pas 2 · Afegir la box des del servidor de l'institut

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal del portàtil.

```bash
vagrant box add --name pr1/ubuntu-server --checksum-type sha256 --checksum <SHA256_BOX> <URL_BOX_INSTITUT>
vagrant box list
```

<span class="etq etq-fa">Què fa</span> Vagrant baixa el fitxer de l'adreça de l'institut, comprova la suma SHA-256 (si no coincideix, s'atura) i registra la box amb el nom `pr1/ubuntu-server`. A partir d'ara, qualsevol Vagrantfile la pot fer servir amb aquest nom, sense tornar-la a baixar. És el mateix que farà l'alumnat a casa o a l'aula.

<span class="etq etq-falla">Si no surt</span> Si dona error de descàrrega, obre l'adreça en un navegador: si mostra una pàgina en lloc de baixar el fitxer, no és l'enllaç directe. Si ja tens el fitxer al disc, també el pots afegir amb `vagrant box add --name pr1/ubuntu-server pr1-ubuntu-server.box`.

<span class="etq etq-veure">Què has de veure</span> `pr1/ubuntu-server (virtualbox, 0)` a la llista.

### Pas 3 · El Vagrantfile mínim

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal i editor de text.

```bash
mkdir prova-vagrant
cd prova-vagrant
```

Crea el fitxer `Vagrantfile` (sense extensió) amb aquest contingut:

```ruby
Vagrant.configure("2") do |config|
  config.vm.box = "pr1/ubuntu-server"
  config.vm.define "prova" do |m|
    m.vm.hostname = "prova"
    m.vm.provider "virtualbox" do |vb|
      vb.name = "PROVA-VAGRANT"
      vb.memory = 1024
      vb.cpus = 1
    end
  end
end
```

```bash
vagrant validate
```

<span class="etq etq-fa">Què fa</span> `vagrant validate` comprova la sintaxi del fitxer. Explica cada línia: la box, el nom de la màquina, el nom que tindrà a VirtualBox, la memòria i les CPU.

<span class="etq etq-veure">Què has de veure</span> `Vagrantfile validated successfully.`

<span class="etq etq-falla">Si no surt</span> A Windows, comprova que el Bloc de notes no l'hagi desat com a `Vagrantfile.txt`: `dir` ha de mostrar `Vagrantfile` sense extensió.

### Pas 4 · Aixecar la màquina

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal, dins de `prova-vagrant`.

```bash
vagrant up
```

<span class="etq etq-fa">Què fa</span> Crea la VM a VirtualBox a partir de la box, la configura, l'engega, hi instal·la una clau SSH i comparteix la carpeta del projecte.

<span class="etq etq-veure">Què has de veure</span> Llegeix en veu alta les línies que van sortint: *Importing base box*, *Forwarding ports... 22 (guest) => 2222 (host)*, *Booting VM*, *SSH auth method: private key*, *Inserting generated public key*, *Mounting shared folders... /vagrant*. Obre **VirtualBox**: hi ha una VM nova, `PROVA-VAGRANT`, en marxa. A *Configuració → Xarxa*, l'adaptador 1 és **NAT**.

<span class="etq etq-falla">Si no surt</span> Si s'atura a *Booting VM* amb un error de virtualització, la virtualització (VT-x/AMD-V) no està activada a la BIOS del portàtil o hi ha Hyper-V actiu a Windows.

### Pas 5 · Entrar i mirar per dins

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal, dins de `prova-vagrant`.

```bash
vagrant status
vagrant ssh
```

Ara ets dins de la VM (`vagrant@prova:~$`):

```bash
hostname
ip -br address
ls /vagrant
ps -o pid,ppid,user,cmd -C sshd
exit
```

<span class="etq etq-fa">Què fa</span> 

- `vagrant status`: estat de la màquina.
- `vagrant ssh`: obre una sessió SSH a la VM, amb l'usuari `vagrant`, a través del port 2222 del portàtil.
- `ip -br address`: les interfícies de la VM i les seves adreces.
- `ls /vagrant`: la carpeta del projecte del portàtil, vista des de dins.
- `ps ... -C sshd`: el procés del servidor SSH, que és per on has entrat.

<span class="etq etq-veure">Què has de veure</span> `prova` running; dins, una sola interfície amb 10.0.2.15 (la NAT) i, a `/vagrant`, el teu `Vagrantfile`. Remarca: **si edites un fitxer a la carpeta del projecte, la VM el veu**. Aquí és on posarem els fitxers de configuració dels serveis.

### Pas 6 · Una xarxa Host-Only i un servei per provisió

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text.

Afegeix aquestes línies dins del bloc `config.vm.define "prova" do |m|`, sota `m.vm.hostname`:

```ruby
    m.vm.network "private_network", ip: "192.168.6X.50", netmask: "255.255.255.0"
    m.vm.provision "web", type: "shell", inline: <<-SHELL
      apt-get update
      apt-get install -y apache2
      echo "Hola des de Vagrant" > /var/www/html/index.html
      systemctl enable --now apache2
    SHELL
```

```bash
vagrant validate
vagrant reload --provision
```

<span class="etq etq-fa">Què fa</span> `private_network` amb una IP 192.168.6X.x connecta un segon adaptador a la xarxa **Host-Only** (si no existeix, Vagrant la crea a VirtualBox i el portàtil hi agafa la .1). La provisió `web` és un script de shell que s'executa **com a root**: instal·la Apache, canvia la pàgina i l'habilita. `reload --provision` reinicia la VM per aplicar la xarxa nova i executa la provisió.

<span class="etq etq-veure">Què has de veure</span> Les línies de la provisió amb el prefix `prova:` i, al final, cap error. Al **navegador del portàtil**, `http://192.168.6X.50` mostra *Hola des de Vagrant*. A VirtualBox, la VM ara té l'adaptador 2 a *Adaptador només amfitrió*.

<span class="etq etq-falla">Si no surt</span> Si Vagrant diu *The IP address configured for the host-only network is not within the allowed ranges*, és el pas 1 (portàtil Linux o macOS). Si el navegador no respon, `vagrant ssh -c "systemctl is-active apache2; ip -br a"`.

### Pas 7 · Provisió *once* contra *always*

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text i terminal.

1. A la provisió `web`, canvia el text `Hola des de Vagrant` per `Versió 2`. Desa.

```bash
vagrant up
curl http://192.168.6X.50
vagrant provision
curl http://192.168.6X.50
```

<span class="etq etq-fa">Què fa</span> `vagrant up` sobre una màquina que ja existeix només l'engega; **no torna a provisionar**. `vagrant provision` sí que torna a executar les provisions. `curl` demana la pàgina des del portàtil (a Windows, `curl.exe` o el navegador).

<span class="etq etq-veure">Què has de veure</span> Després de `vagrant up`, encara *Hola des de Vagrant*. Després de `vagrant provision`, *Versió 2*. Aquest és l'error més freqüent de l'alumnat amb Vagrant.

2. Afegeix una provisió que s'executa **sempre**:

```ruby
    m.vm.provision "estat", type: "shell", run: "always",
      inline: "echo ESTAT: $(systemctl is-active apache2) $(systemctl is-enabled apache2)"
```

```bash
vagrant reload
```

<span class="etq etq-veure">Què has de veure</span> A cada `reload` o `up` surt `ESTAT: active enabled`. Proposa a l'alumnat que en facin servir una així per comprovar els serveis (g.2).

### Pas 8 · Instantànies, aturar i destruir

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal.

```bash
vagrant snapshot save prova abans-destrossa
vagrant ssh -c "sudo systemctl disable --now apache2"
curl http://192.168.6X.50
vagrant snapshot restore prova abans-destrossa
curl http://192.168.6X.50
vagrant halt
vagrant status
vagrant destroy -f
vagrant up
curl http://192.168.6X.50
```

<span class="etq etq-fa">Què fa</span> 

- `snapshot save/restore`: desa i recupera l'estat de la VM (com les instantànies de VirtualBox).
- `halt`: apaga la VM ordenadament (com un `shutdown`).
- `destroy -f`: ⚠ **esborra** la VM i el seu disc, sense preguntar (`-f`).
- `up` després del `destroy`: la torna a crear de zero, i com que és nova, executa totes les provisions.

<span class="etq etq-veure">Què has de veure</span> Amb Apache aturat, `curl` falla; després del `restore`, torna. Després del `destroy` i l'`up`, la pàgina torna a sortir **sense haver fet res a mà**. Aquest és el missatge clau del d.2: **el Vagrantfile és la màquina**.

### Pas 9 · Netejar

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal.

```bash
vagrant destroy -f
vagrant global-status --prune
```

<span class="etq etq-fa">Què fa</span> Esborra la VM de prova i neteja la llista global de màquines de Vagrant.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. La box hi és (pas 2): `vagrant box list` mostra `pr1/ubuntu-server`.
2. La VM existeix (passos 4–6): `vagrant status` dins de `prova-vagrant`.
3. La web respon (passos 6–8): `http://192.168.6X.50` al navegador del portàtil.

## Què han d'entendre els alumnes

- Box + Vagrantfile + provisió = una màquina reproduïble.
- `/vagrant` és la carpeta del projecte: és on van els fitxers de configuració.
- Les provisions són *once* per defecte: per reaplicar-les cal `vagrant provision` o `reload --provision`.
- `destroy` + `up` és la prova de foc del d.2.

## Riscos i mitigació

- `vagrant destroy` esborra el disc de la VM: el que no sigui al Vagrantfile o a la carpeta del projecte es perd.
- Desa la box en un fitxer: després del 31/12/2026 no es podrà tornar a baixar del registre de HashiCorp.

## Si alguna cosa falla

| Símptoma | Què fer |
|---|---|
| *The box 'pr1/ubuntu-server' could not be found* | No has fet el pas 2, o l'has registrat amb un altre nom: `vagrant box list` |
| *not within the allowed ranges* | Portàtil Linux/macOS: crea `/etc/vbox/networks.conf` (pas 1) |
| `vagrant up` es queda a *Waiting for machine to boot* | Obre la VM a VirtualBox per veure la consola; sovint és la virtualització desactivada |
| *A VirtualBox machine with the name 'PROVA-VAGRANT' already exists* | Hi ha una VM antiga amb aquest nom: esborra-la a VirtualBox o canvia `vb.name` |
