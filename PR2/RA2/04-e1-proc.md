[M06](../../README.md) › **Projecte 2 (PR2)** › [RA2 · Processos i alta disponibilitat](README.md)

[← Anterior: d.1](03-d1-inici-cluster-ha.md) · [Inici](README.md) · [Següent: f.1 →](05-f1-control-processos.md)

# e.1 · Fer servir /proc per identificar un procés i el fitxer que l'ha engegat

> **Què has de saber:** Fer servir el directori /proc d'un procés (cmdline, exe, cwd, fd, status) per saber exactament què és, quin fitxer l'ha engegat, des d'on i amb quines connexions, i aplicar-ho al procés no identificat de l'h.1.

**Què demana la rúbrica:** *Proposta PR2 (nova redacció): utilitza `/proc/<PID>` (cmdline, exe, fd, status) per identificar el procés de l'h.1 i el fitxer que l'ha engegat.*

### Què és

Al PR1 vas veure que `/proc` no és al disc: el crea el nucli, i cada procés hi té una carpeta amb el seu PID. Ara es fa servir com a **eina d'investigació**: hi ha informació que un procés **no pot amagar**, encara que s'hagi canviat el nom.

| Fitxer o carpeta | Què diu |
|---|---|
| `/proc/PID/cmdline` | L'ordre completa amb què s'ha engegat (separada per caràcters nuls) |
| `/proc/PID/exe` | Enllaç al **fitxer executable real**. Si s'ha esborrat, hi posa `(deleted)` |
| `/proc/PID/cwd` | Directori de treball |
| `/proc/PID/status` | Nom, estat, **pare** (`PPid`), usuari (`Uid`), fils (`Threads`) |
| `/proc/PID/fd/` | Fitxers i **sockets** oberts |
| `/proc/PID/environ` | Variables d'entorn |
| `/proc/PID/task/` | Una carpeta per **fil** |

### Com es fa al PR2

Amb el PID del procés sospitós de l'[h.1](07-h1-proces-no-identificat.md) (per exemple, 4321):

```bash
P=4321
tr '\0' ' ' < /proc/$P/cmdline; echo        # l'ordre completa
sudo ls -l /proc/$P/exe                      # el fitxer real
sudo ls -l /proc/$P/cwd                      # des d'on s'executa
grep -E '^(Name|State|PPid|Uid|Threads)' /proc/$P/status
sudo ls -l /proc/$P/fd | grep socket         # té connexions obertes?
sudo ss -tp | grep "pid=$P,"                 # a quina adreça es connecta
cat /proc/$(awk '/^PPid/{print $2}' /proc/$P/status)/cmdline | tr '\0' ' '; echo   # qui és el pare
```

**Què has de veure** *[FICTÍCIA]*: un `cmdline` que diu `[kworker/1:2]` (un nom que imita un fil del nucli), però `exe` apunta a `/tmp/.cache/upd` i `PPid` és un `bash` llançat per `cron`. Els fils del nucli de veritat **no tenen** `exe`.

També serveix per als serveis bons: `ls /proc/$(pgrep -o mariadbd)/task | wc -l` dona el nombre de fils del MariaDB (a.1).

### Com es comprova

- Les sortides de `cmdline`, `exe`, `status` i `fd` del procés investigat.
- Una frase per a cada una: què has descobert gràcies a aquest fitxer.

### Errors habituals

- Fiar-se del nom que surt a `ps`: un procés pot dir-se com vulgui.
- Llegir `cmdline` amb `cat` i no entendre-ho (els separadors són caràcters nuls).
- No fer servir `sudo`: els fitxers d'un altre usuari no es poden llegir.


---
[← Anterior: d.1](03-d1-inici-cluster-ha.md) · [Inici](README.md) · [Següent: f.1 →](05-f1-control-processos.md)
