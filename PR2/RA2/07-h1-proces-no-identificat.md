[M06](../../README.md) › **Projecte 2 (PR2)** › [RA2 · Processos i alta disponibilitat](README.md)

[← Anterior: g.1](06-g1-proves-cluster.md) · [Inici](README.md) · [Següent: i.1 →](08-i1-documentacio-ha.md)

# h.1 · Detectar i aturar un procés no identificat i eliminar-ne la persistència

> **Què has de saber:** Detectar en una màquina del PR2 un procés que no hauria de ser-hi (per exemple, una connexió cap a fora que s'engega sola), identificar-lo, aturar-lo i eliminar el mecanisme que el torna a engegar (cron o tasques programades).

**Què demana la rúbrica:** *Proposta PR2 (fila nova, criteri h del currículum): detecta i atura un procés no identificat (una sessió inversa o una persistència a cron o a les tasques programades de l'entorn d'atacs): l'identifica (`ps`, `ss -tp`, `netstat -ano`), el finalitza i elimina la persistència.*

### Què és

A l'entorn d'atacs de la Fita 2 (assignatura de seguretat) s'aconsegueix entrar en una màquina i deixar-hi un **procés que es connecta cap a l'atacant** (una *sessió inversa*) i un mecanisme perquè **torni a engegar-se** si s'atura o es reinicia (*persistència*). A la RA2 et toca la **part de l'administrador**: trobar-lo, saber què és, aturar-lo i treure'n la persistència.

**Per què no n'hi ha prou amb `kill`.** Si el procés té persistència (una línia de cron que l'engega cada minut, una tasca programada de Windows), el tornaràs a tenir al cap d'un minut. Cal trobar **qui l'engega**.

### Com es fa al PR2

#### Linux

**1. Detectar-lo.** Connexions establertes cap a fora i el procés que les té:

```bash
sudo ss -tpn state established          # -p: quin procés té cada connexió
ps -ef --forest | less                  # l'arbre: qui és fill de qui
```

Busca connexions cap a adreces que no són dels teus serveis, processos que s'executen des de `/tmp` o `/dev/shm`, noms que imiten els del sistema.

**2. Identificar-lo.** Amb `/proc` ([e.1](04-e1-proc.md)): `exe`, `cmdline`, `PPid`.

**3. Trobar la persistència.**

```bash
sudo crontab -l ; sudo crontab -l -u <usuari>      # crontab de root i de l'usuari
ls -l /etc/cron.d /etc/cron.hourly /var/spool/cron/ 2>/dev/null
systemctl list-timers --all                         # temporitzadors de systemd
systemctl list-unit-files --state=enabled | less    # serveis que s'engeguen sols
```

**4. Aturar-lo, en aquest ordre.** Primer la persistència, després el procés:

```bash
sudo crontab -e -u <usuari>       # esborra la línia (copia-la abans per a la memòria)
sudo kill <PID>                   # SIGTERM; si no acaba: sudo kill -9 <PID>
sudo mv /tmp/.cache/upd /root/quarantena/    # guarda'l, no l'esborris: és una evidència
```

**5. Comprovar** al cap de dos minuts que no ha tornat: `ss -tpn`, `pgrep -f upd`.

#### Windows

```powershell
netstat -ano | findstr ESTABLISHED                     # l'última columna és el PID
Get-NetTCPConnection -State Established | Select-Object RemoteAddress, RemotePort, OwningProcess
Get-Process -Id <PID> | Select-Object Name, Path, StartTime
Get-CimInstance Win32_Process -Filter "ProcessId=<PID>" | Select-Object CommandLine, ParentProcessId
Get-ScheduledTask | Where-Object State -ne Disabled | Select-Object TaskName, TaskPath
Unregister-ScheduledTask -TaskName <nom> -Confirm:$false
Stop-Process -Id <PID>
```

També: *Programador de tasques* (`taskschd.msc`) i la clau `Run` del registre (`HKCU\Software\Microsoft\Windows\CurrentVersion\Run`).

### Com es comprova

- Les sortides que **detecten** el procés i la connexió.
- La identificació (`/proc` o `Get-CimInstance`) i la **persistència** trobada.
- Les ordres que l'aturen, en l'ordre correcte, i la prova que **no torna**.
- Una frase: com evitaries que tornés a passar.

### Errors habituals

- Fer `kill` i prou: torna al cap d'un minut.
- Esborrar el fitxer sense guardar-ne cap evidència.
- Fer-ho en una màquina real o de producció: només a l'entorn d'atacs del projecte.


---
[← Anterior: g.1](06-g1-proves-cluster.md) · [Inici](README.md) · [Següent: i.1 →](08-i1-documentacio-ha.md)
