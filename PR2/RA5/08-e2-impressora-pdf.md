[M06](../../README.md) › **Projecte 2 (PR2)** › [RA5 · Servidors d'impressió](README.md)

[← Anterior: e.1](07-e1-cua-publicada-ad.md) · [Inici](README.md) · [Següent: g.1 →](09-g1-linux-a-windows.md)

# e.2 · Compartir una impressora PDF al Windows Server

> **Què has de saber:** Crear al WS1 una impressora lògica que genera PDF sense intervenció de l'usuari, compartir-la a la xarxa i demostrar que un client hi imprimeix i el fitxer apareix al servidor.

**Què demana la rúbrica:** *Crea i classifica impressores lògiques: compartició d'impressora PDF en Windows Server.*

### Què és

Windows porta la impressora **Microsoft Print to PDF**. Si la comparteixes tal com és, té un problema: quan imprimeixes, demana **on vols desar el fitxer**, i un servidor no pot obrir una finestra a l'usuari que imprimeix des d'un altre equip.

La solució és crear una impressora lògica nova amb el controlador *Microsoft Print To PDF* i un **port local que és un fitxer**. Així cada treball es desa al servidor, al fitxer indicat, sense preguntar res. És un exemple clar d'**impressora lògica sense aparell físic**.

### Com es fa al PR2

```powershell
New-Item -ItemType Directory -Path C:\Impressions -Force
Add-PrinterPort -Name "C:\Impressions\pdf-compartida.pdf"            # port local = fitxer
Add-Printer -Name "PDF-Compartida" -DriverName "Microsoft Print To PDF" `
            -PortName "C:\Impressions\pdf-compartida.pdf" -Location "WS1 · virtual"
Set-Printer -Name "PDF-Compartida" -Shared $true -ShareName "PDF-Compartida" -Published $true
```

Amb l'eina gràfica: *Afegeix impressora → Afegeix una impressora local → Crea un port nou: Port local* i escriu la ruta del fitxer. Després, *Ús compartit*.

> **Atenció:** cada treball **sobreescriu** el mateix fitxer. Per a les evidències, copia'l o canvia-li el nom després de cada prova. Si la impressió falla, comprova que la carpeta existeix.

#### Provar-ho des d'un client

```powershell
# A WC1
Add-Printer -ConnectionName "\\ws1.grupX.xxx.yyy\PDF-Compartida"
"Prova e.2 · $env:USERNAME · $(Get-Date)" | Out-Printer -Name "\\ws1.grupX.xxx.yyy\PDF-Compartida"
```

```powershell
# A WS1
Get-Item C:\Impressions\pdf-compartida.pdf | Format-List FullName, Length, LastWriteTime
```

Obre el PDF: hi has de veure el text de la prova.

### Com es comprova

- La impressora *Shared* a `Get-Printer` amb el port de fitxer.
- Un PDF a `C:\Impressions` amb **la data i l'hora** de la prova, enviat des de **WC1** (no des del mateix WS1).

### Errors habituals

- Compartir la *Microsoft Print to PDF* original: el treball es queda penjat esperant una finestra que ningú no veu.
- La carpeta no existeix: el treball dona error.
- Fer la prova des del mateix WS1: no demostra que està **compartida**.


---
[← Anterior: e.1](07-e1-cua-publicada-ad.md) · [Inici](README.md) · [Següent: g.1 →](09-g1-linux-a-windows.md)
