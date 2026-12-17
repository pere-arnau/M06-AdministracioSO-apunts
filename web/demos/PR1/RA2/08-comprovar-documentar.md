# Demo 8 · Comprovar, documentar i trencar: g.2, i.1 i i.2 amb Vagrant

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** g.2 · i.1 · i.2  
    :lucide-clock-3: **Durada aproximada:** 45–60 min  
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

Ensenyar **com es demostra** tot el que s'ha muntat a les demos 3–7: una **matriu de proves** des dels clients (g.2), la **reproducció** amb `destroy` + `up`, la **fitxa de serveis** generada des de les mateixes màquines (i.1) i **fallades controlades** per demostrar les dependències (i.2). Aquesta demo és un model de memòria.

## Què necessites

- `pr1-demo` amb US1–US4 i tots els serveis de les demos 5–7.
- Opcional: WS1-DEMO i WC1-DEMO (RA1) per a la fallada del reenviador.

## Passos

### Pas 1 · Un script de comprovació a la provisió *always*

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** editor de text. Crea `provision/estat.sh`:

```bash
#!/usr/bin/env bash
# Mostra l'estat dels serveis d'aquesta màquina a cada vagrant up / reload
case "$(hostname)" in
  us1) S="isc-dhcp-server named apache2" ;;
  us2) S="named nginx" ;;
  us3) S="apache2 mariadb" ;;
  us4) S="tftpd-hpa apache2 freeradius" ;;
esac
for s in $S; do
  printf '[%s] %-16s %-8s %-8s PID %s\n' "$(hostname)" "$s" \
    "$(systemctl is-enabled $s)" "$(systemctl is-active $s)" "$(systemctl show -p MainPID --value $s)"
done
```

Al Vagrantfile, a **US1** i dins del **bucle** d'US2–US4, afegeix com a última provisió:

```ruby
    m.vm.provision "estat", type: "shell", path: "provision/estat.sh", run: "always"
```

```bash
vagrant reload
```

<span class="etq etq-fa">Què fa</span> Cada màquina, a cada arrencada amb Vagrant, escriu una línia per servei: habilitat, actiu i PID principal. `vagrant reload` sense nom reinicia les quatre.

<span class="etq etq-veure">Què has de veure</span> Setze línies `enabled active PID ...`, una per servei. **Aquesta sortida, enganxada a la memòria, ja és mig g.2**: demostra que tot torna sol després de reiniciar.

### Pas 2 · La matriu de proves des d'un client

<span class="etq etq-maquina">Màquina</span> US3-DEMO fa de client (o UD1-DEMO, si té la Host-Only). **Eina:** `vagrant ssh us3`.

```bash
H=192.168.6X
echo "--- DNS primari";    dig @$H.11 us4.xxx.yyy +short
echo "--- DNS invers";     dig @$H.11 -x $H.14 +short
echo "--- DNS secundari";  dig @$H.12 xxx.yyy SOA +short
echo "--- Web US1";        curl -s -o /dev/null -w '%{http_code}\n' http://$H.11/
echo "--- Proxy US2";      curl -sI http://$H.12/ | grep -iE '^HTTP|^Server'
echo "--- Passarel·la";    ip route get 1.1.1.1 | head -1
echo "--- TFTP US4";       cd /tmp && tftp $H.14 -c get undionly.kpxe && ls -l /tmp/undionly.kpxe
echo "--- HTTP US4";       curl -s http://$H.14/boot.ipxe | head -1
```

<span class="etq etq-fa">Què fa</span> Totes les proves del g.2, una per línia, des d'**una màquina que no és el servidor**, amb un títol abans de cada resultat. (A US3 cal `tftp-hpa`: `sudo apt-get install -y tftp-hpa`.)

<span class="etq etq-veure">Què has de veure</span> `192.168.6X.14`, `us4.xxx.yyy.`, el serial, `200`, `HTTP/1.1 200 OK` + `Server: nginx`, `via 192.168.6X.11`, el fitxer descarregat i `#!ipxe`. Ensenya com es passa a una taula de la memòria: servei · prova · des d'on · resultat esperat · resultat obtingut.

### Pas 3 · Reproduir: destroy + up

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal.

```bash
vagrant destroy -f us2
vagrant up us2
vagrant ssh us3 -c "dig @192.168.6X.12 us4.xxx.yyy +short; curl -sI http://192.168.6X.12/ | head -1"
```

<span class="etq etq-fa">Què fa</span> Esborra US2 i la torna a crear de zero amb el Vagrantfile.

<span class="etq etq-veure">Què has de veure</span> En uns minuts, US2 torna amb la seva IP (reserva DHCP), les zones copiades i el proxy funcionant, **sense haver tocat res a mà**. Remarca: per això el d.2 demana que els serveis siguin a la provisió.

### Pas 4 · La fitxa de l'i.1 generada des de les màquines

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal.

```bash
vagrant ssh us1 -c "sudo ss -tulpn | grep -E 'named|dhcpd|apache2' | awk '{print \$1, \$5, \$7}' | sort -u"
vagrant ssh us1 -c "for s in named isc-dhcp-server apache2; do p=\$(systemctl show -p MainPID --value \$s); ps -o pid=,ppid=,user=,nlwp=,comm= -p \$p; done"
vagrant ssh us1 -c "systemctl cat named | grep -E '^(After|Wants|Requires)='"
```

<span class="etq etq-fa">Què fa</span> Per a US1, els ports on escolta cada servei i el procés; el PID, el pare, l'usuari, els fils i el nom de cada servei; i les dependències declarades a la unitat de systemd del DNS.

<span class="etq etq-veure">Què has de veure</span> Les dades de les columnes *Procés · usuari* i *Port* de la fitxa de l'i.1 (model a la guia de l'alumnat). Els fitxers de configuració i la línia de provisió els tens al projecte. Explica que una fitxa bona es pot **comprovar** amb aquestes mateixes ordres.

### Pas 5 · Fallada controlada 1: el DHCP cau

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal.

```bash
vagrant ssh us1 -c "sudo systemctl stop isc-dhcp-server"
vagrant ssh us2 -c "ip -4 -br address show enp0s8"
vagrant ssh us2 -c "sudo networkctl renew enp0s8; sleep 5; ip -4 -br address show enp0s8"
vagrant ssh us1 -c "sudo systemctl start isc-dhcp-server"
```

<span class="etq etq-fa">Què fa</span> Atura el DHCP, mira l'adreça d'US2, li fa demanar una renovació i torna a engegar el DHCP.

<span class="etq etq-veure">Què has de veure</span> **US2 continua tenint la seva IP**: la concessió (*lease*) encara és vàlida i la manté fins que caduca (`default-lease-time 600`). És una conclusió interessant per a l'i.2: el DHCP no és crític **en aquell instant**, però ho és quan caduquen les concessions o quan arrenca una màquina nova (com UD2).

### Pas 6 · Fallada controlada 2: US1 sencera cau

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal.

```bash
vagrant halt us1
vagrant ssh us2 -c "ping -c2 -W2 1.1.1.1; dig @192.168.6X.12 us4.xxx.yyy +short"
vagrant ssh us3 -c "curl -s -m3 -o /dev/null -w '%{http_code}\n' http://192.168.6X.12/"
vagrant up us1
```

<span class="etq etq-fa">Què fa</span> Apaga US1 i comprova, des de les altres, què continua funcionant i què no. Després la torna a engegar (`up` sobre una màquina existent no reprovisiona).

<span class="etq etq-veure">Què has de veure</span> 

- **Internet** des d'US2: falla o va per la NAT, segons la ruta (si la ruta via US1 encara hi és, el ping falla). Explica-ho amb `ip route`.
- **DNS secundari**: continua responent.
- **Proxy d'US2**: retorna **502** (NGINX funciona però el servidor de darrere, US1, no hi és).

Omple amb la classe tres files de la matriu de l'i.2 amb aquests resultats.

### Pas 7 · (Si tens WS1-DEMO) Fallada controlada 3: el reenviador

<span class="etq etq-maquina">Màquina</span> US1-DEMO i WC1-DEMO. **Eina:** `vagrant ssh us1` i PowerShell a WC1-DEMO.

```bash
sudo systemctl stop named
```

A WC1-DEMO:

```powershell
Clear-DnsClientCache
Resolve-DnsName www.debian.org
Resolve-DnsName ws1-demo.demo.xxx.yyy
```

A US1: `sudo systemctl start named`.

<span class="etq etq-veure">Què has de veure</span> WC1 **no** resol `www.debian.org` (WS1 reenvia a US1, que no respon), però **sí** el nom del domini (WS1 n'és l'autoritat). És la dependència RA1 ↔ RA2 que ha de sortir al mapa de l'i.2.

### Pas 8 · El mapa

<span class="etq etq-maquina">Màquina</span> Pissarra. **Eina:** —.

Amb la classe, dibuixa el mapa de dependències (model a la guia de l'alumnat, pàgina de l'i.2) i marca amb un color les tres fletxes que acabes de **demostrar** (passos 5, 6 i 7). Missatge: un mapa amb fletxes demostrades val més que un mapa bonic.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. Provisió `estat` afegida i `vagrant reload` fet (pas 1).
2. US2 reconstruïda i funcionant (pas 3): `vagrant ssh us2 -c "systemctl is-active named nginx"`.
3. DHCP d'US1 tornat a engegar (pas 5): `vagrant ssh us1 -c "systemctl is-active isc-dhcp-server"`.
4. US1 tornada a aixecar (pas 6): `vagrant status`.
5. `named` d'US1 tornat a engegar (pas 7).

## Què han d'entendre els alumnes

- Una prova vàlida es fa des d'un client i té un resultat esperat i un d'obtingut.
- La provisió *always* amb l'estat dels serveis demostra la persistència a cada arrencada.
- `destroy` + `up` és la prova del d.2.
- Una dependència es documenta millor quan s'ha provocat la fallada i s'ha observat l'efecte.

## Riscos i mitigació

- Fes les fallades controlades d'una en una i torna a engegar el servei abans de passar a la següent.
- Abans d'un `destroy`, comprova que tot el que necessites és al projecte (no a dins de la VM).

## Si alguna cosa falla

| Símptoma | Què fer |
|---|---|
| `networkctl renew` no existeix | Fes `sudo netplan apply` |
| Després del `destroy` + `up`, US2 no té IP | US1 no estava engegada, o la MAC no coincideix amb la reserva |
| La provisió `estat` diu `failed` en algun servei | Mira'n el registre: `vagrant ssh usN -c "sudo journalctl -u <servei> -n 20 --no-pager"` |
