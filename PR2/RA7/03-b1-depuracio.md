[M06](../../README.md) › **Projecte 2 (PR2)** › [RA7 · Guions](README.md)

[← Anterior: a.1](02-a1-explicar-ordres.md) · [Inici](README.md) · [Següent: c.1 →](04-c1-interpretar-guio.md)

# b.1 · Depurar un guió propi

> **Què has de saber:** Fer servir les eines de depuració de PowerShell (seguiment amb Set-PSDebug, punts d'interrupció a Visual Studio Code, Set-StrictMode i gestió d'errors amb try/catch) per trobar i corregir errors d'un guió teu.

**Què demana la rúbrica:** *Proposta PR2 (fila nova, criteri b del currículum): depura un guió propi amb `Set-PSDebug -Trace`, punts d'interrupció a VS Code, `Set-StrictMode` i gestió d'errors amb `try` / `catch`.*

### Què és

**Depurar** és trobar per què un guió no fa el que esperes. Mirar el codi i endevinar no sempre funciona: les eines de depuració et deixen **veure el guió mentre s'executa** (quina línia, quin valor té cada variable).

| Eina | Què fa | Quan va bé |
|---|---|---|
| `Set-PSDebug -Trace 1` | Mostra cada línia abans d'executar-la | Saber per on passa el guió |
| `Set-StrictMode -Version Latest` | Converteix en error l'ús d'una variable que no existeix | Trobar noms de variables mal escrits |
| Punts d'interrupció (VS Code, `Set-PSBreakpoint`) | Atura el guió en una línia i et deixa mirar les variables | Saber quin valor té una variable en un moment concret |
| `try` / `catch` | Captura un error i decideix què fer | Que el guió no s'aturi i expliqui l'error |
| `-ErrorAction Stop` | Fa que un error «suau» d'un cmdlet es pugui capturar amb `catch` | Molts cmdlets, per defecte, avisen però continuen |

> **Per què cal `-ErrorAction Stop`.** A PowerShell hi ha errors que aturen (*terminating*) i errors que només avisen (*non-terminating*). `catch` només captura els primers. Afegint `-ErrorAction Stop` al cmdlet, l'avís es converteix en un error que `catch` pot capturar.

### Com es fa al PR2

Agafa un guió teu (per exemple, el de la MAC de la [e.2](07-e2-mac-porta-enllac.md)) i introdueix-hi un error a propòsit, o fes servir un error real que hagis tingut. Exemple *[FICTÍCIA]*:

```powershell
$ruta = Get-NetRoute -DestinationPrefix '0.0.0.0/0' | Select-Object -First 1
$mac = (Get-NetNeighbor -IPAddress $ruta.NextHp).LinkLayerAddress    # NextHp: mal escrit
"MAC: $mac"
```

Sense res més, el guió no dona error: `$ruta.NextHp` val «res» i `Get-NetNeighbor` retorna totes les adreces o cap. **L'error passa desapercebut.**

#### 1. Seguiment línia a línia

```powershell
Set-PSDebug -Trace 1
.\Comprova-Mac.ps1
Set-PSDebug -Off
```

Es veu `DEBUG:` davant de cada línia que s'executa.

#### 2. Mode estricte

Afegeix al principi del guió:

```powershell
Set-StrictMode -Version Latest
```

Ara `$ruta.NextHp` dona un error que diu que la propietat no existeix: has trobat l'error.

#### 3. Punt d'interrupció a Visual Studio Code

1. Instal·la VS Code i l'extensió **PowerShell** (de Microsoft).
2. Obre el guió, fes clic a l'esquerra del número de línia: apareix un punt vermell.
3. Prem **F5**. El guió s'atura en aquella línia.
4. Al panell **Variables** mira què val `$ruta`. Amb **F10** avances una línia.

Sense VS Code, el mateix des de la consola: `Set-PSBreakpoint -Script .\Comprova-Mac.ps1 -Line 2`.

#### 4. Gestió d'errors

```powershell
try {
    $vei = Get-NetNeighbor -IPAddress $ruta.NextHop -ErrorAction Stop
} catch {
    Write-Warning "No trobo la porta d'enllaç a la taula ARP: $($_.Exception.Message)"
    exit 1
}
```

### Com es comprova

- L'error de partida i com es manifestava.
- Una captura de cada eina fent la seva feina: el `DEBUG:` del seguiment, l'error de `Set-StrictMode`, el guió aturat al punt d'interrupció amb les variables, el missatge del `catch`.
- La correcció i el guió funcionant.

### Errors habituals

- Posar `try`/`catch` sense `-ErrorAction Stop` i no capturar res.
- Un `catch` buit: l'error desapareix i ningú no se n'assabenta.
- Deixar `Set-PSDebug -Trace 1` activat a la versió final.


---
[← Anterior: a.1](02-a1-explicar-ordres.md) · [Inici](README.md) · [Següent: c.1 →](04-c1-interpretar-guio.md)
