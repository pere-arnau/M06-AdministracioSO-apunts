# Demo 11 · Isard: instal·lar Debian per la xarxa des d'US2

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** d.5 · g.5 · Extra.5  
    :lucide-clock-3: **Durada aproximada:** 60–75 min  
    :lucide-calendar: **Sessió 6 · Núvol**


!!! warning "Avís"
    Les ordres d'aquesta demo s'han contrastat amb la documentació oficial, però **no s'han provat al laboratori**. Fes-la sencera una vegada abans de la classe, amb el teu portàtil, i apunta qualsevol diferència.

## Valors d'aquesta demo

| Element | Valor de la demo | Comentari |
|---|---|---|
| Xarxa personal | `PersonalX` · `192.168.15X.0/28` | X = número del grup. La mateixa per a tots els membres del grup (cada escriptori té la seva PersonalX aïllada) |
| US2-ISARD | `192.168.15X.1` a PersonalX · Default per DHCP | Servidor DHCP, TFTP i router |
| Rang DHCP | `192.168.15X.5` – `192.168.15X.14` | Dins del /28 |
| DD1-ISARD | Per DHCP dins del rang | Debian Desktop instal·lat per xarxa |
| Interfícies d'US2 | `<IF_DEFAULT>` i `<IF_PERSONAL>` (p. ex. `enp1s0` i `enp2s0`) | Comprova-ho amb `ip -br a` |

## Com obrir les eines

- **IsardVDI:** navegador → la web d'Isard del centre → inicia sessió. A **Escriptoris** veus les teves VM; el botó **Edita** canvia el maquinari i les xarxes; **Inicia** i el **visor** (al navegador o amb el client SPICE) obren la pantalla.
- **Terminal d'US2:** el visor de l'escriptori US2.

## Objectiu

Muntar a Isard una petita xarxa privada on **US2** fa de **servidor DHCP i TFTP** amb l'instal·lador de Debian per xarxa (d.5), arrencar **DD1** per la xarxa, començar-ne la instal·lació i, al final, fer que **US2 sigui el router** de DD1 (g.5). La instal·lació completa de DD1 és l'**Extra.5** de l'alumnat.

## Què necessites

- Un escriptori **US2-ISARD** (Ubuntu Server) amb les xarxes **Default** i **PersonalX**.
- Un escriptori **DD1-ISARD** buit (sense sistema), amb **PersonalX** i arrencada per xarxa. Si a Isard no es pot crear un escriptori sense disc, crea'l amb un disc buit i posa la xarxa com a primer dispositiu d'arrencada.

## Passos

### Pas 1 · Les xarxes d'US2

<span class="etq etq-maquina">Màquina</span> IsardVDI. **Eina:** Escriptoris → US2-ISARD → **Edita** → *Xarxes*.

Comprova que té **Default** i **PersonalX** (en aquest ordre). Desa i **inicia** l'escriptori.

<span class="etq etq-maquina">Màquina</span> US2-ISARD. **Eina:** visor de l'escriptori.

```bash
ip -br address
ip -br link
```

<span class="etq etq-fa">Què fa</span> Mostra les interfícies amb les adreces i les MAC.

<span class="etq etq-veure">Què has de veure</span> Una interfície amb adreça (la Default, per DHCP) i una **sense adreça** (la PersonalX). Apunta'n els noms: `<IF_DEFAULT>` i `<IF_PERSONAL>`.

### Pas 2 · IP fixa a la xarxa personal

<span class="etq etq-maquina">Màquina</span> US2-ISARD. **Eina:** terminal.

```bash
sudo nano /etc/netplan/60-personal.yaml
```

Contingut:

```yaml
network:
  version: 2
  ethernets:
    <IF_PERSONAL>:
      addresses: [192.168.15X.1/28]
```

```bash
sudo chmod 600 /etc/netplan/60-personal.yaml
sudo netplan apply
ip -br address show <IF_PERSONAL>
```

<span class="etq etq-fa">Què fa</span> Dona l'adreça fixa 192.168.15X.1/28 a la xarxa personal. No toca la Default.

<span class="etq etq-veure">Què has de veure</span> `<IF_PERSONAL> UP 192.168.15X.1/28`.

<span class="etq etq-falla">Si no surt</span> Si `netplan apply` dona un error d'indentació, al YAML els espais compten: dos espais per nivell, mai tabuladors.

### Pas 3 · Instal·lar DHCP i TFTP i baixar el netboot de Debian

<span class="etq etq-maquina">Màquina</span> US2-ISARD. **Eina:** terminal.

```bash
sudo apt-get update
sudo apt-get install -y isc-dhcp-server tftpd-hpa wget
cd /tmp
wget https://deb.debian.org/debian/dists/stable/main/installer-amd64/current/images/netboot/netboot.tar.gz
sudo tar -xzf netboot.tar.gz -C /srv/tftp
ls /srv/tftp
```

<span class="etq etq-fa">Què fa</span> Instal·la els dos servidors, baixa el paquet d'arrencada per xarxa de l'instal·lador de la versió estable de Debian i el descomprimeix a l'arrel del TFTP.

<span class="etq etq-veure">Què has de veure</span> `pxelinux.0`, `debian-installer/`, `ldlinux.c32` i `version.info` a `/srv/tftp`. `isc-dhcp-server` pot sortir com a **failed** després d'instal·lar-lo: és normal, encara no està configurat.

### Pas 4 · Configurar el DHCP només a la xarxa personal

<span class="etq etq-maquina">Màquina</span> US2-ISARD. **Eina:** terminal.

```bash
sudo nano /etc/default/isc-dhcp-server
```

Deixa: `INTERFACESv4="<IF_PERSONAL>"`.

```bash
sudo nano /etc/dhcp/dhcpd.conf
```

Afegeix al final:

```text
subnet 192.168.15X.0 netmask 255.255.255.240 {
  range 192.168.15X.5 192.168.15X.14;
  option routers 192.168.15X.1;
  option domain-name-servers 1.1.1.1, 8.8.8.8;
  next-server 192.168.15X.1;
  filename "pxelinux.0";
}
```

```bash
sudo dhcpd -t -cf /etc/dhcp/dhcpd.conf
sudo systemctl enable --now isc-dhcp-server tftpd-hpa
sudo systemctl restart isc-dhcp-server
sudo ss -ulpn | grep -E ':67|:69'
```

<span class="etq etq-fa">Què fa</span> Lliga el DHCP **només** a la xarxa personal; defineix la subxarxa /28 (màscara 255.255.255.240), el rang, la passarel·la (US2), els DNS, el servidor TFTP i el fitxer d'arrencada (`pxelinux.0`, per a arrencada BIOS). Comprova la sintaxi, habilita i engega els dos serveis i mostra els ports.

<span class="etq etq-veure">Què has de veure</span> `dhcpd` al port **67** i `in.tftpd` al **69**. Si DD1 arrenca en mode UEFI, canvia `filename` per `"debian-installer/amd64/bootnetx64.efi"`.

<span class="etq etq-falla">Si no surt</span> *Not configured to listen on any interfaces*: el nom de `INTERFACESv4` no és correcte o la interfície no té IP (pas 2).

⚠ **Mai** posis la interfície Default a `INTERFACESv4`: podries donar adreces a altres escriptoris del centre.

### Pas 5 · Arrencar DD1 per la xarxa

<span class="etq etq-maquina">Màquina</span> US2-ISARD i IsardVDI. **Eina:** terminal d'US2 i visor de DD1.

A **US2**:

```bash
sudo journalctl -u isc-dhcp-server -f
```

A Isard, **inicia DD1-ISARD** i obre'n el visor.

<span class="etq etq-veure">Què has de veure</span> Al registre d'US2, **DHCPDISCOVER → DHCPOFFER → DHCPREQUEST → DHCPACK** per a la MAC de DD1 amb una IP del rang. A la pantalla de DD1, el **menú de l'instal·lador de Debian** (*Debian GNU/Linux installer menu*). Atura el `journalctl` amb Ctrl + C.

<span class="etq etq-falla">Si no surt</span> Si DD1 no demana adreça, no té la xarxa PersonalX o no arrenca per xarxa. Si rep adreça però no carrega res, mira el TFTP: `sudo tcpdump -ni <IF_PERSONAL> port 69` mentre reinicies DD1.

### Pas 6 · Començar la instal·lació (Extra.5)

<span class="etq etq-maquina">Màquina</span> DD1-ISARD. **Eina:** visor.

Tria **Graphical install** o **Install**. Idioma, ubicació i teclat. Xarxa: per DHCP (agafarà la de PersonalX). Rèplica de Debian: `deb.debian.org`. Usuari, particionat guiat i, a *Selecció de programari*, un **entorn d'escriptori**.

<span class="etq etq-veure">Què has de veure</span> Que la instal·lació descarrega els paquets **a través d'US2** (DD1 no té cap altra sortida si només té PersonalX). Si no avança a la rèplica, és que US2 encara no fa de router: fes el pas 7 i torna enrere a l'instal·lador.

### Pas 7 · US2 com a router

<span class="etq etq-maquina">Màquina</span> US2-ISARD. **Eina:** terminal.

```bash
echo 'net.ipv4.ip_forward=1' | sudo tee /etc/sysctl.d/90-router.conf
sudo sysctl --system
sudo iptables -t nat -A POSTROUTING -o <IF_DEFAULT> -j MASQUERADE
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y iptables-persistent
sudo netfilter-persistent save
```

<span class="etq etq-fa">Què fa</span> Activa el reenviament de paquets (persistent), emmascara el que surt per la Default i desa la regla perquè torni després d'un reinici.

<span class="etq etq-veure">Què has de veure</span> Cap error. `cat /proc/sys/net/ipv4/ip_forward` dona `1`.

### Pas 8 · Comprovar des de DD1 (g.5)

<span class="etq etq-maquina">Màquina</span> DD1-ISARD (ja instal·lat). **Eina:** terminal de Debian.

```bash
ip route
ping -c2 1.1.1.1
ping -c2 deb.debian.org
tracepath -n 1.1.1.1
```

<span class="etq etq-veure">Què has de veure</span> `default via 192.168.15X.1`, ping a Internet i el primer salt del `tracepath` a **192.168.15X.1** (US2). Si DD1 encara tenia la Default per instal·lar-se, **treu-la** (Edita → Xarxes) i repeteix la prova: ara Internet només pot arribar per US2.

### Pas 9 · Reinici d'US2 i cadena d'arrencada

<span class="etq etq-maquina">Màquina</span> US2-ISARD. **Eina:** terminal.

```bash
sudo reboot
```

Quan torni:

```bash
systemctl is-active isc-dhcp-server tftpd-hpa
systemd-analyze critical-chain isc-dhcp-server.service
sudo iptables -t nat -S POSTROUTING
```

<span class="etq etq-veure">Què has de veure</span> Els dos serveis `active`, la cadena d'arrencada del DHCP (espera la xarxa) i la regla MASQUERADE recarregada.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. US2 amb 192.168.15X.1/28 a PersonalX (pas 2).
2. DHCP i TFTP escoltant (pas 4): `sudo ss -ulpn | grep -E ':67|:69'`.
3. DD1 arrenca l'instal·lador per xarxa (pas 5).
4. US2 fa de router (pas 7): `cat /proc/sys/net/ipv4/ip_forward`.

## Què han d'entendre els alumnes

- L'arrencada per xarxa és DHCP (`next-server` + `filename`) i TFTP, igual que amb US4 al portàtil.
- El DHCP s'ha de lligar a la interfície correcta: a la xarxa equivocada fa mal a altres.
- Després de la instal·lació, US2 passa de servidor d'arrencada a router: un canvi de rol que cal documentar (i.2).

## Riscos i mitigació

- DHCP a la Default: risc per a tot el centre. Comprova `INTERFACESv4` dues vegades.
- El netboot de Debian és de la versió **estable** del moment: anota quina és (`cat /srv/tftp/version.info`).

## Si alguna cosa falla

| Símptoma | Què fer |
|---|---|
| `isc-dhcp-server` *failed* | Interfície sense IP o nom incorrecte a `INTERFACESv4` |
| DD1 rep adreça però no arrenca | `filename` no correspon a BIOS/UEFI, o falten fitxers a `/srv/tftp` |
| L'instal·lador no arriba a la rèplica | US2 encara no fa de router (pas 7) o DNS incorrectes al DHCP |
| Després de reiniciar US2, DD1 sense Internet | La regla MASQUERADE no es va desar (`netfilter-persistent save`) |
