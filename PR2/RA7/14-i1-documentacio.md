[M06](../../README.md) › **Projecte 2 (PR2)** › [RA7 · Guions](README.md)

[← Anterior: h.1](13-h1-ajuda-cmdlets.md) · [Inici](README.md) · Següent →

# i.1 · Documentar els guions creats

> **Què has de saber:** Documentar cada guió perquè un altre el pugui fer servir i mantenir: ajuda dins del mateix guió (Get-Help), requisits, ús, proves fetes i un inventari de tots els guions del PR2.

**Què demana la rúbrica:** *Es queda (sense canvis): documenta els guions creats.*

### Què és

Un guió sense documentació només el pot fer servir qui l'ha escrit. La documentació té dues parts:

1. **Dins del guió:** l'**ajuda basada en comentaris** (el bloc `<# .SYNOPSIS … #>`). Amb això, `Get-Help .\guio.ps1` funciona igual que amb un cmdlet. I comentaris curts a les parts que no són evidents.
2. **Fora del guió:** una fitxa per guió i un **inventari** de tots.

| Secció de l'ajuda | Què hi va |
|---|---|
| `.SYNOPSIS` | Què fa, en una línia |
| `.DESCRIPTION` | Com ho fa, en un paràgraf |
| `.PARAMETER Nom` | Un per paràmetre |
| `.EXAMPLE` | Una manera d'executar-lo, amb el resultat esperat |
| `.NOTES` | Autor, versió, data, requisits, codis de sortida |

### Com es fa al PR2

#### 1. L'ajuda dins de cada guió

Mira l'exemple de la [f.1](11-f1-mac-no-interactiu.md). Comprova que funciona:

```powershell
Get-Help .\Comprova-MacPortaEnllac.ps1 -Full
```

#### 2. La fitxa de cada guió

| Apartat | Exemple *[FICTÍCIA]* per a `Canvia-PerfilXarxa.ps1` |
|---|---|
| Què fa | Canvia el perfil d'una xarxa de públic a privat o al revés |
| Requisits | Windows 10/11, PowerShell 5.1 o 7, **administrador** |
| Com s'executa | Botó dret → *Executa amb PowerShell* com a administrador |
| Entrades i sortides | Tria a la llista; canvi visible a la llista i a `Get-NetConnectionProfile` |
| Proves fetes | Públic → privat, privat → públic, xarxa de domini (avís), sense administrador (error) |
| Limitacions | No canvia xarxes de domini |
| Versió | 1.0 · data · autors |

#### 3. L'inventari

| Guió | Fila | Sistema | Requereix | On és |
|---|---|---|---|---|
| `Canvia-PerfilXarxa.ps1` | e.1 | Windows | Administrador | `C:\Scripts` i repositori del grup |
| `Comprova-Mac.ps1` | e.2 | Windows | — | … |
| `Alta-UsuariAD.ps1` | e.3 | Windows (domini) | RSAT, compte delegat | … |
| `Info-Equip.ps1` | e.4 | Windows | — | … |
| `Frontend-Nmap.ps1` | e.5 | Windows | nmap, administrador | … |
| `Comprova-MacPortaEnllac.ps1` | f.1 | Windows | Tasca programada (RA3 g.1) | … |
| `Get-InfoEquip.ps1` | g.1 | Windows i Linux | PowerShell 7 | … |

Guardar els guions en un **repositori Git** del grup permet veure qui ha canviat què i tornar a una versió anterior.

### Com es comprova

- `Get-Help` funcionant amb els guions del grup.
- Una fitxa per guió i l'inventari.
- Coherència: el que diu la documentació és el que fa el guió (requisits, paràmetres, codis de sortida).

### Errors habituals

- `Get-Help` només ensenya la sintaxi: el bloc no és al principi, o va enganxat a la línia `#!` (cal una línia en blanc).
- Documentar només com s'instal·la, no com es fa servir.
- Oblidar els requisits (administrador, RSAT, nmap, PowerShell 7).
- Comentar cada línia òbvia i no explicar les parts difícils.


---
[← Anterior: h.1](13-h1-ajuda-cmdlets.md) · [Inici](README.md) · Següent →
