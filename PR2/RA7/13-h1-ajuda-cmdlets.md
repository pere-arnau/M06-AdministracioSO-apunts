[M06](../../README.md) › **Projecte 2 (PR2)** › [RA7 · Guions](README.md)

[← Anterior: g.1](12-g1-pwsh-windows-linux.md) · [Inici](README.md) · [Següent: i.1 →](14-i1-documentacio.md)

# h.1 · Consultar l'ajuda i fer servir els cmdlets de PowerShell

> **Què has de saber:** Trobar el cmdlet que cal per a una tasca, llegir-ne l'ajuda i els exemples, descobrir quines propietats tenen els objectes que retorna, i fer-ho servir als teus guions.

**Què demana la rúbrica:** *Es queda (sense canvis): consulta l'ajuda i utilitza cmdlets de PowerShell.*

### Què és

PowerShell porta l'ajuda a dins. No cal saber de memòria els cmdlets: cal saber **trobar-los**. Hi ha quatre ordres bàsiques:

| Ordre | Pregunta que respon | Exemple |
|---|---|---|
| `Get-Command` | Quin cmdlet fa això? | `Get-Command -Noun *NetConnection*` |
| `Get-Help` | Com es fa servir? | `Get-Help Set-NetConnectionProfile -Examples` |
| `Get-Member` | Quines propietats i mètodes té el que retorna? | `Get-NetConnectionProfile \| Get-Member` |
| `Show-Command` | El mateix, amb una finestra per omplir els paràmetres | `Show-Command New-ADUser` |

Els cmdlets segueixen el patró **Verb-Nom** (`Get-Process`, `Set-NetConnectionProfile`). Els verbs són una llista fixa (`Get-Verb`): si saps què vols fer (`Get`, `Set`, `New`, `Remove`…) i sobre què, pots endevinar el nom.

**L'ajuda s'ha de descarregar.** Windows porta només un resum. Amb `Update-Help` (com a administrador) es descarrega la completa. A les pàgines `about_` hi ha els conceptes del llenguatge: `Get-Help about_If`, `Get-Help about_Try_Catch_Finally`.

### Com es fa al PR2

Exemple real del PR2: «Vull saber el perfil de les xarxes per a la [e.1](06-e1-xarxa-publica-privada.md)».

```powershell
Update-Help -UICulture en-US -ErrorAction SilentlyContinue   # un cop, com a administrador
Get-Command -Noun *Profile* -Module NetConnection             # trobo Get- i Set-NetConnectionProfile
Get-Help Set-NetConnectionProfile -Examples                    # com es fa servir
Get-NetConnectionProfile | Get-Member -MemberType Property     # hi ha NetworkCategory i InterfaceIndex
Get-NetConnectionProfile | Select-Object InterfaceAlias, NetworkCategory
Get-Help Set-NetConnectionProfile -Parameter NetworkCategory   # quins valors accepta
```

Fes el mateix per a tres o quatre cmdlets dels teus guions, de mòduls diferents (xarxa, Active Directory, processos…).

### Com es comprova

- Per a cada cmdlet: com l'has trobat (`Get-Command`), l'ajuda consultada (captura d'`-Examples` o `-Parameter`) i la propietat descoberta amb `Get-Member`.
- On l'has fet servir (quin guió, quina línia).

### Errors habituals

- Buscar a Internet abans de mirar `Get-Help`.
- No fer `Update-Help` i pensar que l'ajuda «no té exemples».
- Endevinar noms de propietats en lloc de mirar-los amb `Get-Member`.


---
[← Anterior: g.1](12-g1-pwsh-windows-linux.md) · [Inici](README.md) · [Següent: i.1 →](14-i1-documentacio.md)
