[M06](../../README.md) › **Projecte 2 (PR2)** › [RA5 · Servidors d'impressió](README.md)

[← Anterior: e.2](08-e2-impressora-pdf.md) · [Inici](README.md) · [Següent: h.1 →](10-h1-linux-compartida-windows.md)

# g.1 · Imprimir des de Linux a impressores compartides de Windows i gestionar-ne la cua

> **Què has de saber:** Imprimir des de Linux (US1 o UD1) a una impressora compartida pel WS1 i gestionar els treballs i la cua amb ordres i amb eines gràfiques.

**Què demana la rúbrica:** *Gestiona impressores i cues de treballs mitjançant comandes i eines gràfiques: impressió en impressores compartides de Windows des de Linux.*

### Què és

Aquest apartat té dues parts:

1. **Imprimir** des de Linux a una impressora del WS1. Fes servir la cua `WS1-PDF`, que crees a l'apartat [h.2](11-h2-windows-compartida-linux.md).
2. **Gestionar** els treballs i la cua, que és el que diu el criteri G: veure la cua, retenir un treball, alliberar-lo, cancel·lar-lo, moure'l a una altra impressora i aturar o activar la impressora. Ho has de fer **amb ordres i amb una eina gràfica**.

La diferència amb l'h.2: a l'h.2 **afegeixes** la impressora de Windows al servidor CUPS; aquí la **fas servir i la gestiones**.

### Com es fa al PR2

#### Amb ordres (a US1 o UD1)

```bash
lp -d WS1-PDF document.pdf                 # imprimir
lp -d WS1-PDF -H hold document.pdf         # enviar-lo retingut
lpstat -o WS1-PDF                          # veure la cua
lp -i WS1-PDF-7 -H resume                  # alliberar el treball 7
cancel WS1-PDF-8                           # cancel·lar el treball 8
lpmove WS1-PDF-9 PDF                       # moure'l a una altra impressora: ara es diu PDF-9
sudo cupsdisable WS1-PDF                   # aturar la impressora (la cua continua acceptant treballs)
sudo cupsenable  WS1-PDF                   # tornar-la a activar
sudo cupsreject  WS1-PDF                   # no acceptar treballs nous
sudo cupsaccept  WS1-PDF                   # tornar-los a acceptar
lpstat -W completed -o                     # treballs acabats
```

> **Un detall:** si mous un treball que estava retingut, continua retingut a la cua nova. Allibera'l amb el nom nou: `lp -i PDF-9 -H resume`.

#### Amb eines gràfiques (UD1)

- *Configuració → Impressores → WS1-PDF → Treballs d'impressió*: veure, pausar i cancel·lar.
- `system-config-printer` → clic dret a la impressora → *Visualitza la cua d'impressió*: retenir, alliberar, cancel·lar i tornar a imprimir.

#### Comprovar-ho al Windows

```powershell
Get-PrintJob -PrinterName PDF-Compartida         # el treball arriba a la cua del WS1
Get-Item C:\Impressions\pdf-compartida.pdf       # el fitxer generat
```

### Com es comprova

- Una seqüència d'ordres amb la sortida, on es veuen **tots els estats**: retingut, alliberat, cancel·lat i mogut.
- Captures de l'**eina gràfica** fent almenys tres operacions sobre treballs.
- El fitxer (o el paper) que arriba al **WS1**.

### Errors habituals

- Fer només la impressió i oblidar la gestió de la cua, que és el que avalua el criteri G.
- Fer servir `cupsdisable` quan volies `cupsreject`, o al revés: el primer **atura la sortida** i el segon **tanca l'entrada**.
- Provar-ho amb una impressora de CUPS que no és la de Windows.


---
[← Anterior: e.2](08-e2-impressora-pdf.md) · [Inici](README.md) · [Següent: h.1 →](10-h1-linux-compartida-windows.md)
