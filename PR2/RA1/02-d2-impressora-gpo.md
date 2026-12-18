[M06](../../README.md) › **Projecte 2 (PR2)** › [RA1 · Servei de directori](README.md)

[← Anterior: Context](00-infraestructura.md) · [Inici](README.md) · [Següent: i.1 →](03-i1-gpupdate-gpresult.md)

# d.2 · Assignar una impressora de xarxa per GPO

> **Què has de saber:** Fer que la impressora `Aula-BN` del WS1 arribi sola als equips (o als usuaris) d'una UO mitjançant una GPO, i demostrar-ho en un client que no la tenia.

**Què demana la rúbrica:** *assignació d'impressora de xarxa a usuari o a sistema client de domini mitjançant GPO.*

### Què és

En lloc que cada usuari busqui i afegeixi la impressora, l'administrador crea una **GPO** que la reparteix. Quan la GPO s'aplica, la impressora **apareix sola**. Si després es treu la GPO (amb l'acció *Suprimeix*), la impressora també desapareix de tots els equips.

Es pot assignar a l'**equip** (tothom qui hi entri la tindrà) o a l'**usuari** (la tindrà a qualsevol equip on iniciï sessió). Per evitar el problema dels controladors (vegeu la [teoria](01-teoria-directori-pr2.md), apartat 2), aquí es fa a l'**equip**.

### Com es fa al PR2

#### 1. Preparar

- La impressora `Aula-BN` ha d'estar **compartida** al WS1 (RA5, [e.1](../RA5/07-e1-cua-publicada-ad.md)).
- WC1 ha de ser en una **UO** pròpia, per exemple `Equips-Aula`. Si és al contenidor `Computers`, mou-lo: les GPO no s'enllacen a contenidors.

#### 2. Crear la GPO

1. Obre `gpmc.msc` al WS1. Clic dret a la UO `Equips-Aula` → **Crea una GPO en aquest domini i enllaça-la aquí** → nom `GPO-Impressora-Aula`.
2. Edita-la: *Configuració de l'equip → Preferències → Configuració del Tauler de control → Impressores*.
3. Clic dret → *Nou → Impressora compartida*.
   - **Acció:** *Actualitza*.
   - **Camí compartit:** `\\ws1.grupX.xxx.yyy\Aula-BN`.
   - Marca **Defineix aquesta impressora com a predeterminada** si vols.

Si prefereixes fer servir l'eina de la RA5: a *Administració d'impressió*, clic dret a `Aula-BN` → **Desplega amb la directiva de grup**, tria la GPO i marca *Equips als quals s'aplica aquest GPO*.

#### 3. Aplicar-la al client

A WC1, en un terminal d'administrador:

```powershell
gpupdate /force
Restart-Computer          # la part d'equip s'aplica en arrencar
```

Després de reiniciar, inicia sessió amb un usuari **normal** del domini.

### Com es comprova

```powershell
Get-Printer | Format-Table Name, Type, ComputerName     # hi ha d'aparèixer \\ws1...\Aula-BN
gpresult /scope computer /r                              # GPO-Impressora-Aula a «Objectes de directiva aplicats»
```

- Una captura **abans** (WC1 sense la impressora) i una **després** (amb la impressora), amb un usuari que no l'ha afegit mai.
- La GPO a `gpresult` (és el lligam amb l'[i.1](03-i1-gpupdate-gpresult.md)).
- Una impressió de prova que arriba a la cua del WS1.

### Errors habituals

- Enllaçar la GPO a una UO on no hi ha l'equip (o l'usuari, si l'has posada a la part d'usuari).
- WC1 al contenidor `Computers`: no rep cap GPO enllaçada a una UO.
- Assignar-la a l'usuari i que surti un error de controlador: és la protecció de *PrintNightmare*. Fes-la a l'equip o instal·la el controlador abans.
- No reiniciar: la configuració de l'equip s'aplica en arrencar.

---
[← Anterior: Context](00-infraestructura.md) · [Inici](README.md) · [Següent: i.1 →](03-i1-gpupdate-gpresult.md)
