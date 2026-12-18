[M06](../../README.md) › **Projecte 2 (PR2)** › [RA5 · Servidors d'impressió](README.md)

[← Anterior: i.1](12-i1-doc-cups.md) · [Inici](README.md) · Següent →

# i.2 · Tres configuracions de Windows per a la impressora física de l'aula

> **Què has de saber:** Documentar tres maneres diferents de fer servir des de Windows la impressora física de l'aula i quan convé cadascuna.

**Què demana la rúbrica:** *Documenta 3 configuracions de Windows per a la impressora física ubicada a l'aula.*

### Què és

Una mateixa impressora física es pot fer servir des de Windows de diverses maneres. La rúbrica no diu quines tres. Mentre el professorat no ho concreti, aquesta guia proposa les tres maneres que fa servir una empresa i que treballes a la RA5 i a la RA1:

| # | Configuració | On es fa | Quan convé |
|---|---|---|---|
| 1 | **Directa (port TCP/IP):** el client envia directament a la IP de la impressora | A un equip (WC1 o WS1) | Oficina petita, sense servidor |
| 2 | **Compartida pel servidor:** el client es connecta a `\\ws1\Aula-BN` (sol o cercant a l'AD) | WS1 + WC1 | Empresa: un sol lloc per gestionar els permisos i els controladors |
| 3 | **Desplegada per GPO:** la impressora arriba sola als usuaris o equips d'una UO | WS1 (GPO) | Molts equips: ningú no l'ha d'afegir a mà (RA1 d.2) |

> **Pendent de confirmar:** si el professorat demana unes altres tres configuracions (per exemple, tres impressores lògiques: blanc i negre, color i doble cara), la fitxa és la mateixa per a cadascuna.

### Com es fa al PR2

#### 1. Directa, amb port TCP/IP

```powershell
Add-PrinterPort -Name "IP_10.20.0.Z" -PrinterHostAddress "10.20.0.Z"
Add-Printer -Name "Aula-Directa" -DriverName "Microsoft PS Class Driver" -PortName "IP_10.20.0.Z"
```

#### 2. Compartida pel WS1

```powershell
Add-Printer -ConnectionName "\\ws1.grupX.xxx.yyy\Aula-BN"   # a WC1
```

#### 3. Desplegada per GPO

A *Administració d'impressió* del WS1: clic dret a `Aula-BN` → **Desplega amb la directiva de grup**. Tria la GPO i marca si s'aplica als **usuaris** o als **equips**. A WC1, `gpupdate /force` i torna a iniciar la sessió.

Per a cada configuració, documenta: el **port** o la connexió, el **controlador**, **qui gestiona la cua** (el client o el servidor), una **impressió de prova** i un **avantatge i un inconvenient**.

### Com es comprova

- Tres fitxes, una per configuració, amb captura de les propietats (pestanya *Ports*) i la prova d'impressió.
- La taula comparativa omplerta amb el teu projecte.

### Errors habituals

- Fer tres vegades la mateixa configuració amb noms diferents.
- No dir **quina diferència** hi ha entre les tres ni quan convé cadascuna.


---
[← Anterior: i.1](12-i1-doc-cups.md) · [Inici](README.md) · Següent →
