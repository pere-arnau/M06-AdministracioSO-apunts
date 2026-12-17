# Demo 8 · Proves entre sistemes heterogenis (també des del mòbil), xifratge i documentació

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** g.1 · h.1 · b.1 · a.1 · i.1  
    :lucide-clock-3: **Durada aproximada:** 75–90 min (es pot partir en dues sessions)  
    :lucide-calendar: **Sessió 6 · Tancament**


!!! warning "Avís"
    Les ordres d'aquesta demo s'han contrastat amb la documentació oficial, però **no s'han provat al laboratori**. Fes-la sencera una vegada abans de la classe, amb el teu portàtil, i apunta qualsevol diferència. Les demos són perquè les facis davant de la classe i, després, l'alumnat les repeteixi amb les seves màquines.

## Valors d'aquesta demo

Substitueix-los pels del teu laboratori abans de començar. Al text, el que has de canviar va entre `< >` o porta una **X**. Són els mateixos valors que les demos de la RA1 i de la RA3.

| Element | Valor de la demo | Comentari |
|---|---|---|
| Número de grup (X) | `0` per al laboratori del professor | Host-Only **192.168.6X.0/24** (aquí 192.168.60.0) · interna **192.168.15X.0/24** (aquí 192.168.150.0) |
| Portàtil (adaptador Host-Only) | `192.168.60.1` | La posa VirtualBox: cap VM la fa servir |
| WS1-DEMO | `192.168.60.10` | Windows Server 2025, DC del domini `demo.xxx.yyy` (NetBIOS `DEMO`) de les demos de la RA1 |
| US1-DEMO | `192.168.60.11` · br0 `192.168.150.11` | Projecte Vagrant `pr1-ra3` de la RA3 (controlador Ansible) |
| US2-DEMO · US3-DEMO · US4-DEMO | `192.168.60.12` · `.13` · `.14` | Mateix projecte Vagrant |
| WC1-DEMO | `192.168.60.20` | Windows 11 al domini, sessió `DEMO\apuig` |
| UD1-DEMO | `192.168.60.30` | Ubuntu Desktop, DNS = WS1-DEMO |
| Administradors nominals | `apuig` (Anna Puig) i `bsoler` (Bernat Soler) *[FICTÍCIA]* | Els usuaris de les demos de la RA1, a Administradors del domini |
| Zona DNS d'US1 | `xxx.yyy` *[FICTÍCIA]* | `us1.xxx.yyy` … `us4.xxx.yyy` |
| Proxmox del grup | `https://<IP_PROXMOX>:8006` (p. ex. `192.168.150.100`) | Node del CPD a la vmbr0 |

<span class="etq etq-seguretat">Seguretat del laboratori</span> Treballa sempre a la Host-Only i a la interna del grup, mai contra equips de l'aula ni d'Internet. **Fes una instantània de les VM abans de començar** (`vagrant snapshot save abans-ra4` per a les de Vagrant; VirtualBox → *Instantànies* → *Pren* per a WS1, WC1 i UD1).

## Com obrir les eines

- **Terminal del portàtil:** a Windows, botó dret a Inici → *Terminal* (PowerShell; no cal administrador). A Linux o macOS, l'aplicació *Terminal*. Windows 10/11 ja porten `ssh`, `scp` i `ssh-keygen`.
- **Terminal d'una VM de Vagrant:** al terminal del portàtil, dins de la carpeta del projecte (`cd pr1-ra3`), `vagrant ssh us1`. El prompt canvia a `vagrant@us1:~$`. Per sortir, `exit`.
- **Usuari d'Ansible dins d'US1:** `sudo -iu ansible`. El prompt canvia a `ansible@us1:~$`. Per tornar, `exit`.
- **Editor dins d'una VM Linux:** `sudo nano <fitxer>`. Desar: Ctrl + O i Enter. Sortir: Ctrl + X.
- **PowerShell com a administrador (WS1, WC1):** botó dret a Inici → *Terminal (administrador)*. Si surt el control de comptes d'usuari, *Sí*.
- **Consoles de Windows:** Win + R → el nom (`dsa.msc`, `services.msc`, `eventvwr.msc`, `sysdm.cpl`) → Enter.
- **Terminal d'Ubuntu Desktop (UD1):** Ctrl + Alt + T.
- **Web de Proxmox:** navegador → `https://<IP_PROXMOX>:8006` → accepta l'avís del certificat (*Avançat → Continua*).

## Objectiu

Tancar la RA4: (1) omplir la **matriu heterogènia** de g.1 amb **proves reals**, inclosa una des del **mòbil**; (2) **demostrar el xifratge** (h.1): veure un protocol en clar i un de xifrat, i comprovar empremtes i certificats; (3) ensenyar com es documenten b.1, a.1 i i.1. Moltes proves ja s'han fet a les demos 1–7: aquí es recullen a la matriu.

## Què necessites

- Totes les màquines de les demos anteriors (US1–US4, WS1, WC1, UD1) i el Proxmox.
- Un **mòbil** amb una app SSH (p. ex. *Termius*) i connectat a una wifi que arribi al Proxmox (la seva targeta de l'aula), o accés a la instància d'AWS.
- A UD1, els paquets de Kerberos i LDAP de la demo 7 de la RA1 (`krb5-user`, `ldap-utils`, `libsasl2-modules-gssapi-mit`).

### Pas 1 · Els tipus de sistemes i la matriu buida (pissarra)

<span class="etq etq-maquina">Màquina</span> Pissarra o projector.

| Sistema | Propietari / lliure | Servidor / escriptori / mòbil |
|---|---|---|
| WS1 | Propietari | Servidor |
| WC1 | Propietari | Escriptori |
| US1–US4, Proxmox | Lliure | Servidor |
| UD1 | Lliure | Escriptori |
| Mòbil | Propietari o mixt | Mòbil |

Dibuixa la matriu *origen → destí | prova | mètode | heterogènia o homogènia | per què / alternativa* i omple-la a mesura que fas els passos. A la guia (g.1) hi ha el model complet.

### Pas 2 · Windows escriptori → Linux servidor (WC1 → US1)

<span class="etq etq-maquina">Màquina</span> WC1-DEMO (sessió `DEMO\apuig`). **Eina:** PowerShell (no cal administrador).

```powershell
ssh-keygen -t ed25519 -C "apuig@wc1"
type $env:USERPROFILE\.ssh\id_ed25519.pub
```

<span class="etq etq-fa">Què fa</span> Crea la clau d'`apuig` **en aquest equip** i en mostra la pública.

Copia la línia (VirtualBox → *Dispositius → Porta-retalls compartit → Bidireccional*) i **afegeix-la com a segona línia** a `pr1-ra3/ansible/claus-admins/apuig.pub` del portàtil. Després, a US1 (usuari `ansible`):

```bash
ansible-playbook /vagrant/ansible/admins.yml
```

Torna a WC1:

```powershell
ssh -o BatchMode=yes apuig@192.168.60.11 "hostnamectl --static; systemctl is-active named"
```

<span class="etq etq-veure">Què has de veure</span> El playbook amb `changed` a les quatre màquines (una clau més) i, a WC1, `us1` i `active`. **Heterogènia:** propietari escriptori → lliure servidor. Explica: *una persona amb dos equips = dues línies al seu `.pub`*.

<span class="etq etq-falla">Si no surt</span> `Permission denied (publickey)` → el `.pub` té la línia trencada en dues (el porta-retalls ha afegit un salt): ha de ser **una** línia per clau.

### Pas 3 · Linux escriptori → Windows servidor (UD1 → WS1), tres maneres

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal i Remmina.

1. **RDP:** ja fet a la demo 6 (Remmina, `bsoler`).
2. **SSH:** ja fet a la demo 4, pas 6 (`ssh -l apuig@demo.xxx.yyy ws1-demo.demo.xxx.yyy`).
3. **LDAP amb Kerberos** (consultar l'AD des de Linux):

```bash
kinit apuig@DEMO.XXX.YYY
klist
ldapsearch -LLL -Y GSSAPI -H ldap://ws1-demo.demo.xxx.yyy -b "DC=demo,DC=xxx,DC=yyy" "(sAMAccountName=bsoler)" memberOf
```

<span class="etq etq-fa">Què fa</span> `kinit` obté un tiquet Kerberos (el domini en **majúscules**); `ldapsearch -Y GSSAPI` s'autentica amb el tiquet (la connexió va **signada i xifrada**) i mostra els grups de `bsoler`.

<span class="etq etq-veure">Què has de veure</span> A `klist`, un tiquet `krbtgt/DEMO.XXX.YYY`; a `ldapsearch`, `SASL/GSSAPI authentication started` i `memberOf: CN=Domain Admins,...` (o el nom en el teu idioma).

<span class="etq etq-falla">Si no surt</span> `Local error` o `Server not found in Kerberos database` → fes servir el **nom** del DC, no la IP; `No credentials cache found` → torna a fer `kinit`.

### Pas 4 · Les proves homogènies i la seva alternativa

<span class="etq etq-maquina">Màquina</span> Pissarra (les proves ja s'han fet).

| Prova homogènia | On s'ha fet | Alternativa heterogènia |
|---|---|---|
| WC1 → WS1 (RSAT, PowerShell Remoting, MSTSC) | Demos 4, 5 i 6 | UD1 → WS1: Remmina, SSH i `ldapsearch` (pas 3) |
| US1 → US2–US4 (Ansible per SSH) | Demo 2 | WC1 → US1–US4 per SSH (pas 2); Ansible també es pot executar des d'un WSL |

### Pas 5 · Des del mòbil

<span class="etq etq-maquina">Màquina</span> El mòbil. **Eina:** navegador i app SSH.

**Mòbil → Proxmox (web):** connecta el mòbil a la wifi que arriba a la targeta de l'aula del Proxmox i obre `https://<IP_PROXMOX_AULA>:8006` → accepta el certificat → entra amb `apuig@pve`. Proxmox mostra una **vista per a mòbil**.

**Mòbil → AWS EC2 (SSH):** a l'app SSH, **genera una clau nova al mòbil** (no hi copiïs la teva clau privada) → copia'n la pública → afegeix-la a `~/.ssh/authorized_keys` de la instància (des del portàtil, `ssh -i clau.pem ubuntu@<IP_ELASTICA>`) → connecta des del mòbil a `ubuntu@<IP_ELASTICA>` i fes `uptime`.

<span class="etq etq-veure">Què has de veure</span> La llista de VM del Proxmox al mòbil i/o `uptime` de l'EC2. **Fes captures del mòbil.** Aquest curs la prova des del mòbil és recomanada (no imprescindible per al 3); el curs vinent serà obligatòria.

<span class="etq etq-falla">Si no surt</span> El mòbil no arriba al Proxmox → la wifi no és a la mateixa xarxa que la targeta de l'aula del node: fes la prova de l'AWS.

### Pas 6 · Un protocol en clar i un de xifrat (h.1)

<span class="etq etq-maquina">Màquina</span> US2-DEMO i portàtil. **Eina:** dos terminals.

A US2 (`ssh apuig@192.168.60.12`):

```bash
sudo tcpdump -i any -A -c 20 'tcp port 80'
```

Al portàtil, en un altre terminal:

```bash
curl -s http://192.168.60.12/ -H "Authorization: Basic YXB1aWc6c2VjcmV0" -o /dev/null
```

<span class="etq etq-fa">Què fa</span> `tcpdump -A` mostra el contingut dels paquets que passen pel port 80; `curl` envia una petició HTTP amb una capçalera d'autenticació bàsica (és `apuig:secret` en base64, una contrasenya **inventada**).

<span class="etq etq-veure">Què has de veure</span> A US2, en text llegible, `GET / HTTP/1.1`, `Host: 192.168.60.12` i `Authorization: Basic YXB1aWc6c2VjcmV0`. Descodifica-la davant la classe: `echo YXB1aWc6c2VjcmV0 | base64 -d` → `apuig:secret`.

Ara el mateix amb SSH:

```bash
sudo tcpdump -i any -A -c 20 'tcp port 22 and not host 192.168.60.1'
```

i des d'US1 (`ssh apuig@192.168.60.11`): `ssh -o BatchMode=yes apuig@192.168.60.12 hostname`.

<span class="etq etq-veure">Què has de veure</span> Només caràcters sense sentit (a part de la versió `SSH-2.0-OpenSSH_...` del principi): **tot va xifrat**. (El filtre `not host 192.168.60.1` amaga la teva pròpia sessió des del portàtil.)

<span class="etq etq-falla">Si no surt</span> `tcpdump: command not found` → `sudo apt install -y tcpdump`. Si US2 no té web al port 80, fes-ho contra US1 (Apache).

### Pas 7 · Empremtes i certificats

<span class="etq etq-maquina">Màquina</span> Portàtil, US2, Proxmox i WS1. **Eina:** terminals i navegador.

**SSH:**

```bash
ssh -v apuig@192.168.60.12 exit 2>&1 | grep -E "kex: algorithm|cipher:|Server host key|Authenticated"
```

i a US2: `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`.

**Proxmox (HTTPS):** al navegador, el cadenat (o *No segur*) → *Certificat* → apunta l'**empremta SHA-256**. Al Shell del node:

```bash
openssl x509 -in /etc/pve/local/pve-ssl.pem -noout -issuer -fingerprint -sha256
```

**Escriptori remot (TLS):** a WS1, PowerShell:

```powershell
Get-ChildItem "Cert:\LocalMachine\Remote Desktop" | Select-Object Subject, Thumbprint, NotAfter
winrm get winrm/config/service | Select-String "AllowUnencrypted"
```

<span class="etq etq-veure">Què has de veure</span> A SSH, l'algorisme d'intercanvi de claus, el xifratge (`chacha20-poly1305` o `aes256-gcm`) i la **mateixa** empremta a les dues bandes; a Proxmox, el **mateix** SHA-256 al navegador i al node (emissor: la CA pròpia del clúster); a WS1, el certificat de l'Escriptori remot (el que avisa `mstsc` la primera vegada) i `AllowUnencrypted = false` (WinRM no accepta trànsit sense xifrar).

Explica: **comprovar l'empremta la primera vegada** és el que fa útil el xifratge; si acceptes qualsevol certificat, algú es pot posar al mig.

### Pas 8 · Documentar b.1 i h.1

<span class="etq etq-maquina">Màquina</span> Projector (guia de l'alumnat, pàgines b.1 i h.1).

Ensenya les dues taules model i fes-ne tres files amb la classe, triant serveis que **no** són d'accés remot (DNS, DHCP, TFTP): b.1 demana **tots** els serveis de xarxa del projecte. Per a h.1, dues taules: fluxos **xifrats** (amb la comprovació dels passos 6–7) i fluxos **en clar** amb la justificació o la mitigació.

### Pas 9 · Documentar i.1 i, l'últim, a.1

<span class="etq etq-maquina">Màquina</span> Projector (pàgines i.1 i a.1).

1. **i.1** (què s'administra): per a cada sistema, els serveis i processos que administres a distància, el mètode, el compte i un procediment. Fes el procediment *P1 · Administrar un servei d'US1–US4 per SSH* amb la classe.
2. **a.1** (índex dels mètodes) es fa **al final**, quan la memòria té les pàgines definitives: una fila per mètode amb la primera pàgina on surt instal·lat, configurat i emprat.

Remarca: **una evidència pot servir per a diversos apartats**: referencia-la, no la repeteixis.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. A WC1, `ssh -o BatchMode=yes apuig@192.168.60.11 ...` funciona → si no, pas 2.
2. A UD1, `ldapsearch -Y GSSAPI` mostra els grups de `bsoler` → si no, pas 3.
3. Hi ha una captura del mòbil (Proxmox o AWS) → si no, pas 5.
4. Has vist `Authorization: Basic` en clar al port 80 i res llegible al 22 → pas 6.
5. Les empremtes d'SSH i de Proxmox coincideixen a les dues bandes → pas 7.
6. La matriu de la pissarra té totes les files amb prova → passos 1–5.
