[M06](../../README.md) › **Projecte 2 (PR2)** › [RA5 · Servidors d'impressió](README.md)

[← Anterior: h.2](11-h2-windows-compartida-linux.md) · [Inici](README.md) · [Següent: i.2 →](13-i2-tres-config-windows.md)

# i.1 · Documentar la configuració d'una impressora de CUPS

> **Què has de saber:** Fer la fitxa d'una impressora gestionada per CUPS a US1 amb totes les dades necessàries perquè un altre tècnic la pugui tornar a crear.

**Què demana la rúbrica:** *Documenta la configuració d'una de les impressores gestionades pel servidor CUPS.*

### Què és

Has de triar **una** impressora de CUPS (millor `Aula-CUPS`, perquè té un aparell real al darrere) i escriure'n una **fitxa**. La prova d'una bona fitxa és que un company pugui **tornar a crear la impressora** només amb la fitxa.

### Com es fa al PR2

#### D'on treus les dades

```bash
lpstat -l -p Aula-CUPS          # estat, descripció, ubicació
lpstat -v Aula-CUPS             # URI del dispositiu
lpoptions -p Aula-CUPS          # opcions actives (printer-is-shared, mida…)
lpoptions -p Aula-CUPS -l       # opcions que es poden canviar i el valor triat (*)
sudo grep -A25 '<Printer Aula-CUPS>' /etc/cups/printers.conf   # configuració desada (tapa les contrasenyes)
cupsctl                         # configuració general del servidor (compartir, administració remota)
```

#### Model de fitxa *[FICTÍCIA]*

| Camp | Valor |
|---|---|
| Nom de la cua | `Aula-CUPS` |
| Descripció i ubicació | Làser de l'aula · Aula 2.01 |
| Servidor | US1 (`us1.grupX.xxx.yyy`), CUPS 2.4 |
| URI del dispositiu | `ipp://10.20.0.100/ipp/print` |
| Controlador | IPP Everywhere (sense controlador) |
| Opcions per defecte | A4 · una cara · blanc i negre |
| Compartida | Sí (`printer-is-shared=true`), IPP 631/TCP |
| Qui la pot fer servir | Xarxa 10.20.0.0/16 (`cupsd.conf`) |
| Com s'administra | Web `https://us1:631` (grup `lpadmin`) · ordres `lpadmin` |
| Com es comprova | `lp -d Aula-CUPS prova.txt` i `lpstat -W completed` |
| Ordre per tornar-la a crear | `lpadmin -p Aula-CUPS -E -v ipp://10.20.0.100/ipp/print -m everywhere -L "Aula 2.01" -o printer-is-shared=true` |

### Com es comprova

- La fitxa té **tots els camps** i coincideix amb la sortida de les ordres.
- Hi ha l'**ordre per tornar-la a crear**.

### Errors habituals

- Enganxar tot `printers.conf` sense explicar-lo.
- Deixar-hi contrasenyes visibles (la de la cua `WS1-PDF`, per exemple).


---
[← Anterior: h.2](11-h2-windows-compartida-linux.md) · [Inici](README.md) · [Següent: i.2 →](13-i2-tres-config-windows.md)
