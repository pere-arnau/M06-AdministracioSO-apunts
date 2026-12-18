[M06](../../README.md) › **Projecte 2 (PR2)** › [RA5 · Servidors d'impressió](README.md)

[← Anterior: a.1](02-a1-impressio-ad.md) · [Inici](README.md) · [Següent: b.1 →](04-b1-ports-protocols.md)

# a.2 · Imprimir a impressores configurades al servidor CUPS

> **Què has de saber:** Imprimir des d'un client (UD1 i, si pot ser, també un Windows) a les impressores del servidor CUPS de US1, i demostrar on arriba el treball.

**Què demana la rúbrica:** *Impressió en impressores configurades en servidor CUPS.*

### Què és

Les impressores que crees a CUPS (apartat [d.1](06-d1-cups-web.md)) estan pensades perquè les facin servir **altres equips**. Aquest apartat demostra que un client hi pot imprimir i que el treball passa pel servidor US1. El protocol és **IPP** (port 631).

### Com es fa al PR2

#### 1. Afegir la impressora de US1 a UD1

Si US1 comparteix les impressores, UD1 les sol **trobar sola** (descobriment per mDNS). Si no hi surten, afegeix-les a mà:

```bash
lpstat -e                                    # impressores que UD1 veu a la xarxa
sudo lpadmin -p US1-PDF -E -v ipp://us1.grupX.xxx.yyy:631/printers/PDF -m everywhere
```

O, a l'eina gràfica: *Configuració → Impressores → Afegeix una impressora* i escriu `us1.grupX.xxx.yyy`.

#### 2. Imprimir

```bash
echo "Prova a.2 · $(whoami) · $(date)" > prova.txt
lp -d US1-PDF prova.txt          # retorna «request id is US1-PDF-12»
lpstat -W completed -o           # treballs ja acabats
```

#### 3. Comprovar-ho al servidor

A US1, la impressora `PDF` (CUPS-PDF) desa el resultat com un fitxer. Els treballs que arriben d'un usuari que no existeix a US1 van a la carpeta `ANONYMOUS`:

```bash
sudo ls -l /var/spool/cups-pdf/ANONYMOUS/   # el PDF amb data i hora
lpstat -W completed -o PDF                  # el treball, a la llista de completats
sudo tail /var/log/cups/access_log          # la petició IPP que ha arribat
```

Repeteix la prova amb `Aula-CUPS`: la prova és el paper que surt a l'aula.

### Com es comprova

- `lp` al client retorna un **identificador de treball**.
- El treball surt a `lpstat -W completed` **del servidor**, no només del client.
- Hi ha el **PDF** a US1 (o el paper a l'aula), amb la data i l'hora de la prova.

### Errors habituals

- `lpstat` diu *Unable to connect to server*: el port 631 de US1 no escolta cap a fora (vegeu [d.1](06-d1-cups-web.md), `cupsctl --remote-any`) o el tallafoc el talla.
- El treball queda *held* o *stopped*: mira `lpstat -p` al servidor i torna a activar la impressora amb `sudo cupsenable PDF`.
- Buscar el PDF a la carpeta personal (`~/PDF`): això només passa quan imprimeixes des de la mateixa US1.


---
[← Anterior: a.1](02-a1-impressio-ad.md) · [Inici](README.md) · [Següent: b.1 →](04-b1-ports-protocols.md)
