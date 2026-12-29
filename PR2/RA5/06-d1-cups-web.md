[M06](../../README.md) › **Projecte 2 (PR2)** › [RA5 · Servidors d'impressió](README.md)

[← Anterior: c.1](05-c1-eines-grafiques.md) · [Inici](README.md) · [Següent: e.1 →](07-e1-cua-publicada-ad.md)

# d.1 · Configurar les impressores amb la interfície web de CUPS

> **Què has de saber:** Instal·lar CUPS a US1, obrir-ne la interfície web de manera segura i configurar-hi les impressores demanades (PDF i la de l'aula), compartides a la xarxa del grup.

**Què demana la rúbrica:** *Configura les impressores demanades emprant la interfície web de CUPS en servidor Linux.*

### Què és

CUPS porta un **servidor web propi al port 631**. Des d'un navegador pots afegir impressores, canviar-ne les opcions i gestionar-ne les cues, sense entrar al servidor per SSH. Com que US1 és un **servidor sense escriptori**, la web és la manera gràfica d'administrar-lo.

Per defecte CUPS **només escolta a la mateixa màquina** (`localhost`). Per poder-hi entrar des d'una altra màquina, has de fer tres coses:

1. Fer que escolti a la xarxa.
2. Permetre l'administració remota.
3. Tenir un usuari amb permís d'administrar, del grup `lpadmin`.

### Com es fa al PR2

#### 1. Instal·lar CUPS i la impressora PDF a US1

```bash
sudo apt update
sudo apt install -y cups printer-driver-cups-pdf   # CUPS i el «controlador» que genera PDF
sudo usermod -aG lpadmin $USER                      # el teu usuari pot administrar CUPS
sudo systemctl enable --now cups
lpstat -p                                           # ja hi ha una impressora «PDF»
```

#### 2. Obrir la web a la xarxa del grup

```bash
sudo cupsctl --remote-admin --remote-any --share-printers
sudo ss -tlnp | grep 631            # ha d'escoltar a 0.0.0.0:631, no només a 127.0.0.1
sudo ufw allow from 10.20.0.0/16 to any port 631 proto tcp   # si fas servir ufw
```

`--remote-any` obre CUPS a **qualsevol** xarxa. Al projecte n'hi ha prou amb la xarxa del grup. Per limitar-ho, edita `/etc/cups/cupsd.conf` i, a les seccions `<Location />` i `<Location /admin>`, posa `Allow from 10.20.0.0/16` en lloc de `Allow all`.

#### 3. Afegir la impressora de l'aula des de la web

Des d'UD1 o des del portàtil, obre `https://us1.grupX.xxx.yyy:631`. El certificat és **autosignat**: accepta l'avís.

1. *Administration → Add Printer*. Entra amb el teu usuari de US1.
2. Tria *Internet Printing Protocol (ipp)* o *AppSocket/HP JetDirect*. Escriu l'URI: `ipp://10.20.0.100/ipp/print` o `socket://10.20.0.100:9100`.
3. **Nom:** `Aula-CUPS`. **Ubicació:** `Aula 2.01`. Marca **Share This Printer**.
4. **Model:** *IPP Everywhere* si la impressora l'accepta. Si no, el model del fabricant o *Generic PostScript*.
5. A *Set Default Options*, tria la mida A4 i el blanc i negre.

#### 4. Compartir la impressora PDF

La cua `PDF` es crea **sense compartir**, encara que hagis fet servir `--share-printers`. Són dos interruptors: un per al servidor i un per a cada impressora, i calen tots dos.

A *Printers → PDF → Administration → Modify Printer*, marca **Share This Printer**. O amb una ordre:

```bash
sudo lpadmin -p PDF -o printer-is-shared=true
```

### Com es comprova

- Les captures de la **web** amb el procés d'alta de `Aula-CUPS` i la llista final d'impressores (*Printers*), on totes dues surten *Shared*.
- `lpstat -t` a US1: impressores, URI i estat.
- Una **pàgina de prova** des de la web (*Maintenance → Print Test Page*).

### Errors habituals

- *Forbidden* o *Unauthorized* en entrar a *Administration*: l'usuari no és del grup `lpadmin`, o falta `--remote-admin`.
- La web no carrega des d'una altra màquina: falta `--remote-any`, falta el `Listen` o el tallafoc té el 631 tancat.
- Oblidar **Share This Printer**: la impressora funciona a US1, però els clients no la veuen o reben *The printer or class is not shared*.


---
[← Anterior: c.1](05-c1-eines-grafiques.md) · [Inici](README.md) · [Següent: e.1 →](07-e1-cua-publicada-ad.md)
