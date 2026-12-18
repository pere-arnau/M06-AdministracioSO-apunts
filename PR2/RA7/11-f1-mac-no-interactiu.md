[M06](../../README.md) › **Projecte 2 (PR2)** › [RA7 · Guions](README.md)

[← Anterior: e.5](10-e5-guio-propi.md) · [Inici](README.md) · [Següent: g.1 →](12-g1-pwsh-windows-linux.md)

# f.1 · Crear i provar la versió no interactiva del guió de la MAC

> **Què has de saber:** Convertir el guió de la MAC de la e.2 en una versió sense finestres que rep les dades com a paràmetres, escriu un registre i acaba amb un codi de sortida, i provar-la en els tres casos (sense canvi, amb canvi i amb error).

**Què demana la rúbrica:** *Proposta PR2 (nova redacció): crea i prova la versió no interactiva del guió de canvi de MAC (sense finestres, amb paràmetres, registre a fitxer i codi de sortida). La programació periòdica es fa a la RA3 (g.1).*

### Què és

El guió de la [e.2](07-e2-mac-porta-enllac.md) necessita una persona: obre una finestra i espera un clic. Per comprovar la MAC cada 15 minuts, l'ha d'executar el **Programador de tasques** (RA3, g.1), sovint com a `SYSTEM`, en una sessió que **ningú no veu**. Si el guió obre una finestra, es queda esperant per sempre.

Adaptar-lo vol dir canviar quatre coses:

| Guió interactiu (e.2) | Guió no interactiu (f.1) | Per què |
|---|---|---|
| Finestra i botó | Cap finestra: s'executa de dalt a baix | Ningú no hi farà clic |
| Rutes fixes al codi (`$HOME`) | **Paràmetres** (`-Registre`, `-Estat`) | `SYSTEM` no té el mateix `$HOME`; i així es pot canviar sense tocar el codi |
| Avís amb `MessageBox` | Línia al **registre** | Ningú no veurà l'avís |
| No retorna res | **Codi de sortida**: 0 = sense canvi, 2 = canvi, 1 = error | El Programador de tasques el desa (`LastTaskResult`) |

La funció que troba la MAC és **la mateixa**: només canvia com s'engega i com informa.

### Com es fa al PR2

`C:\Scripts\Comprova-MacPortaEnllac.ps1` *[FICTÍCIA]*:

```powershell
<#
.SYNOPSIS
    Comprova si la MAC de la porta d'enllaç ha canviat (versió no interactiva).
.PARAMETER Registre
    Fitxer on s'afegeix una línia a cada execució.
.PARAMETER Estat
    Fitxer on es desa l'última MAC vista.
.EXAMPLE
    .\Comprova-MacPortaEnllac.ps1 -Registre C:\Scripts\mac.log
.NOTES
    Codis de sortida: 0 sense canvi, 2 la MAC ha canviat, 1 error. Grup X · v1.0
#>
[CmdletBinding()]
param(
    [string]$Registre = 'C:\Scripts\mac.log',
    [string]$Estat    = 'C:\Scripts\mac-estat.txt'
)

function Write-Registre([string]$text) {
    Add-Content -Path $Registre -Value ("{0} | {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $text)
}

try {
    $ruta = Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction Stop | Sort-Object RouteMetric | Select-Object -First 1
    Test-Connection $ruta.NextHop -Count 1 -Quiet | Out-Null
    $vei = Get-NetNeighbor -IPAddress $ruta.NextHop -InterfaceIndex $ruta.ifIndex -ErrorAction Stop
    $iface = (Get-NetAdapter -InterfaceIndex $ruta.ifIndex -ErrorAction Stop).Name
    $mac = $vei.LinkLayerAddress
    $anterior = if (Test-Path $Estat) { (Get-Content $Estat -ErrorAction Stop).Trim() } else { $null }
    Set-Content -Path $Estat -Value $mac -ErrorAction Stop
    if ($anterior -and $anterior -ne $mac) {
        Write-Registre "$iface | $mac | CANVI (abans $anterior)"
        exit 2
    }
    Write-Registre "$iface | $mac | OK"
    exit 0
} catch {
    try { Write-Registre "ERROR | $($_.Exception.Message)" } catch { }
    exit 1
}
```

- El bloc `<# … #>` és l'**ajuda**: `Get-Help .\Comprova-MacPortaEnllac.ps1 -Full` la mostra.
- `[CmdletBinding()]` i `param(…)` fan que el guió accepti paràmetres com un cmdlet.
- Cada camí acaba amb un `exit` i un codi diferent.

#### Provar els tres casos

```powershell
$g = 'C:\Scripts\Comprova-MacPortaEnllac.ps1'
powershell -NoProfile -ExecutionPolicy Bypass -File $g; "Codi: $LASTEXITCODE"          # 1a vegada: 0
Set-Content C:\Scripts\mac-estat.txt '00-11-22-33-44-55'
powershell -NoProfile -ExecutionPolicy Bypass -File $g; "Codi: $LASTEXITCODE"          # canvi simulat: 2
powershell -NoProfile -ExecutionPolicy Bypass -File $g -Estat Z:\no\existeix.txt; "Codi: $LASTEXITCODE"   # error: 1
Get-Content C:\Scripts\mac.log -Tail 3
```

I comprova que **no** obre cap finestra ni pregunta res: executa'l com a `SYSTEM` des d'una tasca (RA3, g.1) i mira que acaba.

### Com es comprova

- La taula de diferències entre la versió interactiva i la no interactiva (és l'**explicació de l'adaptació**).
- El codi amb l'ajuda, els paràmetres i els codis de sortida.
- Les tres proves amb `$LASTEXITCODE` i les línies del registre.
- La relació amb la tasca programada de la RA3 (g.1).

### Errors habituals

- Deixar un `Read-Host`, un `MessageBox` o un `pause`: la tasca es queda penjada.
- Rutes relatives: com a tasca, el directori de treball és `C:\Windows\System32`.
- Acabar sempre amb `exit 0`, fins i tot quan hi ha error.
- Un `catch` que no escriu res al registre.


---
[← Anterior: e.5](10-e5-guio-propi.md) · [Inici](README.md) · [Següent: g.1 →](12-g1-pwsh-windows-linux.md)
