[M06](../../README.md) › **Projecte 2 (PR2)** › [RA2 · Processos i alta disponibilitat](README.md)

[← Anterior: e.1](04-e1-proc.md) · [Inici](README.md) · [Següent: g.1 →](06-g1-proves-cluster.md)

# f.1 · Controlar i seguir processos amb ordres i amb eines gràfiques

> **Què has de saber:** Seguir els processos d'una màquina del PR2 (qui consumeix CPU i memòria) i controlar-los (canviar-ne la prioritat, aturar-los) amb ordres i amb eines gràfiques, a Linux i a Windows.

**Què demana la rúbrica:** *Proposta PR2 (fila nova, criteri f del currículum): controla i segueix processos amb ordres i eines gràfiques (top o htop, `nice` / `renice`, Administrador de tasques, `Get-Process`) en una màquina del PR2.*

### Què és

**Seguir** un procés és veure què fa i quant consumeix al llarg del temps. **Controlar-lo** és canviar-ne la prioritat, aturar-lo o acabar-lo. Es fa per una raó pràctica: quan una màquina va lenta, cal saber **qui** té la culpa i **actuar** sense aturar el que és important.

Un exemple real del PR2: la còpia de la base de dades (`mysqldump`, RA3) fa servir molta CPU i disc. Si s'executa amb **prioritat baixa**, el servei web continua responent.

### Com es fa al PR2

#### Linux: top i htop

```bash
top                 # P: ordena per CPU · M: per memòria · k: acabar · r: renice · q: sortir
sudo dnf install -y htop    # (AlmaLinux, del repositori EPEL) · Ubuntu: sudo apt install htop
htop                # F6 ordena · F4 filtra · F7/F8 prioritat · F9 senyal · F5 arbre
```

#### Linux: prioritat

```bash
nice -n 19 mysqldump --all-databases > /tmp/copia.sql &   # engegar amb prioritat baixa
ps -o pid,ni,cmd -p $!                                     # NI = 19
sudo renice -n 5 -p $(pgrep -o httpd)                       # canviar la d'un procés en marxa
```

Només `root` pot **pujar** la prioritat (valors negatius). Un usuari normal només la pot **baixar**.

#### Windows: Administrador de tasques i PowerShell

A l'**Administrador de tasques** → *Detalls*: botó dret → *Estableix la prioritat*; *Finalitza la tasca*; *Analitza la cadena d'espera* (per què un procés no respon). El **Monitor de recursos** (`resmon`) diu quins fitxers i connexions té cada procés.

```powershell
Get-Process | Sort-Object CPU -Descending | Select-Object -First 5 Name, Id, CPU, WS
$p = Start-Process notepad -PassThru
$p.PriorityClass = 'BelowNormal'
Get-Process -Id $p.Id | Select-Object Name, PriorityClass
Stop-Process -Id $p.Id
```

### Com es comprova

- Una captura de `top` o `htop` (Linux) i de l'Administrador de tasques (Windows) amb els processos ordenats, i una frase de què s'hi veu.
- Un canvi de prioritat a cada sistema, amb el valor abans i després.
- Un procés acabat amb l'eina gràfica i amb una ordre.

### Errors habituals

- Acabar amb `kill -9` un servei que s'hauria d'aturar amb `systemctl stop`.
- Confondre el **valor nice** (-20 a 19) amb la **prioritat** que mostra `top` (columna `PR`).
- Fer captures sense dir què demostren.


---
[← Anterior: e.1](04-e1-proc.md) · [Inici](README.md) · [Següent: g.1 →](06-g1-proves-cluster.md)
