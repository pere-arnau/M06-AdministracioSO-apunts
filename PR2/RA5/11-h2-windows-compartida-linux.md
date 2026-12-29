[M06](../../README.md) › **Projecte 2 (PR2)** › [RA5 · Servidors d'impressió](README.md)

[← Anterior: h.1](10-h1-linux-compartida-windows.md) · [Inici](README.md) · [Següent: i.1 →](12-i1-doc-cups.md)

# h.2 · Afegir una impressora compartida de Windows al servidor Linux

> **Què has de saber:** Afegir al servidor CUPS de US1 la impressora PDF-Compartida del WS1 com a impressora de xarxa (SMB), de manera que els clients Linux la puguin fer servir.

**Què demana la rúbrica:** *Addició d'impressores compartides de Windows com a impressores de xarxa en servidor Linux.*

### Què és

Les impressores compartides del WS1 es fan servir per **SMB** (port 445). CUPS les pot fer servir gràcies a Samba: el paquet `smbclient` hi afegeix el **backend `smb`**. Així CUPS entén les adreces que comencen per `smb://`.

Com que la `PDF-Compartida` desa al fitxer el que rep tal com arriba, a Linux la configures com a cua **sense controlador** (*raw*) i hi envies fitxers **PDF**.

### Com es fa al PR2

#### 1. Un usuari del domini per imprimir

CUPS s'ha d'identificar al WS1. Crea a l'AD un usuari només per a això, per exemple `svc_impressio`, membre de `G_Impressio` i **sense cap altre permís**.

#### 2. Afegir la impressora a US1

```bash
sudo apt install -y smbclient              # afegeix el backend smb de CUPS
lpinfo -v | grep smb                       # «network smb»: el backend està disponible
read -rs -p 'Contrasenya: ' P; echo        # la demana sense ensenyar-la, i no queda a l'historial
sudo lpadmin -p WS1-PDF -E \
  -v "smb://svc_impressio:$P@GRUPX/ws1.grupX.xxx.yyy/PDF-Compartida" \
  -m raw -L "WS1 · Windows Server" -o printer-is-shared=true
unset P
```

O a la web de CUPS: *Add Printer → Windows Printer via SAMBA* i el mateix URI.

> **Seguretat:** la contrasenya queda escrita a `/etc/cups/printers.conf`, que només pot llegir `root`. Per això es fa servir un usuari que **només pot imprimir**. A l'empresa real es faria amb Kerberos (`auth-info-required=negotiate`).

CUPS avisa que les cues *raw* estan **obsoletes** (*deprecated*). Encara funcionen i, en aquest cas, són el que cal.

#### 3. Provar-ho

```bash
lp -d WS1-PDF prova.pdf
lpstat -W completed -o WS1-PDF
```

Al WS1 apareix el PDF a `C:\Impressions\pdf-compartida.pdf`.

### Com es comprova

- `lpstat -v WS1-PDF` amb l'URI `smb://`. CUPS n'amaga l'usuari i la contrasenya: és la captura bona per a la memòria.
- La impressora **compartida** a US1: UD1 la pot fer servir (apartat [g.1](09-g1-linux-a-windows.md)).
- El fitxer al WS1, amb la data i l'hora de la prova.

### Errors habituals

- `lpinfo -v` no mostra `smb`: falta el paquet `smbclient`.
- El treball falla amb *NT_STATUS_LOGON_FAILURE*: l'usuari, la contrasenya o el domini són incorrectes. Si la contrasenya té caràcters especials, codifica'ls a l'URI (per exemple, `@` s'escriu `%40`).
- *NT_STATUS_ACCESS_DENIED*: l'usuari no té permís **Imprimeix** a la impressora del WS1.
- Enviar-hi un `.txt`: com que la cua és *raw*, el fitxer «PDF» del WS1 serà text i no s'obrirà. Envia-hi PDF.


---
[← Anterior: h.1](10-h1-linux-compartida-windows.md) · [Inici](README.md) · [Següent: i.1 →](12-i1-doc-cups.md)
