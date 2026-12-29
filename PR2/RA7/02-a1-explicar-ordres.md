[M06](../../README.md) › **Projecte 2 (PR2)** › [RA7 · Guions](README.md)

[← Anterior: Context](00-infraestructura.md) · [Inici](README.md) · [Següent: b.1 →](03-b1-depuracio.md)

# a.1 · Explicar les ordres de PowerShell i de Windows Forms que fas servir

> **Què has de saber:** Explicar, amb paraules teves, què fa cada cmdlet, cada estructura i cada control de Windows Forms dels teus guions, i enllaçar la documentació oficial de cada un.

**Què demana la rúbrica:** *Es queda (sense canvis): explicació dels ítems i ordres de PowerShell i Windows Forms utilitzats, i la referència a la seva documentació oficial.*

### Què és

Un guió que funciona però que no saps explicar no està acabat. Aquesta fila avalua que **entens** el que has escrit: per a cada peça important, què fa i on n'és la documentació oficial (Microsoft Learn).

Un guió de PowerShell amb finestra té tres tipus de peces:

| Peça | Exemples | On és la documentació |
|---|---|---|
| **Cmdlets** (ordres de PowerShell) | `Get-NetConnectionProfile`, `Get-NetNeighbor`, `New-ADUser` | Microsoft Learn → *PowerShell* → mòdul de l'ordre |
| **Estructures del llenguatge** | `if`, `foreach`, `function`, `param`, `try`/`catch` | Microsoft Learn → *about_If*, *about_Foreach*, *about_Functions*… |
| **Controls de Windows Forms** | `Form`, `Button`, `Label`, `TextBox`, `ComboBox`, `DataGridView` | Microsoft Learn → *.NET* → `System.Windows.Forms` |

### Com es fa al PR2

Per a cada guió de la fila e (e.1 a e.5), fes una taula com aquesta *[FICTÍCIA]* (guió de la [e.1](06-e1-xarxa-publica-privada.md)):

| Línia o peça | Què fa | Per què la faig servir | Documentació |
|---|---|---|---|
| `Add-Type -AssemblyName System.Windows.Forms` | Carrega la biblioteca de finestres de .NET | Sense aquesta línia, PowerShell no coneix `Form` ni `Button` | `Add-Type` (Microsoft Learn) |
| `Get-NetConnectionProfile` | Llista les xarxes connectades i el seu perfil (*Public*, *Private*) | Per omplir la llista de la finestra | Mòdul `NetConnection` |
| `Set-NetConnectionProfile -NetworkCategory Private` | Canvia el perfil d'una xarxa | És l'acció del botó | Mòdul `NetConnection` |
| `$boto.Add_Click({ … })` | Diu què passa quan es fa clic al botó | Els guions amb finestra funcionen per **esdeveniments** | Classe `Button`, esdeveniment `Click` |
| `try { … } catch { … }` | Captura l'error si l'ordre falla | Per ensenyar un missatge en lloc d'aturar el guió | *about_Try_Catch_Finally* |

Per trobar l'enllaç oficial sense sortir de PowerShell:

```powershell
Get-Help Set-NetConnectionProfile -Online     # obre la pàgina oficial al navegador
(Get-Command Set-NetConnectionProfile).Source # de quin mòdul és
```

### Com es comprova

- Una taula per guió amb les peces importants (no cal cada línia: els cmdlets, les estructures i els controls).
- Cada fila amb el **perquè**, no només el què.
- L'enllaç a la documentació oficial (Microsoft Learn), no a un fòrum.

### Errors habituals

- Els accents surten malament a la finestra: desa el guió en **UTF-8 amb BOM** (a VS Code, barra de sota → *UTF-8* → *Save with Encoding*).
- Copiar la descripció de la documentació en anglès sense explicar-la.
- Enllaçar blogs o fòrums en lloc de la documentació oficial.
- Explicar només els cmdlets i oblidar els controls de la finestra i els esdeveniments.


---
[← Anterior: Context](00-infraestructura.md) · [Inici](README.md) · [Següent: b.1 →](03-b1-depuracio.md)
