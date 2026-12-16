[M06](../../README.md) › **Projecte 1 (PR1)** › [RA1 · Servei de directori](README.md)

[← Anterior: d.1](04-d1-configuracio-dc.md) · [Inici](README.md) · [Següent: e.1 →](06-e1-dns.md)

# d.2 · Instal·lar programari amb una GPO

> **Què has de saber:** Assignar o publicar un paquet MSI a tots els equips o usuaris d'una UO.

### Què és

Una GPO també pot **instal·lar programes** sense anar equip per equip. Windows ho fa amb paquets **MSI**. Hi ha dues maneres:

- **Assignar**: el programa s'instal·la **sol**. Si l'assignes a un equip, s'instal·la quan l'equip arrenca.
- **Publicar**: el programa queda **disponible** perquè l'usuari l'instal·li si vol. Només es pot publicar a **usuaris**.

Pots fer servir **qualsevol programa** que tingui paquet MSI. A l'exemple s'assigna el **7-Zip** a WC1.

```mermaid
sequenceDiagram
    participant WS1 as WS1 (DC + carpeta compartida)
    participant WC1 as WC1 (client)
    WC1->>WS1: En arrencar, demana les GPO
    WS1-->>WC1: GPO_Software: instal·la \\WS1\Software$\7z-x64.msi
    WC1->>WC1: Instal·la el 7-Zip
```

### Com es fa al PR1

1. Descarrega el MSI de la web oficial del programa.
2. Desa'l en una **carpeta compartida** de WS1 on els equips tinguin permís de **lectura**.
3. Crea una GPO i **vincula-la** a la UO on hi ha WC1.
4. A *Configuració de l'equip → Directives → Configuració de programari → Instal·lació de programari*, afegeix el paquet escrivint la ruta de xarxa (`\\WS1\Software$\7z-x64.msi`) i tria **Assignat**.
5. A WC1, executa `gpupdate /force` i **reinicia**.

```powershell
New-SmbShare -Name Software$ -Path C:\Software -ReadAccess "Authenticated Users"
```

### Com es comprova

A WC1, després de reiniciar:

```powershell
gpresult /r
Get-Package | Where Name -like "*7-Zip*"
```

### Errors habituals

- Fer servir un `.exe` en lloc d'un **MSI**.
- Posar una ruta local (`C:\...`) en lloc d'una ruta de xarxa (`\\WS1\...`).
- No reiniciar el client.

---
[← Anterior: d.1](04-d1-configuracio-dc.md) · [Inici](README.md) · [Següent: e.1 →](06-e1-dns.md)
