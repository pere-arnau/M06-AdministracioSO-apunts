[M06](../../README.md) › **Projecte 2 (PR2)** › [RA5 · Servidors d'impressió](README.md)

[← Anterior: i.1](12-i1-doc-cups.md) · [Inici](README.md) · [Següent: g.2 →](14-g2-impressora-gpo.md)

# i.2 · Tres configuracions de Windows per a la impressora física de l'aula: AD, CUPS i directa

> **Què has de saber:** Documentar tres maneres de fer servir des de Windows la impressora de l'aula: a través de l'AD (Windows Server), a través de CUPS (Ubuntu) i directament des del client.

**Què demana la rúbrica:** *Documenta 3 configuracions de Windows per a la impressora física ubicada a l'aula.*

### Què és

Una mateixa impressora física es pot fer servir des de Windows de tres maneres diferents, segons **qui gestiona la cua**. El professorat demana aquestes tres:

| # | Configuració | Qui gestiona la cua | Com arriba el treball |
|---|---|---|---|
| 1 | **A l'AD (Windows Server):** el client es connecta a la cua `Aula-BN` del WS1, que és publicada a l'AD | El WS1 | Client → WS1 (SMB) → impressora (9100) |
| 2 | **A CUPS (Ubuntu):** el client fa servir la cua `Aula-CUPS` de US1 | US1 (CUPS) | Client → US1 (IPP 631) → impressora |
| 3 | **Directa des del client:** el client té la impressora amb un port TCP/IP propi | El mateix client | Client → impressora (9100), sense servidor |

Les tres acaben al mateix paper. Comparar-les t'ajuda a entendre per què les empreses fan servir servidors d'impressió.

### Com es fa al PR2

Fes-ho a **WC1** (Windows 11 del domini).

#### 1. A l'AD (Windows Server)

Cerca la impressora al directori (apartat [a.1](02-a1-impressio-ad.md)) o:

```powershell
Add-Printer -ConnectionName "\\ws1.grupX.xxx.yyy\Aula-BN"
```

#### 2. A CUPS (Ubuntu)

Cal que **WC1** tingui el client d'impressió per Internet. A Windows 11 ja hi és; si no, a *Característiques opcionals*. Després, *Afegeix impressora → Selecciona una impressora compartida pel nom* → `http://us1.grupX.xxx.yyy:631/printers/Aula-CUPS` amb un controlador PostScript (igual que a l'apartat [h.1](10-h1-linux-compartida-windows.md), però des del client).

#### 3. Directa des del client

```powershell
Add-PrinterPort -Name "IP_10.20.0.100" -PrinterHostAddress "10.20.0.100"
Add-Printer -Name "Aula-Directa" -DriverName "Microsoft PS Class Driver" -PortName "IP_10.20.0.100"
```

Per a cada configuració, documenta: la pestanya **Ports** (on va el treball), el **controlador**, **qui gestiona la cua**, una **impressió de prova** (on es veu el treball: al WS1, a US1 o enlloc) i **un avantatge i un inconvenient**.

### Com es comprova

- Tres fitxes, una per configuració, amb captura de les propietats (pestanya *Ports*) i la prova d'impressió.
- El treball de la prova 1 a `Get-PrintJob` del WS1, el de la 2 a `lpstat -W completed` de US1, i el de la 3 a cap servidor.
- La taula comparativa omplerta amb el teu projecte.

### Errors habituals

- Fer tres vegades la mateixa configuració amb noms diferents.
- No dir **quina diferència** hi ha entre les tres ni quan convé cadascuna.


---
[← Anterior: i.1](12-i1-doc-cups.md) · [Inici](README.md) · [Següent: g.2 →](14-g2-impressora-gpo.md)
