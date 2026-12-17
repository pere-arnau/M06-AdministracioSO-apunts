# Demo 7 · US4: arrencar UD2 per la xarxa (iPXE, TFTP i Apache) i RADIUS

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** d.1 · d.2 · g.1 · g.2 · i.2  
    :lucide-clock-3: **Durada aproximada:** 60–75 min  
    :lucide-calendar: **Sessió 4 · Vagrant (3)**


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

Que **UD2**, una VM **sense disc**, arrenqui per la xarxa Host-Only: el DHCP d'US1 li dona l'adreça i li diu on és el carregador, el TFTP d'US4 li dona **iPXE**, i l'Apache d'US4 li serveix l'script d'arrencada i el sistema. Per acabar, un **RADIUS** amb autenticació local a US4. És la demo on més es veu la **cadena de dependències** entre màquines.

## Què necessites

- `pr1-demo` amb US1 (DHCP, DNS) i US4 aixecades.
- La ISO de **Puppy Linux 9.5** (FossaPup64) baixada i el pas 2b fet **abans de classe**. Els fitxers que indica l'esquema (`index.html`, `real_boot_script.php.html` i Puppy) els crea l'alumnat: el pas 2b ensenya com. Si avui no tens Puppy, la demo funciona igualment fins a la consola d'iPXE i demostra tota la cadena.

## Passos

### Pas 1 · L'script d'US4: TFTP i iPXE

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text. Substitueix `provision/us4.sh`:

```bash
#!/usr/bin/env bash
# US4 · TFTP (iPXE), Apache (fitxers d'arrencada) i RADIUS
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
F=/vagrant/provision/fitxers/us4

# --- TFTP amb els carregadors iPXE
apt-get install -y tftpd-hpa ipxe
cp /usr/lib/ipxe/ipxe.efi /usr/lib/ipxe/undionly.kpxe /srv/tftp/
systemctl enable tftpd-hpa
systemctl restart tftpd-hpa

# --- Apache amb els scripts d'arrencada
apt-get install -y apache2
cp -r $F/www/. /var/www/html/
systemctl enable --now apache2

echo "[us4] tftp: $(systemctl is-active tftpd-hpa) · web: $(systemctl is-active apache2) · $(ls /srv/tftp | tr '\n' ' ')"
```

<span class="etq etq-fa">Què fa</span> Instal·la el servidor TFTP i el paquet `ipxe`, que porta els carregadors ja compilats; copia **`ipxe.efi`** (UEFI, el que diu l'esquema que ha d'anar a l'arrel) i **`undionly.kpxe`** (BIOS) a l'arrel del TFTP (`/srv/tftp`). Després instal·la Apache i hi copia el contingut de `provision/fitxers/us4/www/`.

### Pas 2 · L'script iPXE de prova

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text.

```bash
mkdir -p provision/fitxers/us4/www
```

`provision/fitxers/us4/www/boot.ipxe`:

```text
#!ipxe
echo ============================================
echo  PR1 · UD2 ha arrencat per xarxa des d'US4
echo ============================================
echo Adreca IP: ${net0/ip}   Servidor: ${next-server}
sleep 10
chain --autofree http://192.168.6X.14/real_boot_script.php.html || shell
```

<span class="etq etq-fa">Què fa</span> És un script per a iPXE. Mostra un missatge, l'adreça que ha rebut UD2 i el servidor, espera 10 segons i intenta carregar l'script real de l'esquema (`real_boot_script.php.html`). Si no hi és, obre la consola d'iPXE (`shell`) en lloc de fallar.

```bash
vagrant provision us4 --provision-with serveis
```

<span class="etq etq-veure">Què has de veure</span> `[us4] tftp: active · web: active · ipxe.efi undionly.kpxe`.

### Pas 2b · Crear els fitxers d'arrencada de l'esquema

L'esquema demana tres coses a l'Apache d'US4: `index.html`, `real_boot_script.php.html` i **Puppy 9.5**. Les fem nosaltres, en aquest ordre. Tots els fitxers van dins de `provision/fitxers/us4/`, així que el `vagrant destroy` no els esborra.

**1. La pàgina d'inici.** **On:** portàtil. **Eina:** editor de text. Crea `provision/fitxers/us4/www/index.html`:

```html
<!DOCTYPE html>
<html lang="ca">
<head><meta charset="utf-8"><title>PR1 · US4 · Arrencada per xarxa</title></head>
<body>
<h1>US4 · Servidor d'arrencada per xarxa del PR1</h1>
<p>Aquesta pàgina és per a persones. UD2 no la llegeix: iPXE carrega directament l'script.</p>
<ul>
  <li><a href="boot.ipxe">boot.ipxe</a>: primer script, el que dona el DHCP d'US1.</li>
  <li><a href="real_boot_script.php.html">real_boot_script.php.html</a>: menú d'arrencada.</li>
  <li><a href="puppy/">puppy/</a>: nucli (vmlinuz) i initrd de Puppy Linux 9.5.</li>
</ul>
<p>TFTP: ipxe.efi (UEFI) i undionly.kpxe (BIOS) a l'arrel de /srv/tftp.</p>
</body>
</html>
```

<span class="etq etq-fa">Què fa</span> És la pàgina que veu una persona quan obre `http://192.168.6X.14/` amb un navegador (per exemple des d'UD1). Serveix per comprovar que l'Apache d'US4 publica els fitxers d'arrencada i per explicar-los a classe. UD2 no la fa servir.

**2. L'script real d'arrencada.** **On:** portàtil. **Eina:** editor de text. Crea `provision/fitxers/us4/www/real_boot_script.php.html`:

```text
#!ipxe
# PR1 - US4 - Script real d'arrencada per xarxa. El llegeix iPXE, no un navegador.
# Sense accents: la consola d'iPXE no els mostra be.
set servidor http://192.168.6X.14
menu PR1 - Arrencada per xarxa des d'US4
item puppy   Puppy Linux 9.5 (en memoria)
item shell   Consola d'iPXE
item reboot  Reiniciar
choose --default puppy --timeout 15000 opcio && goto ${opcio}

:puppy
echo Carregant el nucli i l'initrd de Puppy (uns 400 MB, pot trigar un minut)...
kernel ${servidor}/puppy/vmlinuz initrd=initrd.gz pfix=ram
initrd ${servidor}/puppy/initrd.gz
boot || goto error

:shell
shell

:reboot
reboot

:error
echo No s'ha pogut arrencar Puppy. Revisa /var/www/html/puppy a US4.
shell
```

<span class="etq etq-fa">Què fa</span> És un script d'iPXE, encara que el nom acabi en `.php.html` (és el nom que dona l'esquema; iPXE només mira que la primera línia sigui `#!ipxe`). Mostra un menú de 15 segons. L'opció per defecte baixa el **nucli** (`kernel`) i l'**initrd** de Puppy per HTTP i els arrenca en memòria (`pfix=ram`: no busca cap disc). `initrd=initrd.gz` al `kernel` és necessari quan UD2 arrenca en mode UEFI i no molesta en mode BIOS. Si alguna cosa falla, en lloc de penjar-se, obre la consola d'iPXE.

**Ordre de la cadena:** el DHCP d'US1 dona `boot.ipxe` (pas 2), que fa `chain` a `real_boot_script.php.html`, que carrega Puppy.

**3. Puppy Linux 9.5.** Puppy no sap baixar per HTTP els seus fitxers de sistema (`.sfs`), així que els fiquem **dins de l'initrd**. Fa un initrd gros (uns 400 MB), però UD2 ho té tot en una sola descàrrega.

a) **On:** portàtil. **Eina:** navegador. Baixa la ISO de **FossaPup64 9.5** de la pàgina de descàrregues de [puppylinux.com](https://puppylinux.com/) (qualsevol mirall) i desa-la com a `provision/fitxers/us4/fossapup64-9.5.iso`. Si el mirall dona el `md5`, comprova'l (a Windows, `Get-FileHash -Algorithm MD5 fitxer.iso` a PowerShell; a Linux, `md5sum`).

b) **On:** portàtil. **Eina:** editor de text. Crea `provision/fitxers/us4/fer-puppy.sh`:

```bash
#!/usr/bin/env bash
# US4 · Prepara Puppy Linux 9.5 per arrencar per xarxa.
# Fa un initrd "gros": hi posa a dins els fitxers .sfs del sistema, perquè Puppy
# no sap baixar-los per HTTP. Només cal executar-lo UNA vegada.
set -euo pipefail
F=/vagrant/provision/fitxers/us4
ISO=$F/fossapup64-9.5.iso          # canvia el nom si la teva ISO es diu diferent
DEST=$F/www/puppy
TMP=$(mktemp -d)

apt-get install -y cpio file
mkdir -p /mnt/puppy "$DEST"
mount -o loop,ro "$ISO" /mnt/puppy
ls -lh /mnt/puppy                  # vmlinuz, initrd.gz i diversos .sfs

cp /mnt/puppy/vmlinuz "$DEST/"
cd "$TMP"
if file -L /mnt/puppy/initrd.gz | grep -qi xz; then
  xzcat /mnt/puppy/initrd.gz | cpio -id
else
  zcat /mnt/puppy/initrd.gz | cpio -id
fi
cp /mnt/puppy/*.sfs .
find . | cpio -o -H newc | gzip -1 > "$DEST/initrd.gz"

cd /
umount /mnt/puppy
rm -rf "$TMP"
ls -lh "$DEST"                     # vmlinuz (uns MB) i initrd.gz (uns 400 MB)
```

c) **On:** portàtil. **Eina:** terminal a la carpeta `pr1-demo`. Executa'l **una sola vegada** dins d'US4 i després torna a provisionar perquè l'Apache publiqui la carpeta:

```bash
vagrant ssh us4 -c "sudo bash /vagrant/provision/fitxers/us4/fer-puppy.sh"
vagrant provision us4 --provision-with serveis
vagrant ssh us4 -c "ls -lh /var/www/html /var/www/html/puppy"
```

<span class="etq etq-fa">Què fa</span> Munta la ISO dins d'US4, copia el nucli, desempaqueta l'initrd original, hi afegeix tots els `.sfs` i el torna a empaquetar a `www/puppy/initrd.gz`. Amb la provisió, `us4.sh` copia tota la carpeta `www/` a `/var/www/html/`.

<span class="etq etq-veure">Què has de veure</span> A `/var/www/html`, `boot.ipxe`, `index.html`, `real_boot_script.php.html` i la carpeta `puppy` amb **`vmlinuz`** i **`initrd.gz`** (centenars de MB). Des d'un navegador d'UD1 o amb `curl -I http://192.168.6X.14/puppy/initrd.gz` des d'una altra VM: `200 OK` i un `Content-Length` gran.

<span class="etq etq-falla">Si no surt</span> `mount: ... failed` vol dir que el nom de la ISO no coincideix: mira `ls provision/fitxers/us4/` i canvia la línia `ISO=` de l'script. Si `cpio` diu *premature end of archive*, l'initrd no és gzip ni xz: mira què és amb `file /mnt/puppy/initrd.gz` (amb la ISO muntada). Si la ISO no té `vmlinuz` a l'arrel, busca'l amb `ls -R /mnt/puppy | head`.

**Avís:** fes aquest pas **abans de la classe**: la descàrrega i l'empaquetat poden trigar uns minuts.

### Pas 3 · Les opcions d'arrencada al DHCP d'US1

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text. Al `provision/fitxers/us1/dhcpd.conf`, afegeix al **principi** (fora de la subxarxa):

```text
option client-arch code 93 = unsigned integer 16;
```

I al final, la reserva d'UD2:

```text
host ud2 {
  hardware ethernet 08:00:27:00:00:40;
  fixed-address 192.168.6X.40;
  next-server 192.168.6X.14;
  if exists user-class and option user-class = "iPXE" {
    filename "http://192.168.6X.14/boot.ipxe";
  } elsif option client-arch != 00:00 {
    filename "ipxe.efi";
  } else {
    filename "undionly.kpxe";
  }
}
```

```bash
vagrant provision us1 --provision-with serveis
```

<span class="etq etq-fa">Què fa</span> Declara l'opció 93 (arquitectura del client). Per a la MAC d'UD2: adreça fixa, **servidor TFTP = US4** (`next-server`) i quin fitxer ha de carregar. La lògica és la de la guia d'ipxe.org que enllaça l'esquema: la primera vegada, el firmware de la VM demana un carregador (`ipxe.efi` si és UEFI, `undionly.kpxe` si és BIOS); quan ja s'executa iPXE, torna a demanar DHCP identificant-se com a `iPXE` i rep l'adreça web de l'script.

<span class="etq etq-falla">Si no surt</span> Si `dhcpd -t` es queixa del bloc `if` dins de `host`, mou el bloc `if ... }` dins de la declaració `subnet` (fora de `host`) i deixa a `host ud2` només la MAC, l'adreça i `next-server`.

### Pas 4 · Crear UD2 a VirtualBox (sense Vagrant)

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** VirtualBox.

1. *Màquina → Nova*. Nom **UD2-DEMO**, tipus *Linux*, versió *Other Linux (64-bit)*. Memòria **2048 MB** (Puppy s'executa tot en memòria i l'initrd ja en fa uns 400). **No creïs cap disc** (*No afegeixis un disc dur virtual*).
2. *Configuració → Sistema → Placa base*: a l'*Ordre d'arrencada*, marca **només Xarxa**. Deixa **desmarcat** *Habilita EFI* (arrencada BIOS, que és la més fiable a VirtualBox).
3. *Configuració → Xarxa → Adaptador 1*: *Adaptador només amfitrió*, la mateixa xarxa que US1 (192.168.6X.1). *Avançat*: tipus **Intel PRO/1000 MT Desktop** i adreça MAC **080027000040**.

<span class="etq etq-veure">Què has de veure</span> Una VM sense disc, amb la xarxa com a únic dispositiu d'arrencada i la MAC de la reserva.

### Pas 5 · Arrencar UD2 mentre mires el que passa

<span class="etq etq-maquina">Màquina</span> US1 i US4. **Eina:** dos terminals, `vagrant ssh us1` i `vagrant ssh us4`.

A **US1**:

```bash
sudo journalctl -u isc-dhcp-server -f
```

A **US4**:

```bash
sudo tcpdump -ni enp0s8 port 69 or port 80
```

Ara, a VirtualBox, **engega UD2-DEMO**.

<span class="etq etq-fa">Què fa</span> El primer terminal mostra les peticions DHCP; el segon, el trànsit TFTP (port 69) i HTTP (port 80) que arriba a US4.

<span class="etq etq-veure">Què has de veure</span> 

1. A la pantalla d'UD2: el missatge del ROM d'arrencada de xarxa i l'adreça **192.168.6X.40**.
2. A US1: **DHCPDISCOVER/OFFER/REQUEST/ACK** per a `08:00:27:00:00:40`, normalment **dues vegades** (firmware i, després, iPXE).
3. A US4: la lectura de **`undionly.kpxe`** per TFTP (si el ROM no és iPXE) i la petició **`GET /boot.ipxe`** per HTTP.
4. A UD2: el requadre *PR1 · UD2 ha arrencat per xarxa des d'US4* després el menú *PR1 - Arrencada per xarxa des d'US4* i, als 15 segons, la càrrega de `vmlinuz` i `initrd.gz` (a US4, dos `GET` més) i l'escriptori de **Puppy**. Si no has fet el pas 2b, la consola `iPXE>`.

Atura els dos terminals amb Ctrl + C. Pots fer servir la consola d'iPXE per mostrar a classe `dhcp` i `show net0/ip`.

<span class="etq etq-falla">Si no surt</span> Si UD2 diu *No bootable medium* sense intentar la xarxa, l'ordre d'arrencada no té la xarxa marcada. Si UD2 rep adreça però *TFTP timeout*, falta `next-server` o el fitxer no és a `/srv/tftp` (`vagrant ssh us4 -c "ls -l /srv/tftp"`). Si UD2 entra en bucle carregant el carregador una i altra vegada, la condició `user-class = "iPXE"` no s'aplica: revisa el pas 3.

### Pas 6 · TFTP i HTTP provats des d'una altra màquina

<span class="etq etq-maquina">Màquina</span> US2-DEMO. **Eina:** `vagrant ssh us2`.

```bash
sudo apt-get install -y tftp-hpa
cd /tmp && tftp 192.168.6X.14 -c get undionly.kpxe && ls -l undionly.kpxe
curl -s http://192.168.6X.14/boot.ipxe | head -3
```

<span class="etq etq-fa">Què fa</span> Descarrega un carregador per TFTP i l'script per HTTP des d'US2, com faria un client.

<span class="etq etq-veure">Què has de veure</span> El fitxer descarregat (uns 70–100 KB) i les primeres línies de l'script. És una evidència per al g.2 que no depèn de la pantalla d'UD2.

### Pas 7 · RADIUS amb autenticació local

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text. Afegeix a `provision/us4.sh`, abans de l'últim `echo`:

```bash
# --- RADIUS (FreeRADIUS) amb un usuari local de prova
apt-get install -y freeradius freeradius-utils
grep -q '^alumne1' /etc/freeradius/3.0/users || \
  sed -i '1i alumne1 Cleartext-Password := "Prova-PR1"' /etc/freeradius/3.0/users
grep -q 'client us2' /etc/freeradius/3.0/clients.conf || \
  printf 'client us2 {\n  ipaddr = 192.168.6X.12\n  secret = secretPR1\n}\n' >> /etc/freeradius/3.0/clients.conf
freeradius -C > /dev/null
systemctl enable freeradius
systemctl restart freeradius
```

```bash
vagrant provision us4 --provision-with serveis
vagrant ssh us4 -c "radtest alumne1 Prova-PR1 localhost 0 testing123"
vagrant ssh us2 -c "sudo apt-get install -y freeradius-utils >/dev/null; radtest alumne1 Prova-PR1 192.168.6X.14 0 secretPR1"
vagrant ssh us2 -c "radtest alumne1 Incorrecta 192.168.6X.14 0 secretPR1"
```

<span class="etq etq-fa">Què fa</span> Instal·la FreeRADIUS, afegeix (si no hi és) l'usuari de prova `alumne1` al principi del fitxer `users` i US2 com a client autoritzat amb el seu secret a `clients.conf`, comprova la configuració (`freeradius -C`) i el reinicia. Després prova l'autenticació des d'US4 mateix (client `localhost`, secret per defecte `testing123`) i des d'US2, amb la contrasenya bona i amb una d'incorrecta.

<span class="etq etq-veure">Què has de veure</span> **Access-Accept** a les dues primeres proves i **Access-Reject** a la tercera. Recorda a l'alumnat: contrasenyes de prova, mai reals, i que no surtin a la memòria.

<span class="etq etq-falla">Si no surt</span> Si `radtest` des d'US2 no rep resposta, US2 no és a `clients.conf` amb la IP correcta (FreeRADIUS ignora en silenci els clients desconeguts): `vagrant ssh us4 -c "sudo journalctl -u freeradius -n 20 --no-pager"`.

### Pas 8 · La cadena de dependències

<span class="etq etq-maquina">Màquina</span> Pissarra. **Eina:** —.

Dibuixa amb la classe què necessita UD2 per arrencar: **US1 encesa** (DHCP amb `next-server`) → **US4 encesa** (TFTP amb el carregador) → **Apache d'US4** (script i sistema). Prova-ho: atura `tftpd-hpa` a US4 (`vagrant ssh us4 -c "sudo systemctl stop tftpd-hpa"`), reinicia UD2 i mira com es queda a *TFTP timeout*. Torna'l a engegar (`start`).

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. US4 amb TFTP i web actius (passos 1–2): `vagrant ssh us4 -c "systemctl is-active tftpd-hpa apache2; ls /srv/tftp"`.
2. Reserva d'UD2 al DHCP d'US1 (pas 3): `vagrant ssh us1 -c "grep -A3 'host ud2' /etc/dhcp/dhcpd.conf"`.
3. UD2-DEMO creada, sense disc, MAC 080027000040 (pas 4).
4. RADIUS respon (pas 7): `radtest` des d'US4.
5. `tftpd-hpa` tornat a engegar després del pas 8.

## Què han d'entendre els alumnes

- Arrencar per xarxa és una cadena de tres serveis en dues màquines: DHCP (US1) → TFTP (US4) → HTTP (US4).
- `next-server` i `filename` són les dues opcions del DHCP que ho fan possible.
- iPXE es carrega per TFTP i després continua per HTTP, que és més ràpid i flexible.
- RADIUS no autentica clients desconeguts: cada client té el seu secret.

## Riscos i mitigació

- Un DHCP amb opcions d'arrencada a una xarxa compartida pot fer arrencar equips que no toca: només a la Host-Only.
- Usuaris i secrets de RADIUS de prova: canvia'ls i no els publiquis.

## Si alguna cosa falla

| Símptoma | Què fer |
|---|---|
| UD2: *No bootable medium found* | Ordre d'arrencada sense Xarxa, o l'adaptador 1 no és a la Host-Only |
| UD2 rep IP però *TFTP open timeout* | `next-server` absent o `tftpd-hpa` aturat a US4 |
| Bucle carregant `undionly.kpxe` | El DHCP no distingeix la segona petició (user-class iPXE): revisa el pas 3 |
| `chain ... real_boot_script.php.html` falla | Encara no has copiat els fitxers de l'esquema a `www/`: és normal, surt la consola d'iPXE |
