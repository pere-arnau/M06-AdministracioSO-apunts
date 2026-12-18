[M06](../../README.md) › **Projecte 2 (PR2)** › [RA5 · Servidors d'impressió](README.md)

[← Anterior: g.1](09-g1-linux-a-windows.md) · [Inici](README.md) · [Següent: h.2 →](11-h2-windows-compartida-linux.md)

# h.1 · Afegir una impressora compartida de Linux al Windows Server

> **Què has de saber:** Fer que el WS1 faci servir la impressora PDF compartida per CUPS a US1, com a impressora de xarxa, i demostrar que el treball arriba a Linux.

**Què demana la rúbrica:** *Addició d'impressores compartides de Linux com a impressores de xarxa en Windows Server (configurar impressores en Linux, compartir-les i fer que Windows les pugui fer servir).*

### Què és

La impressora `PDF` de US1 ja està configurada i compartida (apartat [d.1](06-d1-cups-web.md)). Windows s'hi pot connectar per **IPP**, perquè CUPS publica cada impressora en una adreça web:

```
http://us1.grupX.xxx.yyy:631/printers/PDF
```

Windows envia el treball en **PostScript**, i CUPS-PDF el converteix en PDF. Per això, al Windows hi has de posar un controlador **PostScript genèric**.

### Com es fa al PR2

#### 1. Activar el client d'impressió per Internet al WS1

```powershell
Install-WindowsFeature Internet-Print-Client
```

#### 2. Afegir la impressora

Amb l'eina gràfica:

1. *Afegeix impressora → La impressora que vull no és a la llista*.
2. Tria *Selecciona una impressora compartida pel nom* i escriu `http://us1.grupX.xxx.yyy:631/printers/PDF`.
3. **Controlador:** *Microsoft* → *Microsoft PS Class Driver* (o *MS Publisher Imagesetter*).
4. Posa-li el nom `US1-PDF`.

Si vols, comparteix-la també al domini des del WS1. Així WC1 imprimeix a Linux a través del servidor Windows.

#### 3. Imprimir i comprovar-ho a Linux

```powershell
"Prova h.1 · $(Get-Date)" | Out-Printer -Name "US1-PDF"
```

```bash
# A US1
lpstat -W completed -o PDF
sudo ls -l /var/spool/cups-pdf/ANONYMOUS/
```

### Com es comprova

- La impressora `US1-PDF` al WS1, amb el **port http://…:631** i el **controlador PostScript**.
- El treball a `lpstat -W completed` de **US1** i el PDF generat, amb la data i l'hora.

### Errors habituals

- *Windows no es pot connectar a la impressora*: falta la característica *Internet Printing Client* o la impressora de CUPS no està compartida.
- Triar un controlador que no és PostScript: CUPS-PDF rep dades que no entén i el PDF surt buit o en blanc.
- Escriure el nom de la impressora amb majúscules diferents. A l'URL, `PDF` i `pdf` no són iguals.


---
[← Anterior: g.1](09-g1-linux-a-windows.md) · [Inici](README.md) · [Següent: h.2 →](11-h2-windows-compartida-linux.md)
