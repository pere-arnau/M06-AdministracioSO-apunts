# Demo 1 · Planificar tasques a Linux: at, cron i systemd timers

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** Base de b.1, b.2 i d.2 (criteris b, c i d del currículum)  
    :lucide-clock-3: **Durada aproximada:** 60–75 min  
    :lucide-calendar: **Sessió 1 · Teoria**


!!! warning "Avís"
    Les ordres d'aquesta demo s'han contrastat amb la documentació oficial, però **no s'han provat al laboratori**. Fes-la sencera una vegada abans de la classe, amb el teu portàtil, i apunta qualsevol diferència.

## Valors d'aquesta demo

| Element | Valor de la demo | Comentari |
|---|---|---|
| Màquina Linux | US1-DEMO (`vagrant ssh us1`) o qualsevol Ubuntu Server | Només cal `sudo` i Internet per instal·lar `at` |
| Usuari de prova | `alumne` | Es crea al pas 7 per provar les restriccions |
| Carpeta de la demo | `/tmp/demo-ra3` | Tot el que es crea, s'esborra al pas 10 |

## Objectiu

Ensenyar les tres maneres de programar una tasca a Linux (**at** per a una sola vegada, **cron** i **systemd timers** per a tasques repetitives), com es **comprova** que s'ha executat i com es **restringeix** qui pot programar. Tot el que es fa aquí es farà servir a b.1 (apagada), b.2 (comprovació) i d.2 (còpies).

## Què necessites

- Una VM Ubuntu Server engegada (US1-DEMO de Vagrant o qualsevol altra) amb Internet.
- La pantalla del terminal projectada, amb lletra gran.

## Com obrir les eines

- **Terminal de la VM:** des del terminal del portàtil, a la carpeta del projecte Vagrant, `vagrant ssh us1`. Si fas servir una altra VM, la seva consola o `ssh usuari@IP`.
- **Editor:** `sudo nano <fitxer>`. Desar: Ctrl + O i Enter. Sortir: Ctrl + X.

### Pas 1 · Hora i zona horària

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal.

```bash
timedatectl
sudo timedatectl set-timezone Europe/Madrid
date
```

<span class="etq etq-fa">Què fa</span> `timedatectl` mostra l'hora i la zona horària; la segona ordre la posa a Madrid; `date` mostra l'hora actual.

<span class="etq etq-veure">Què has de veure</span> `Time zone: Europe/Madrid (CET, +0100)`.

Explica a la classe: **una tasca programada s'executa a l'hora del sistema**. Si la zona és UTC, l'apagada de les 21:00 es faria a les 22:00.

### Pas 2 · Una tasca puntual amb at

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal.

```bash
sudo apt-get install -y at
mkdir -p /tmp/demo-ra3
echo "date > /tmp/demo-ra3/at.txt" | at now + 1 minute
atq
```

<span class="etq etq-fa">Què fa</span> Instal·la `at`; programa una ordre que s'executarà d'aquí a un minut (escriure la data en un fitxer); `atq` llista les tasques pendents.

<span class="etq etq-veure">Què has de veure</span> A `atq`, una línia amb un número, la data i l'hora de d'aquí a un minut i la lletra `a` (la cua).

Espera un minut i:

```bash
cat /tmp/demo-ra3/at.txt
atq
```

<span class="etq etq-veure">Què has de veure</span> El fitxer té la data i `atq` ja no mostra res (la tasca s'ha executat i ha desaparegut).

<span class="etq etq-falla">Si no surt</span> Si `at.txt` no existeix, mira `systemctl status atd` (el dimoni ha d'estar *active*).

### Pas 3 · Llegir una línia de cron a la pissarra

<span class="etq etq-maquina">Màquina</span> Pissarra. **Eina:** —.

Escriu i explica camp per camp:

```text
# minut  hora  dia_mes  mes  dia_setmana  ordre
  0      21    *        *    1-5          /usr/local/sbin/apagada-jornada.sh
  */5    *     *        *    *            date >> /tmp/demo-ra3/cron.txt
```

Pregunta a la classe: *quan s'executa cada línia?* (dl–dv a les 21:00; cada 5 minuts). Recorda que `/etc/cron.d/` porta un camp més, l'**usuari**.

### Pas 4 · Una tasca de cron de l'usuari

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal.

```bash
crontab -e
```

Si pregunta l'editor, tria **nano** (normalment l'opció 1). Afegeix al final aquesta línia, desa i surt:

```text
* * * * * date >> /tmp/demo-ra3/cron.txt
```

```bash
crontab -l
```

<span class="etq etq-fa">Què fa</span> `crontab -e` obre la taula de tasques del teu usuari; la línia executa `date` **cada minut** i afegeix el resultat al fitxer; `crontab -l` mostra la taula.

<span class="etq etq-veure">Què has de veure</span> La línia que has escrit. Després de dos minuts:

```bash
cat /tmp/demo-ra3/cron.txt
grep CRON /var/log/syslog | tail -3
```

<span class="etq etq-veure">Què has de veure</span> Dues o tres línies amb l'hora, una per minut, i al registre, línies `CRON[...]: (vagrant) CMD (date >> /tmp/demo-ra3/cron.txt)`.

<span class="etq etq-falla">Si no surt</span> Si `syslog` no existeix, fes servir `journalctl -u cron -n 5`.

### Pas 5 · El mateix amb un systemd timer

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal i nano.

Crea el **servei** (què s'executa):

```bash
sudo nano /etc/systemd/system/demo-data.service
```

```ini
[Unit]
Description=Demo RA3: escriu la data

[Service]
Type=oneshot
ExecStart=/bin/sh -c 'date >> /tmp/demo-ra3/timer.txt'
```

Crea el **timer** (quan s'executa):

```bash
sudo nano /etc/systemd/system/demo-data.timer
```

```ini
[Unit]
Description=Demo RA3: cada 2 minuts

[Timer]
OnCalendar=*:0/2

[Install]
WantedBy=timers.target
```

Activa'l:

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now demo-data.timer
systemctl list-timers demo-data.timer
```

<span class="etq etq-fa">Què fa</span> `daemon-reload` fa que systemd llegeixi els fitxers nous; `enable --now` activa el **timer** (ara i a cada arrencada); `list-timers` mostra la propera execució (NEXT) i l'última (LAST).

<span class="etq etq-veure">Què has de veure</span> Una línia amb NEXT d'aquí a menys de 2 minuts i, a UNIT, `demo-data.timer`, i a ACTIVATES, `demo-data.service`.

Insisteix: **s'habilita el `.timer`**, no el `.service`.

<span class="etq etq-falla">Si no surt</span> *Unit demo-data.timer not found*: falta `daemon-reload` o el fitxer té un altre nom.

### Pas 6 · Comprovar l'execució i provar-la a mà

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal.

Després de 2 minuts:

```bash
systemctl list-timers demo-data.timer
cat /tmp/demo-ra3/timer.txt
journalctl -u demo-data.service -n 5 --no-pager
sudo systemctl start demo-data.service
tail -1 /tmp/demo-ra3/timer.txt
```

<span class="etq etq-fa">Què fa</span> Mostra quan s'ha executat (LAST), el resultat i el **registre** de cada execució; després l'executa **a mà**, sense esperar el calendari (així es prova una tasca abans de confiar-hi, b.2).

<span class="etq etq-veure">Què has de veure</span> LAST amb l'hora, línies al fitxer, i al registre `Started demo-data.service` i `Finished demo-data.service` (o `Deactivated successfully`).

Compara-ho amb cron: aquí tens registre per tasca, prova manual i `list-timers`.

### Pas 7 · Calendaris i Persistent

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal.

```bash
systemd-analyze calendar "Mon..Fri 21:00" --iterations=3
systemd-analyze calendar "daily"
systemd-analyze calendar "Sat *-*-1..7 03:00"
```

<span class="etq etq-fa">Què fa</span> Mostra quan s'executaria cada expressió, en hora local i en UTC.

<span class="etq etq-veure">Què has de veure</span> A la primera, tres dies feiners a les 21:00; a la segona, la mitjanit vinent; a la tercera, el primer dissabte del mes vinent a les 03:00.

Explica `Persistent=true` amb un exemple: *si el portàtil estava apagat a mitjanit, una còpia amb `Persistent=true` es fa en engegar-lo (bé per a d.2). Una apagada amb `Persistent=true` s'executaria també en engegar-lo... i apagaria el servidor a primera hora (malament per a b.1).*

### Pas 8 · Restringir qui pot programar

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal.

```bash
sudo adduser --disabled-password --gecos "" alumne
echo "root" | sudo tee /etc/cron.allow
echo "vagrant" | sudo tee -a /etc/cron.allow
sudo -u alumne crontab -l
```

<span class="etq etq-fa">Què fa</span> Crea un usuari de prova; crea `/etc/cron.allow` amb `root` i `vagrant` (si aquest fitxer existeix, **només** aquests usuaris poden fer servir cron); intenta mirar la taula de cron d'`alumne`.

<span class="etq etq-veure">Què has de veure</span> `You (alumne) are not allowed to use this program (crontab)`.

Ensenya també els permisos dels fitxers de tasques del sistema:

```bash
ls -l /etc/systemd/system/demo-data.* /etc/crontab
```

<span class="etq etq-veure">Què has de veure</span> Propietari `root` i permisos `-rw-r--r--`: només root els pot modificar. Pregunta: *què passaria si un usuari pogués escriure en un guió que root executa cada nit?*

### Pas 9 · Informació del sistema que fa servir l'automatització

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal.

```bash
hostnamectl
lscpu | head -5 ; free -h ; df -h / ; lsblk
ls /etc/cron.d /etc/cron.daily
head -3 /proc/meminfo ; ls /sys/class/net
```

<span class="etq etq-fa">Què fa</span> Mostra la informació bàsica del sistema; on són les tasques de cron del sistema; i dos **sistemes de fitxers virtuals** (`/proc`, `/sys`) on el nucli mostra dades com si fossin fitxers.

<span class="etq etq-veure">Què has de veure</span> El nom i la versió del sistema, CPU, memòria i disc; a `/etc/cron.daily`, guions com `logrotate` o `apt-compat` (automatització que el sistema ja porta); i les interfícies de xarxa (`enp0s3`, `enp0s8`...).

### Pas 10 · Netejar

<span class="etq etq-maquina">Màquina</span> US1-DEMO. **Eina:** terminal.

```bash
sudo systemctl disable --now demo-data.timer
sudo rm /etc/systemd/system/demo-data.{service,timer} && sudo systemctl daemon-reload
crontab -r
sudo rm -f /etc/cron.allow ; sudo deluser --remove-home alumne
rm -rf /tmp/demo-ra3
systemctl list-timers | grep demo ; crontab -l
```

<span class="etq etq-veure">Què has de veure</span> Cap línia amb `demo` i `no crontab for vagrant`.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. `timedatectl` mostra Europe/Madrid → si no, pas 1.
2. `/tmp/demo-ra3/at.txt` existeix → si no, pas 2.
3. `crontab -l` mostra la línia de cada minut i `cron.txt` creix → si no, pas 4.
4. `systemctl list-timers demo-data.timer` mostra NEXT i LAST → si no, passos 5 i 6.
5. `sudo -u alumne crontab -l` diu *not allowed* → si no, pas 8.
6. Res de la demo queda al sistema → pas 10.
