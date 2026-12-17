# Demo 1 · Escenari heterogeni: requisits d'integració, matriu de connectivitat i registre d'incidències

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** a.1 · c.1  
    :lucide-clock-3: **Durada aproximada:** 60–75 min  
    :lucide-calendar: **Sessió 1 · Escenaris heterogenis**


!!! warning "Avís"
    Les ordres d'aquesta demo s'han contrastat amb la documentació oficial, però **no s'han provat al laboratori**. Fes-la sencera una vegada abans de la classe, amb el teu portàtil, i apunta qualsevol diferència. Les demos són perquè les facis davant de la classe i, després, l'alumnat les repeteixi amb les seves màquines.

## Valors d'aquesta demo

Substitueix-los pels del teu laboratori abans de començar. Al text, el que has de canviar va entre `< >` o porta una **X**. Són els mateixos valors que les demos de la RA1, la RA3 i la RA4.

| Element | Valor de la demo | Comentari |
|---|---|---|
| Número de grup (X) | `0` per al laboratori del professor | Host-Only **192.168.6X.0/24** (aquí 192.168.60.0) · interna **192.168.15X.0/24** (aquí 192.168.150.0) |
| WS1-DEMO | `192.168.60.10` | Windows Server 2025, DC del domini `demo.xxx.yyy` (NetBIOS `DEMO`), carpeta `C:\Software` compartida com a `Software$` (RA1) |
| US1-DEMO … US4-DEMO | `192.168.60.11` … `.14` · br0 `192.168.150.11` … `.14` | Projecte Vagrant `pr1-ra3` de la RA3 |
| WC1-DEMO · UD1-DEMO | `192.168.60.20` · `192.168.60.30` | Al domini; UD1 amb `nmap` i SSSD |
| Proxmox del grup | `https://192.168.150.100:8006` *[FICTÍCIA]* | Node del CPD a la vmbr0 |
| TrueNAS | `https://192.168.150.101` *[FICTÍCIA]* · VMID `<VMID_TRUENAS>` | VM del Proxmox |
| Recurs NFS | `192.168.150.101:/mnt/backups/BackUps` | Pool `backups`, dataset `BackUps` |
| Administradors nominals | `apuig` (Anna Puig) i `bsoler` (Bernat Soler) *[FICTÍCIA]* | Els usuaris de les demos de la RA1 |

<span class="etq etq-seguretat">Seguretat del laboratori</span> Treballa sempre a la Host-Only i a la interna del grup, mai contra equips de l'aula ni d'Internet. **Fes una instantània de les VM abans de començar** (`vagrant snapshot save abans-ra6` per a les de Vagrant; VirtualBox → *Instantànies* → *Pren* per a WS1, WC1 i UD1; Proxmox → VM del TrueNAS → *Instantànies* → *Fes instantània*).

## Com obrir les eines

- **Terminal del portàtil:** a Windows, botó dret a Inici → *Terminal* (PowerShell; no cal administrador). A Linux o macOS, l'aplicació *Terminal*. Windows 10/11 ja porten `ssh`, `scp` i `ssh-keygen`.
- **Terminal d'una VM de Vagrant:** al terminal del portàtil, dins de la carpeta del projecte (`cd pr1-ra3`), `vagrant ssh us3`. El prompt canvia a `vagrant@us3:~$`. Per sortir, `exit`.
- **Editor dins d'una VM Linux:** `sudo nano <fitxer>`. Desar: Ctrl + O i Enter. Sortir: Ctrl + X.
- **PowerShell com a administrador (WS1, WC1):** botó dret a Inici → *Terminal (administrador)*. Si surt el control de comptes d'usuari, *Sí*.
- **Consoles de Windows:** Win + R → el nom (`dsa.msc`, `services.msc`, `eventvwr.msc`, `sysdm.cpl`) → Enter.
- **Terminal d'Ubuntu Desktop (UD1):** Ctrl + Alt + T.
- **Web de Proxmox:** navegador → `https://<IP_PROXMOX>:8006` → accepta l'avís del certificat (*Avançat → Continua*).
- **Web del TrueNAS:** navegador → `https://<IP_TRUENAS>` → usuari `truenas_admin` (o el que vau crear en instal·lar-lo). La interfície és en anglès.
- **VBoxManage (portàtil):** a Windows, `& "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe" ...` (o afegeix la carpeta al PATH); a Linux i macOS, `VBoxManage` directament.

## Objectiu

Mostrar a la classe **per què** el PR1 barreja sistemes lliures i propietaris i **què necessiten** per entendre's (DNS, hora, ports), i fer en directe una **matriu de connectivitat** en tres nivells (adreça, nom, port) des de Linux i des de Windows. S'acaba provocant dues avaries típiques (tallafoc i hora) i omplint el **registre d'incidències**, que és l'evidència de «resol els problemes» del c.1.

## Què necessites

- WS1-DEMO, WC1-DEMO, UD1-DEMO i US1-DEMO engegades (US3-DEMO si vols provar l'NFS).
- Pissarra o projector amb l'esquema del PR1.

### Pas 1 · Qui fa què, i per què (pissarra)

<span class="etq etq-maquina">Màquina</span> Pissarra. **Eina:** l'esquema del PR1.

Dibuixa dues columnes, **lliures** i **propietaris**, i fes que la classe hi col·loqui cada màquina: US1–US4, Proxmox, TrueNAS, UD1 a la primera; WS1 i WC1 a la segona. Per a cada una, la pregunta del a.1: *per què aquest servei és en aquest sistema?* Apunta dues raons per fila (tècnica i econòmica) i una alternativa.

<span class="etq etq-veure">Què has de veure / decidir amb la classe</span> Una taula amb el format *servei · sistema · per què · alternativa* (és el model de l'a.1 de la guia). Insisteix que **«Linux és gratis» no és una justificació**: també compten les funcions, els estàndards i el suport.

### Pas 2 · Els tres requisits (pissarra)

<span class="etq etq-maquina">Màquina</span> Pissarra.

```text
1. DNS comú     → UD1 i WC1 fan servir WS1; US1 delega grupX.xxx.yyy al WS1
2. Hora         → Kerberos rebutja tiquets amb > 5 min de diferència
3. Ports        → tallafocs oberts NOMÉS als serveis i a les xarxes que toca
```

Pregunta: *si un d'aquests tres falla, què deixa de funcionar?* (UD1 no entra al domini, `kinit` falla, no es munta l'NFS...).

### Pas 3 · Matriu des de Linux

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal (Ctrl + Alt + T).

```bash
ip -br addr ; ip route                                   # adreça i ruta per defecte
resolvectl status | grep -A2 'DNS Servers'                 # el DNS ha de ser 192.168.60.10
ping -c2 192.168.60.10                                   # nivell 1: adreça
resolvectl query ws1.demo.xxx.yyy                        # nivell 2: nom
nc -zv 192.168.60.10 445 ; nc -zv 192.168.60.10 88       # nivell 3: SMB i Kerberos
nmap -p 22,53,80,88,389,445,2049,3389 192.168.60.10-14   # tots els serveis de cop
```

<span class="etq etq-fa">Què fa</span> Comprova els tres nivells de UD1 cap a WS1 i, amb `nmap`, quins ports té oberts cada servidor de la Host-Only.

<span class="etq etq-veure">Què has de veure</span> El DNS és `192.168.60.10`; `ws1.demo.xxx.yyy` resol; 445 i 88 *succeeded*; a `nmap`, WS1 amb 53, 88, 389, 445 i 3389 *open*, i US1 amb 22, 53 i 80.

<span class="etq etq-falla">Si no surt</span> Si `nc` diu *Connection refused*, el servei no escolta; si diu *timed out*, hi ha un tallafoc o la ruta falla. Si `nmap` no hi és: `sudo apt install -y nmap`.

### Pas 4 · Matriu des de Windows

<span class="etq etq-maquina">Màquina</span> WC1-DEMO. **Eina:** PowerShell (no cal administrador).

```powershell
Get-NetIPConfiguration | Select-Object InterfaceAlias, IPv4Address, DNSServer
Test-NetConnection 192.168.60.11                      # US1: adreça
Resolve-DnsName us1.xxx.yyy                           # US1: nom (el resol WS1 reenviant a US1)
Test-NetConnection us1.xxx.yyy -Port 22               # US1: port SSH
Test-NetConnection ws1.demo.xxx.yyy -Port 445         # WS1: port SMB
```

<span class="etq etq-veure">Què has de veure</span> `PingSucceeded : True` i `TcpTestSucceeded : True`; `Resolve-DnsName` torna l'adreça d'US1.

### Pas 5 · Avaria 1: «no hi ha xarxa» (és el tallafoc)

<span class="etq etq-maquina">Màquina</span> UD1-DEMO → WC1-DEMO.

```bash
ping -c2 192.168.60.20                 # 100% packet loss
nc -zv 192.168.60.20 3389              # succeeded (si WC1 té l'Escriptori remot de la RA4) o 445
```

<span class="etq etq-fa">Què fa</span> El ping a WC1 falla però el port respon: Windows 11 bloqueja l'ICMP per defecte al perfil de domini/privat.

<span class="etq etq-veure">Què has de veure / decidir amb la classe</span> *hi ha xarxa o no?* (Sí: el que falla és l'ICMP.) Si vols que WC1 respongui al ping, a WC1 (administrador): `Enable-NetFirewallRule -Name FPS-ICMP4-ERQ-In`, i torna a fer el ping.

Escriu la primera fila del **registre d'incidències** a la pissarra: *data · símptoma · prova que ho aclareix · causa · solució*.

### Pas 6 · Avaria 2: l'hora i Kerberos

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal.

```bash
timedatectl                                          # NTP service: active; System clock synchronized: yes
sudo timedatectl set-ntp false
sudo date -s "+10 minutes"                           # simulem un rellotge desfasat
kinit apuig@DEMO.XXX.YYY                             # Clock skew too great
sudo timedatectl set-ntp true ; sleep 10 ; timedatectl
kinit apuig@DEMO.XXX.YYY && klist                    # ara sí
```

<span class="etq etq-fa">Què fa</span> Desfasa el rellotge 10 minuts, demostra que Kerberos falla i el torna a sincronitzar.

<span class="etq etq-veure">Què has de veure</span> `kinit: Clock skew too great while getting initial credentials`; després de tornar a activar l'NTP, `klist` mostra el tiquet `krbtgt/DEMO.XXX.YYY`.

<span class="etq etq-falla">Si no surt</span> Si el rellotge no torna, `sudo systemctl restart systemd-timesyncd` (o `chronyd` si UD1 fa servir chrony). Si UD1 no sincronitza amb el WS1, revisa `/etc/systemd/timesyncd.conf` (`NTP=192.168.60.10`).

Segona fila del registre d'incidències.

### Pas 7 · La matriu i el registre, a net

<span class="etq etq-maquina">Màquina</span> Projector.

Ensenya el model de matriu i de registre de la guia (pàgina c.1). Remarca: **per noms**, **des de Linux i des de Windows**, i amb **la prova que va aclarir cada problema**.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. UD1-DEMO fa servir 192.168.60.10 com a DNS i resol `ws1.demo.xxx.yyy` (pas 3).
2. `nmap` des d'UD1 mostra els ports dels serveis de WS1 i US1 (pas 3).
3. WC1-DEMO arriba a US1 per nom i pel port 22 (pas 4).
4. El ping d'UD1 a WC1 falla però el port respon, i està apuntat al registre (pas 5).
5. El rellotge d'UD1 torna a estar sincronitzat i `klist` té tiquet (pas 6).
