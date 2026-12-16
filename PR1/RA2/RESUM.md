[M06](../../README.md) › **Projecte 1 (PR1)** › [RA2 · Processos i serveis de xarxa](README.md)

# Resum · PR1 · RA2 · Processos i serveis de xarxa

[Inici](README.md)

Aquest resum recull en poques pàgines el que has de saber i fer a la RA2. Tens la teoria completa a la pàgina de [teoria](01-processos-serveis.md) i el detall de cada apartat a la [wiki](README.md).

## La idea en un paràgraf

Un **servei** és un **procés** que s'executa en segon pla i espera peticions. A la RA2 has de demostrar que **tots els serveis de xarxa** del PR1 **s'engeguen sols** (apartats d), **funcionen per als clients després de reiniciar** (apartats g) i estan **documentats amb les seves dependències** (apartats i). Ho fas en cinc entorns: el **portàtil**, **Vagrant** (la part més important), el **CPD Proxmox**, **AWS** i **Isard**. També has de demostrar que, en **apagar el Proxmox**, les màquines s'aturen en ordre i el servidor s'apaga (e.1 i g.6).

## Vagrant, el centre de la RA

| Màquina | Serveis | Com obté la IP a la Host-Only |
|---|---|---|
| US1 | DHCP (reserva MAC), DNS primari + delegació a WS1, Apache2, gateway | Fixa (192.168.6X.11 a l'exemple) |
| US2 | DNS secundari, NGINX proxy invers | Reserva al DHCP d'US1 |
| US3 | FOG, client NFS, Apache2 + MariaDB + PHP | Reserva al DHCP d'US1 |
| US4 | iPXE, TFTP, Apache2 (arrencada d'UD2), RADIUS | Reserva al DHCP d'US1 |

Tots els serveis s'han d'instal·lar **des del Vagrantfile** (provisió), no a mà. La prova: `vagrant destroy` + `vagrant up` i tot torna igual. **Atenció:** el registre públic de boxes de Vagrant tanca el 31/12/2026: la box és al servidor en línia de l'institut: `vagrant box add --name pr1/ubuntu-server <URL_BOX_INSTITUT>` amb l'adreça que us doni el professorat.

## Conceptes clau

| Concepte | En una frase |
|---|---|
| Procés i PID | Un programa en execució i el número que l'identifica. |
| Dimoni o servei | Un procés en segon pla que espera peticions (DNS, web, DHCP). |
| Estats | Un procés pot estar en execució, preparat, bloquejat (esperant) o acabat. |
| Fil | Una part d'un procés que fa una feina i en comparteix la memòria. |
| Prioritat (nice) | Quins processos tenen preferència: de −20 (més) a 19 (menys). |
| Senyals | Missatges a un procés: SIGTERM (acaba bé), SIGKILL (força), SIGHUP (rellegeix la configuració). |
| start i enable | `start` engega el servei ara; `enable` fa que s'engegui sol en arrencar. Calen les dues. |
| systemd | El primer procés de Linux (PID 1), que engega i controla els serveis. |
| Registres | On queda escrit què ha fet cada servei: `journalctl` (Linux) i Visor d'esdeveniments (Windows). |
| Vagrant i provisió | Vagrant crea les màquines des d'un fitxer; la provisió és l'script que les configura. |
| Reserva DHCP | El DHCP dona sempre la mateixa adreça a una MAC concreta. |
| DNS secundari | Una còpia del DNS primari que continua responent si el primari cau. |
| Proxy invers | Un servidor que rep les peticions web i les passa a un altre servidor intern. |
| Ordre d'arrencada | A Proxmox, quines màquines arrenquen primer i en quin ordre s'aturen. |
| IPMI | Permet veure i controlar un servidor físic a distància, encara que estigui apagat. |
| Elastic IP | L'adreça IP pública fixa d'AWS. |

## Ports que has de conèixer

| 22 | 53 | 67/68 | 69 | 80/443 | 623 | 1812 | 2049 | 8006 |
|---|---|---|---|---|---|---|---|---|
| SSH | DNS | DHCP | TFTP | HTTP/HTTPS | IPMI | RADIUS | NFS | Proxmox web |

## Apartats, què fer i com comprovar-ho

| Apartat | Què has de fer | Comprovació principal |
|---|---|---|
| d.1 | Serveis de WS1/UD1 en marxa i automàtics; UD2 sense disc | `Get-Service` (StartType) · `Get-CimInstance Win32_Service` (PID) |
| d.2 | US1–US4 amb tots els serveis **per provisió** | `vagrant status` · `systemctl is-enabled/is-active` |
| d.3 | Convidats del Proxmox amb arrencada automàtica i ordenada | `qm config` (onboot, startup) |
| d.4 | EC2 amb Elastic IP, ports mínims i Apache habilitat | Consola d'AWS · `systemctl status apache2` |
| d.5 | US2 a Isard amb DHCP i TFTP només a la xarxa personal | `ss -ulpn` (67 i 69) |
| e.1 | Apagada ordenada del Proxmox demostrada amb registres | `journalctl -b -1 -u pve-guests` · esdeveniments 1074/6006 |
| g.1 | Proves des de WC1/UD1 dels serveis de WS1; UD2 arrenca per xarxa | `Resolve-DnsName` · `nltest` · `ipconfig /renew` |
| g.2 | Matriu de proves servei × client després d'un `reload` | `dig @IP` · `curl -I` · `ip route get` · `tftp` |
| g.3 | Tot arrenca sol després de reiniciar el node | `journalctl -b -u pve-guests` · proves des d'un client |
| g.4 | La web respon des de fora d'AWS (IPv4, HTTPS, IPv6) | `curl -I` des del portàtil o el mòbil |
| g.5 | DD1 s'instal·la per xarxa i surt a Internet per US2 | Registre DHCPACK · `tracepath` |
| g.6 | El Supermicro s'apaga quan s'apaga Proxmox | `ipmitool chassis power status` abans i després |
| i.1 | Fitxa de cada servei d'US1–US4 | Servei · unitat · procés · port · configuració · provisió · prova |
| i.2 | Mapa i matriu de dependències + fallada controlada | Aturar un servei i observar l'efecte en una altra màquina |
| Extra | Cinc instal·lacions documentades amb decisions i versió | `lsb_release -a` · `pveversion` · `winver` |

## Cinc errors habituals

1. Fer `start` sense `enable`: després de reiniciar, el servei no hi és.
2. Instal·lar els serveis de Vagrant a mà dins de la VM (no serveixen per al d.2).
3. Provar-ho tot amb `localhost` o des del mateix servidor.
4. Editar una provisió i fer `vagrant up` (no s'executa: cal `vagrant provision`).
5. «S'ha apagat bé» sense cap registre (e.1) ni IPMI (g.6).

## Abans d'una acció de risc

Fes `vagrant snapshot save` abans de tocar la xarxa o els serveis d'una VM de Vagrant, una instantània o un `vzdump` abans d'apagar el Proxmox, i **pacta amb el grup** l'hora de les proves d'apagada. Mai engeguis un DHCP en una interfície connectada a la xarxa de l'aula. A AWS, *Stop* atura i *Terminate* esborra.
