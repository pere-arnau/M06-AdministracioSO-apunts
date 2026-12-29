[M06](../../README.md) › **Projecte 2 (PR2)** › [RA3 · Automatització de tasques](README.md)

[← Anterior: g.1](06-g1-programador-tasques-mac.md) · [Inici](README.md) · Següent →

# h.1 · Documentar les tasques programades del PR2

> **Què has de saber:** Fer l'inventari de totes les tasques programades del PR2 (Linux i Windows): què fan, quan s'executen, amb quin compte, on deixen el registre i com es comprova que funcionen.

**Què demana la rúbrica:** *Proposta PR2 (nova redacció): documenta les tasques programades del PR2: què fan, quan s'executen, amb quin compte i on deixen el registre.*

### Què és

Les tasques programades són **invisibles**: s'executen soles i, si fallen, ningú se n'adona. Per això cal tenir-les totes en un lloc, amb el que cal per saber si funcionen. També serveix per a la seguretat: una tasca que **no** és a la llista és sospitosa (RA2, h.1).

### Com es fa al PR2

#### 1. Trobar-les totes

```bash
# Linux: a cada servidor
sudo grep -rvE '^(#|$)' /var/spool/cron/crontabs/   # Ubuntu; a AlmaLinux, /var/spool/cron/
ls /etc/cron.d/ ; systemctl list-timers --all --no-pager
ls -l /etc/cron.allow /etc/at.allow 2>/dev/null; cat /etc/cron.allow
```

> **Per què no amb `crontab -l -u`.** A Ubuntu, `crontab` es nega a ensenyar la llista d'un usuari que no és a `cron.allow`. Són justament les tasques que més interessa trobar ([c.1](02-c1-restriccions.md)). Llegint els fitxers surten totes.

```powershell
# Windows: les tasques que no són del sistema
Get-ScheduledTask | Where-Object TaskPath -eq '\' | ForEach-Object {
  $i = $_ | Get-ScheduledTaskInfo
  [pscustomobject]@{ Tasca=$_.TaskName; Compte=$_.Principal.UserId; Accio=($_.Actions.Execute + ' ' + $_.Actions.Arguments); Ultima=$i.LastRunTime; Resultat=$i.LastTaskResult }
} | Format-Table -AutoSize
```

#### 2. La taula *[FICTÍCIA]*

| Tasca | Màquina | Què fa | Quan | Compte | Registre | Com es comprova |
|---|---|---|---|---|---|---|
| Còpia de la BD | `ha1` | `mysqldump` → TrueNAS, rotació 7 dies | Cada dia 2:30 | `copies` | `/var/lib/copies/registre/copia-bd.log` | Línia `OK` d'avui i fitxer al TrueNAS |
| Espai de disc | `ha1` (Webmin) | Avisa si el disc passa del 80 % | 8:00 i 14:00, laborables | `copies` | Correu / registre | *Run Now* a Webmin |
| MAC porta d'enllaç | Windows Server | Detecta canvis de MAC | Cada 15 min | `SYSTEM` | `C:\Scripts\mac.log` | Historial i `LastTaskResult` 0 |

Afegeix-hi també les **restriccions** ([c.1](02-c1-restriccions.md)): qui pot programar a cada servidor.

#### 3. Què fer si una tasca falla

Per a cada tasca, una línia: on mirar primer (el registre), la causa més probable (l'NFS no muntat, el compte sense permisos) i com tornar-la a executar a mà.

### Com es comprova

- La taula amb totes les tasques del PR2, Linux i Windows.
- Les ordres que les han trobat (que demostren que no en falta cap).
- Coherència amb les altres files: la d.1, la f.1 i la g.1 hi són.

### Errors habituals

- Oblidar les tasques de Windows o les de systemd.
- No dir on és el registre: llavors no hi ha manera de saber si la tasca funciona.
- Escriure contrasenyes a la documentació.


---
[← Anterior: g.1](06-g1-programador-tasques-mac.md) · [Inici](README.md) · Següent →
