# Demo 1 · Processos i serveis a Linux: del PID a l'arrencada

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** d.1 · g.1 · base de tots els d) i g)  
    :lucide-clock-3: **Durada aproximada:** 45–60 min  
    :lucide-calendar: **Sessió 1 · Processos**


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

Que l'alumnat vegi que **un servei és un procés**: on és, qui és el seu pare, en quin estat està, quants fils té, com se li parla amb senyals, com s'engega i s'habilita amb systemd, i com es veu a la seqüència d'arrencada. Tot el que es fa aquí es repeteix després a cada apartat d) i g).

## Què necessites

- Una VM **Ubuntu** qualsevol amb xarxa (UD1-DEMO o una VM de Vagrant: `vagrant ssh us1`). Si encara no tens Vagrant muntat, fes servir UD1-DEMO.
- Connexió a Internet a la VM (per instal·lar `apache2`).
- La pantalla de la VM projectada, amb la lletra del terminal ben gran (Ctrl + + al terminal d'Ubuntu Desktop).

## Passos

### Pas 1 · Veure processos i l'arbre

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal (Ctrl + Alt + T).

```bash
ps -ef | head -15
pstree -p | head -20
echo $$
ps -o pid,ppid,stat,cmd -p $$
```

<span class="etq etq-fa">Què fa</span> 

- `ps -ef | head -15`: llista tots els processos (`-e`) en format complet (`-f`) i en mostra els 15 primers. Columnes: usuari, PID, PPID, hora, terminal, ordre.
- `pstree -p | head -20`: dibuixa l'arbre de processos amb els PID.
- `echo $$`: mostra el PID de l'intèrpret d'ordres on estàs escrivint.
- `ps -o pid,ppid,stat,cmd -p $$`: mostra el PID, el pare, l'estat i l'ordre d'aquest intèrpret.

<span class="etq etq-veure">Què has de veure</span> A dalt de tot, el **PID 1** és `systemd` (o `/sbin/init`, que hi apunta). A l'arbre, tot penja de systemd. El PPID del teu `bash` és el terminal que l'ha obert. Explica: cada procés té un número i un pare.

### Pas 2 · Instal·lar un servei i trobar-ne el procés

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal.

```bash
sudo apt-get update
sudo apt-get install -y apache2
systemctl status apache2 --no-pager
systemctl show -p MainPID --value apache2
ps -o pid,ppid,stat,nlwp,user,cmd -C apache2
```

<span class="etq etq-fa">Què fa</span> 

- `apt-get update` i `install -y apache2`: actualitza la llista de paquets i instal·la el servidor web Apache.
- `systemctl status apache2 --no-pager`: estat del servei. `--no-pager` evita que s'obri el visor i calgui prémer `q`.
- `systemctl show -p MainPID --value apache2`: només el PID principal del servei.
- `ps -o pid,ppid,stat,nlwp,user,cmd -C apache2`: tots els processos que es diuen `apache2`, amb el pare, l'estat, el nombre de fils (`nlwp`) i l'usuari.

<span class="etq etq-veure">Què has de veure</span> `Active: active (running)` i `Main PID: <número>`. A la llista de `ps`, **un procés pare** (usuari `root`, PPID **1**) i **diversos fills** (usuari `www-data`) amb el PPID igual al PID del pare. `NLWP` més gran que 1 als fills: són **multifil**.

Pregunta a la classe: *per què el pare és root i els fills no?* (Resposta: cal ser root per obrir el port 80; després, el treball el fan processos sense privilegis. Això és **mínim privilegi**.)

<span class="etq etq-falla">Si no surt</span> Si `apt-get` diu que no troba el paquet o no té xarxa, comprova `ping -c2 deb.debian.org`. Si no hi ha Internet, mostra el mateix amb el servei `cron`, que ja ve instal·lat: `ps -o pid,ppid,stat,user,cmd -C cron`.

### Pas 3 · L'estat del procés

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal.

```bash
ps -o pid,stat,cmd -C apache2
sleep 300 &
jobs
ps -o pid,ppid,stat,cmd -C sleep
kill -STOP %1
ps -o pid,stat,cmd -C sleep
kill -CONT %1
kill %1
```

<span class="etq etq-fa">Què fa</span> 

- `sleep 300 &`: llança un procés que espera 300 segons, en **segon pla** (`&`). L'intèrpret et torna el prompt i diu `[1] <PID>`.
- `jobs`: llista els treballs (*jobs*) d'aquest terminal.
- `kill -STOP %1`: envia el senyal SIGSTOP al treball 1 (l'atura).
- `kill -CONT %1`: el reprèn (SIGCONT).
- `kill %1`: li envia SIGTERM (acabar).

<span class="etq etq-veure">Què has de veure</span> Els processos d'Apache en estat **S** o **Ss**/**Sl** (dormint, esperant peticions: l'estat normal d'un dimoni). `sleep` primer en **S**, després de SIGSTOP en **T** (aturat) i, en acabar, `jobs` diu `Terminated`. Relaciona-ho amb el diagrama d'estats.

### Pas 4 · /proc: el procés com a fitxers

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal.

```bash
PID=$(systemctl show -p MainPID --value apache2)
echo $PID
head -12 /proc/$PID/status
tr '\0' ' ' < /proc/$PID/cmdline; echo
sudo ls -l /proc/$PID/exe
sudo ls /proc/$PID/fd | wc -l
ls /proc/$PID/task
cat /run/apache2/apache2.pid
```

<span class="etq etq-fa">Què fa</span> 

- `PID=$(...)`: desa el PID principal d'Apache en una variable per no haver-lo d'escriure.
- `head -12 /proc/$PID/status`: nom, estat, PID, PPID, usuari (`Uid`) i nombre de fils (`Threads`).
- `tr '\0' ' ' < /proc/$PID/cmdline`: l'ordre exacta amb què es va llançar el procés (els arguments estan separats per caràcters nuls; `tr` els canvia per espais).
- `ls -l /proc/$PID/exe`: enllaç al fitxer executable.
- `ls /proc/$PID/fd | wc -l`: quants fitxers i sòcols té oberts.
- `ls /proc/$PID/task`: un directori per fil.
- `cat /run/apache2/apache2.pid`: el fitxer on Apache mateix desa el seu PID.

<span class="etq etq-veure">Què has de veure</span> `State: S (sleeping)`, `PPid: 1`, `exe -> /usr/sbin/apache2` i que el número del fitxer `.pid` coincideix amb el `MainPID`. Missatge: **/proc no és al disc**, és una finestra a la memòria del nucli. És el que demana la lletra E de la rúbrica.

### Pas 5 · start, stop, enable: engegat no és habilitat

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal.

```bash
systemctl is-enabled apache2
sudo systemctl disable apache2
systemctl is-enabled apache2 ; systemctl is-active apache2
sudo reboot
```

Torna a entrar a la VM quan hagi arrencat (a UD1-DEMO, inicia sessió i obre el terminal; a Vagrant, `vagrant ssh us1`).

```bash
systemctl is-active apache2
sudo systemctl enable --now apache2
systemctl is-enabled apache2 ; systemctl is-active apache2
ls -l /etc/systemd/system/multi-user.target.wants/ | grep apache2
```

<span class="etq etq-fa">Què fa</span> 

- `disable`: treu l'enllaç que fa arrencar el servei amb el sistema (però **no** l'atura ara).
- `reboot`: reinicia la VM.
- `enable --now`: crea l'enllaç i l'engega ara.
- L'últim `ls` mostra l'enllaç que crea `enable` dins de `multi-user.target.wants`.

<span class="etq etq-veure">Què has de veure</span> Abans del reinici, `disabled` però `active`. Després del reinici, `inactive`: **no ha tornat**. Amb `enable --now`, `enabled` i `active`, i l'enllaç a `multi-user.target.wants`. Aquest és l'error número 1 de la RA2: tenir 1 punt en lloc de 3 perquè el servei no torna després de reiniciar.

### Pas 6 · Senyals: reload contra restart

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal.

```bash
systemctl show -p MainPID --value apache2
sudo systemctl reload apache2
systemctl show -p MainPID --value apache2
sudo systemctl restart apache2
systemctl show -p MainPID --value apache2
journalctl -u apache2 -n 10 --no-pager
```

<span class="etq etq-fa">Què fa</span> 

- `reload`: demana a Apache que torni a llegir la configuració (li envia un senyal) sense aturar el procés principal.
- `restart`: l'atura (SIGTERM) i en crea un de nou.
- `journalctl -u apache2 -n 10`: les 10 últimes línies del registre del servei.

<span class="etq etq-veure">Què has de veure</span> Amb `reload`, el **MainPID és el mateix**; amb `restart`, el MainPID **canvia**. Al registre, les línies *Reloading* i *Stopping/Starting*. Pregunta: *quin dels dos faries en un servidor en producció després de canviar la configuració?* (reload: no talla les connexions).

### Pas 7 · Prioritats

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal.

```bash
nice -n 10 sleep 200 &
ps -o pid,ni,stat,cmd -C sleep
sudo renice -n -5 -p $(pgrep -n sleep)
ps -o pid,ni,stat,cmd -C sleep
kill $(pgrep -n sleep)
```

<span class="etq etq-fa">Què fa</span> `nice -n 10` llança `sleep` amb prioritat més baixa (valor nice 10); `pgrep -n sleep` dona el PID del `sleep` més nou; `renice -n -5` li puja la prioritat (cal `sudo` per baixar de 0); `kill` l'acaba.

<span class="etq etq-veure">Què has de veure</span> La columna `NI` passa de **10** a **−5** i l'estat mostra `N` (prioritat baixa) o `<` (prioritat alta).

### Pas 8 · La seqüència d'arrencada

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal.

```bash
systemd-analyze
systemd-analyze blame | head -8
systemd-analyze critical-chain apache2.service
systemctl list-dependencies apache2.service | head -15
journalctl -b -u apache2 --no-pager | head -5
```

<span class="etq etq-fa">Què fa</span> 

- `systemd-analyze`: quant ha trigat l'arrencada (firmware, nucli, espai d'usuari).
- `blame`: les unitats que han trigat més a engegar-se.
- `critical-chain apache2.service`: la cadena d'unitats que Apache ha hagut d'esperar, amb els temps (`@` = quan va arrencar, `+` = quant va trigar).
- `list-dependencies`: les unitats de què depèn Apache.
- `journalctl -b -u apache2`: el registre d'Apache des d'aquesta arrencada.

<span class="etq etq-veure">Què has de veure</span> A `critical-chain`, Apache penja de `network-online.target` o `network.target`, que penja de la configuració de xarxa. Aquesta sortida, comentada, és l'evidència que proposem per a la lletra G a cada apartat g).

### Pas 9 · Un procés desconegut (seguretat)

<span class="etq etq-maquina">Màquina</span> UD1-DEMO. **Eina:** terminal.

```bash
cp /usr/bin/sleep /tmp/actualitzador
/tmp/actualitzador 600 &
ps -o pid,ppid,user,cmd -C actualitzador
sudo ls -l /proc/$(pgrep actualitzador)/exe
dpkg -S /tmp/actualitzador
kill $(pgrep actualitzador) ; rm /tmp/actualitzador
```

<span class="etq etq-fa">Què fa</span> Simula un procés amb un nom que sembla legítim. `ls -l /proc/<PID>/exe` diu d'on surt el binari i `dpkg -S` busca a quin paquet pertany.

<span class="etq etq-veure">Què has de veure</span> El binari és a `/tmp` i `dpkg -S` diu `no path found`: **no ve de cap paquet**. Missatge: abans de matar, **identifica** (qui, d'on, quins ports). És el criteri h) del currículum.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. Apache instal·lat i en marxa (pas 2): `systemctl is-active apache2`.
2. Cap `sleep` ni `actualitzador` pendent (passos 3, 7 i 9): `pgrep -a sleep` no retorna res.
3. Apache habilitat (pas 5): `systemctl is-enabled apache2` diu `enabled`.
4. Arrencada analitzada (pas 8): `systemd-analyze critical-chain apache2.service` respon.

## Què han d'entendre els alumnes

- Un servei és un procés (o un grup de processos) en segon pla, amb un PID i un pare.
- Engegar (`start`) i habilitar (`enable`) són coses diferents; la RA2 demana les dues.
- `reload` i `restart` són senyals diferents: el PID ho demostra.
- /proc i els registres són l'evidència de la lletra E; `critical-chain`, de la lletra G.

## Riscos i mitigació

- `kill -9` (SIGKILL) només quan SIGTERM no funciona: no deixa netejar fitxers ni sòcols.
- No facis `renice` negatius en processos del sistema sense saber què fas.

## Si alguna cosa falla

| Símptoma | Què fer |
|---|---|
| `systemctl status` s'obre en un visor i no torna | Prem `q`, o afegeix `--no-pager` |
| `pstree` no existeix | `sudo apt-get install -y psmisc` |
| Després del `reboot` no pots entrar per `vagrant ssh` | Espera 30 segons i torna-ho a provar; `vagrant status` ha de dir *running* |
| `renice` diu *Permission denied* | Falta `sudo` (per baixar de 0 cal ser root) |
