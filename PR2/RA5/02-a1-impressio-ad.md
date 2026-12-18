[M06](../../README.md) › **Projecte 2 (PR2)** › [RA5 · Servidors d'impressió](README.md)

[← Anterior: Context](00-infraestructura.md) · [Inici](README.md) · [Següent: a.2 →](03-a2-impressio-cups.md)

# a.1 · Imprimir a impressores publicades a l'AD des d'equips del domini

> **Què has de saber:** Des d'un equip membre del domini (WC1), trobar una impressora publicada a l'Active Directory, connectar-s'hi i imprimir-hi, i demostrar que el treball passa pel servidor WS1.

**Què demana la rúbrica:** *Impressió en impressores publicades en ADDS, des de màquines membre del domini.*

### Què és

Quan una impressora del WS1 està **publicada** a l'Active Directory, és un objecte més del directori (com un usuari o un equip). Qualsevol equip del domini la pot **cercar** pel nom, per la ubicació o per les característiques (color, doble cara…), sense saber a quin servidor és. Aquest apartat demostra el costat del **client**: que des de WC1 la trobes i hi imprimeixes.

La impressora l'has de tenir creada i publicada abans (apartat [e.1](07-e1-cua-publicada-ad.md)).

### Com es fa al PR2

#### 1. Cercar la impressora al directori (eina gràfica)

A WC1, inicia sessió amb un **usuari del domini** que sigui del grup `G_Impressio`:

1. *Configuració → Bluetooth i dispositius → Impressores i escàners → Afegeix un dispositiu*.
2. Clica *Afegeix-ne manualment* (o *La impressora que vull no és a la llista*).
3. Tria *Cerca una impressora al directori, segons la ubicació o les característiques*.
4. Clica *Cerca ara*: hi han de sortir `Aula-BN` i `Aula-Color` del servidor WS1. Tria-la i accepta.

També pots obrir directament la finestra de cerca de l'AD:

```powershell
rundll32 dsquery.dll,OpenQueryWindow     # Cerca → Impressores
```

#### 2. Connectar-s'hi amb PowerShell (alternativa)

```powershell
Add-Printer -ConnectionName "\\ws1.grupX.xxx.yyy\Aula-BN"   # connexió a la cua del servidor
Get-Printer | Format-Table Name, Type, ComputerName, ShareName  # Type = Connection
```

#### 3. Imprimir i veure el treball al servidor

Imprimeix una pàgina de prova (*Propietats de la impressora → Imprimeix una pàgina de prova*) o:

```powershell
"Prova a.1 · $env:USERNAME · $(Get-Date)" | Out-Printer -Name "\\ws1.grupX.xxx.yyy\Aula-BN"
```

Al WS1, mira la cua **mentre** el treball hi és, o pausa la impressora abans per tenir temps de fer la captura:

```powershell
Get-PrintJob -PrinterName Aula-BN | Format-Table Id, DocumentName, UserName, JobStatus, SubmittedTime
```

### Com es comprova

- La captura de la **cerca al directori** amb les impressores trobades.
- La impressora a la llista de WC1 com a **connexió** (`Type = Connection`).
- El treball a la **cua del WS1** amb l'usuari del domini, i el paper (o el PDF) que en surt.
- **Prova negativa:** un usuari que **no** és de `G_Impressio` rep *Accés denegat* en imprimir. Això demostra que la cua està protegida (Fita 1, punt 12).

### Errors habituals

- La cerca no troba res: la impressora **no està publicada** (casella *Mostra a la llista del directori*) o WC1 no fa servir el DNS del domini.
- *Windows no es pot connectar a la impressora* (error 0x0000011b o semblant): el **controlador** no és al client i l'usuari no és administrador. Instal·la el controlador abans com a administrador o desplega'l per GPO (vegeu la [teoria](01-teoria-impressio.md), apartat 6).
- Imprimir amb un usuari **local** de WC1: aquest apartat demana un usuari del domini.


---
[← Anterior: Context](00-infraestructura.md) · [Inici](README.md) · [Següent: a.2 →](03-a2-impressio-cups.md)
