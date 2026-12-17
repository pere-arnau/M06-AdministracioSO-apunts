# Demo 1 · SSH a Linux de zero: servei, primera connexió, claus, configuració segura i gestió

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** c.1 · d.1 · e.1 · f.1 · base d'a.3 i h.1  
    :lucide-clock-3: **Durada aproximada:** 75–90 min  
    :lucide-calendar: **Sessió 1 · SSH**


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

Ensenyar **a mà, en una sola màquina (US2-DEMO)**, tot el que després s'automatitza: el servei SSH, un **compte nominal**, la primera connexió i l'**empremta** del servidor, el **parell de claus**, la **configuració segura** sense quedar-se fora, la **gestió** (qui hi és, registres, expulsar) i la **transferència de fitxers**. A la demo 2, Ansible farà el mateix a les quatre màquines.

## Què necessites

- El projecte Vagrant `pr1-ra3` de la RA3 amb US1-DEMO i US2-DEMO engegades (`vagrant status` → *running*).
- El terminal del portàtil projectat, amb lletra gran.

### Pas 1 · El servei SSH d'US2

<span class="etq etq-maquina">Màquina</span> Portàtil → US2-DEMO. **Eina:** terminal del portàtil.

```bash
cd pr1-ra3
vagrant ssh us2
dpkg -l openssh-server | tail -1
systemctl status ssh --no-pager
systemctl is-enabled ssh.socket ssh
sudo ss -tlnp | grep ':22 '
```

<span class="etq etq-fa">Què fa</span> Entra a US2; comprova que el paquet del servidor SSH hi és (`ii` = instal·lat); mostra l'estat del servei, si arrenca sol i que escolta al port 22.

<span class="etq etq-veure">Què has de veure</span> `ii  openssh-server`; `active (running)` (o, si encara no s'hi ha connectat ningú, `ssh.socket` *active (listening)*); `enabled`; i una línia `LISTEN ... *:22` o `0.0.0.0:22`.

Explica: a les versions recents d'Ubuntu, `ssh.socket` escolta el 22 i engega `ssh.service` quan arriba la primera connexió. **Això és d.1 per a Ubuntu:** instal·lat, habilitat i escoltant.

### Pas 2 · Un compte nominal

<span class="etq etq-maquina">Màquina</span> US2-DEMO (`vagrant@us2`). **Eina:** terminal.

```bash
sudo adduser apuig
sudo usermod -aG sudo apuig
id apuig
```

<span class="etq etq-fa">Què fa</span> Crea l'usuari `apuig` (et demana una contrasenya: posa'n una de laboratori i el nom complet *Anna Puig*; la resta, Enter), li dona permís de `sudo` i en mostra els grups.

<span class="etq etq-veure">Què has de veure</span> `uid=1002(apuig) gid=1002(apuig) groups=1002(apuig),27(sudo)` (els números poden canviar).

Pregunta a la classe: *per què no entrem com a root o com a vagrant?* (cada persona el seu compte: f.1).

### Pas 3 · Es pot entrar amb contrasenya?

<span class="etq etq-maquina">Màquina</span> US2-DEMO. **Eina:** terminal.

```bash
sudo sshd -T | grep -E "^passwordauthentication|^permitrootlogin|^pubkeyauthentication"
```

<span class="etq etq-fa">Què fa</span> `sshd -T` mostra la configuració **efectiva** (la que s'aplica de veritat, després de llegir tots els fitxers).

<span class="etq etq-veure">Què has de veure</span> `pubkeyauthentication yes`, `permitrootlogin without-password` (o `no`) i `passwordauthentication yes` o `no`.

Si surt `passwordauthentication no`, per a la demo obre-la **temporalment** (es treu al pas 7):

```bash
echo "PasswordAuthentication yes" | sudo tee /etc/ssh/sshd_config.d/05-demo-temporal.conf
sudo sshd -t && sudo systemctl reload ssh
```

<span class="etq etq-falla">Si no surt</span> `sshd: command not found` → escriu el camí sencer: `sudo /usr/sbin/sshd -T`.

### Pas 4 · Primera connexió i empremta del servidor

<span class="etq etq-maquina">Màquina</span> Primer US2-DEMO, després el portàtil. **Eina:** terminal.

A US2, apunta l'empremta (la projectes):

```bash
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
exit
```

Al **portàtil** (ja fora d'US2):

```bash
ssh apuig@192.168.60.12
```

<span class="etq etq-fa">Què fa</span> La primera ordre mostra l'**empremta** de la clau del servidor. La connexió des del portàtil pregunta *Are you sure you want to continue connecting (yes/no)?* i mostra una empremta `SHA256:...`.

<span class="etq etq-veure">Què has de veure</span> **la mateixa empremta** a les dues bandes. Escriu `yes`, després la contrasenya d'`apuig`. El prompt canvia a `apuig@us2:~$`.

Explica: el client desa l'empremta a `~/.ssh/known_hosts`. Si un dia canvia (algú s'ha fet passar pel servidor... o has fet `vagrant destroy`), SSH avisarà amb *REMOTE HOST IDENTIFICATION HAS CHANGED* (h.1).

Surt amb `exit`.

### Pas 5 · El parell de claus de l'administrador

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal del portàtil.

```bash
ssh-keygen -t ed25519 -C "apuig@pr1"
```

<span class="etq etq-fa">Què fa</span> Crea la clau **privada** `~/.ssh/id_ed25519` i la **pública** `~/.ssh/id_ed25519.pub`. Et demana una frase de pas: per a la demo pots deixar-la buida (Enter dues vegades), però explica que en un equip real s'hi posa.

<span class="etq etq-veure">Què has de veure</span> `Your identification has been saved in ...id_ed25519` i un dibuix (*randomart*).

<span class="etq etq-falla">Si no surt</span> Si et pregunta `Overwrite (y/n)?`, **respon `n`**: ja tens una clau i la sobreescriuries. Fes servir la que tens.

```bash
cat ~/.ssh/id_ed25519.pub
```

A Windows: `type $env:USERPROFILE\.ssh\id_ed25519.pub`. Projecta-la: **la pública es pot ensenyar**; la privada, mai.

### Pas 6 · Copiar la clau pública a mà (el que després farà Ansible)

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal del portàtil.

A **Linux o macOS**:

```bash
ssh-copy-id apuig@192.168.60.12
```

A **Windows** (PowerShell, tot en una línia):

```powershell
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh apuig@192.168.60.12 "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

<span class="etq etq-fa">Què fa</span> Afegeix la clau pública al fitxer `~/.ssh/authorized_keys` d'`apuig` a US2 (demana la contrasenya per última vegada) i deixa els permisos que SSH exigeix (700 per a la carpeta, 600 per al fitxer).

Prova-ho:

```bash
ssh -o BatchMode=yes apuig@192.168.60.12 hostname
```

<span class="etq etq-veure">Què has de veure</span> `us2`, **sense** que et demani res. `BatchMode=yes` vol dir «no preguntis mai contrasenya»: si entra, és per clau.

<span class="etq etq-falla">Si no surt</span> `Permission denied (publickey,password)` → a US2, `ls -la /home/apuig/.ssh` (ha de ser `drwx------` i `-rw-------`, propietari `apuig`).

### Pas 7 · Configuració segura sense quedar-se fora

<span class="etq etq-maquina">Màquina</span> Portàtil i US2-DEMO. **Eina:** **dos** terminals del portàtil.

**Terminal A** (la sessió de reserva, no la tanquis fins al final del pas):

```bash
ssh apuig@192.168.60.12
```

A la mateixa finestra (ja a US2):

```bash
sudo rm -f /etc/ssh/sshd_config.d/05-demo-temporal.conf
sudo nano /etc/ssh/sshd_config.d/10-pr1.conf
```

Escriu:

```text
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
MaxAuthTries 3
```

Desa (Ctrl + O, Enter) i surt (Ctrl + X). Ara:

```bash
sudo sshd -t && echo "SINTAXI CORRECTA"
sudo systemctl reload ssh
sudo sshd -T | grep -E "^passwordauthentication|^permitrootlogin"
```

<span class="etq etq-fa">Què fa</span> Treu el fitxer temporal del pas 3; crea la configuració pròpia (cap root, només claus, tres intents); **valida la sintaxi abans d'aplicar-la** i recarrega el servei **sense tallar** les sessions obertes.

<span class="etq etq-veure">Què has de veure</span> `SINTAXI CORRECTA`, i `passwordauthentication no` i `permitrootlogin no`.

**Terminal B** (una connexió nova, per comprovar):

```bash
ssh -o BatchMode=yes apuig@192.168.60.12 hostname
ssh -o PubkeyAuthentication=no apuig@192.168.60.12
```

<span class="etq etq-veure">Què has de veure</span> La primera torna `us2`; la segona diu `Permission denied (publickey)`: **la contrasenya ja no serveix**.

Ara ja pots tancar el terminal A (`exit`).

<span class="etq etq-falla">Si no surt</span> `Missing privilege separation directory: /run/sshd` → `sudo mkdir -p /run/sshd` i torna a fer `sshd -t` (passa quan SSH s'activa per socket). Si `sshd -t` dona un altre error, **no** facis el `reload`: llegeix la línia que diu i corregeix el fitxer. Si et quedes fora: `vagrant ssh us2` (fa servir la clau de Vagrant) i esborra `10-pr1.conf`.

Explica per què el fitxer es diu `10-...`: OpenSSH aplica el **primer** valor que troba i llegeix els fitxers per ordre alfabètic; si hi hagués un `50-cloud-init.conf` amb `PasswordAuthentication yes`, el nostre guanya.

### Pas 8 · Gestionar el servei: qui hi és i qui hi ha entrat

<span class="etq etq-maquina">Màquina</span> US2-DEMO (entra amb `ssh apuig@192.168.60.12` des del portàtil). Obre també una segona sessió des d'un altre terminal.

```bash
who
w
sudo ss -tnp state established '( sport = :22 )'
last -n 5
sudo journalctl -u ssh --since "-30 min" --no-pager | tail -n 15
```

<span class="etq etq-fa">Què fa</span> `who` i `w`: usuaris connectats ara (amb el terminal `pts/N` i l'adreça d'origen); `ss`: les connexions TCP establertes al port 22; `last`: últims inicis de sessió; `journalctl`: registre del servei (inicis correctes, claus acceptades, intents fallits).

<span class="etq etq-veure">Què has de veure</span> Dues línies d'`apuig` des de `192.168.60.1` (el portàtil); al registre, `Accepted publickey for apuig from 192.168.60.1` i el `Failed`/`Permission denied` de la prova del pas 7.

Expulsa la segona sessió:

```bash
who
sudo pkill -KILL -t pts/1
```

(Canvia `pts/1` pel terminal de l'**altra** sessió, no el teu.)

<span class="etq etq-veure">Què has de veure</span> A l'altre terminal, `Connection to 192.168.60.12 closed`.

### Pas 9 · Transferir fitxers pel canal xifrat

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal del portàtil.

```bash
echo "Prova RA4" > prova-ra4.txt
scp prova-ra4.txt apuig@192.168.60.12:/tmp/
sftp apuig@192.168.60.12
```

Dins d'`sftp`:

```text
ls /tmp
get /etc/hostname hostname-us2.txt
bye
```

<span class="etq etq-fa">Què fa</span> `scp` copia el fitxer a US2; `sftp` obre una sessió de transferència interactiva (`ls`, `get` per baixar, `put` per pujar, `bye` per sortir).

<span class="etq etq-veure">Què has de veure</span> `prova-ra4.txt 100%` i, al portàtil, el fitxer `hostname-us2.txt` amb el text `us2`.

Alternativa gràfica a Windows: **WinSCP** (protocol SFTP, host `192.168.60.12`, usuari `apuig`, *Avançat → SSH → Autenticació →* fitxer de clau privada).

### Pas 10 · Què s'ha negociat (base d'h.1)

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal.

```bash
ssh -v apuig@192.168.60.12 exit 2>&1 | grep -E "kex: algorithm|cipher:|Server host key|Authenticated"
```

<span class="etq etq-fa">Què fa</span> `-v` explica la negociació. Filtrem el mètode d'intercanvi de claus, el xifratge, la clau del servidor i com t'has autenticat.

<span class="etq etq-veure">Què has de veure</span> `kex: algorithm: ...` (p. ex. `sntrup761x25519-sha512` o `mlkem768x25519-sha256`, que són post-quàntics, o `curve25519-sha256`), `cipher: chacha20-poly1305@openssh.com` (o AES-GCM), `Server host key: ssh-ed25519 SHA256:...` (la mateixa empremta del pas 4) i `Authenticated ... using "publickey"`.

**No esborris res:** la demo 2 farà el mateix a les quatre màquines amb Ansible i, a US2, veuràs `ok` (ja està fet).

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. `vagrant ssh us2` i `systemctl is-enabled ssh.socket` → *enabled* → si no, pas 1.
2. `id apuig` a US2 mostra el grup `sudo` → si no, pas 2.
3. Al portàtil existeix `~/.ssh/id_ed25519.pub` → si no, pas 5.
4. `ssh -o BatchMode=yes apuig@192.168.60.12 hostname` torna `us2` → si no, pas 6.
5. `ssh -o PubkeyAuthentication=no apuig@192.168.60.12` diu *Permission denied (publickey)* → si no, pas 7.
6. Al portàtil hi ha `hostname-us2.txt` → si no, pas 9.
