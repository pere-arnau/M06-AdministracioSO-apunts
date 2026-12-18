[M06](../../README.md) › **Projecte 2 (PR2)** › [RA5 · Servidors d'impressió](README.md)

[← Anterior: i.2](13-i2-tres-config-windows.md) · [Inici](README.md) · Següent →

# g.2 · Assignar una impressora de xarxa per GPO

> **Què has de saber:** Fer que la impressora `Aula-BN` del WS1 arribi sola als equips (o als usuaris) d'una UO mitjançant una GPO, i demostrar-ho en un client que no la tenia.

**Què demana la rúbrica:** *assignació d'impressora de xarxa a usuari o a sistema client de domini mitjançant GPO.* Aquesta fila era a la RA1 i el professorat l'ha passada a la RA5: tota la impressió del PR2 s'avalua aquí.

### Què és

Una **GPO** (directiva de grup) és un paquet de configuracions que el controlador de domini aplica als equips o als usuaris d'una **UO**. Ja les vas fer servir al PR1 (RA1). Aquí en fas servir una per repartir impressores.

En lloc que cada usuari busqui i afegeixi la impressora, l'administrador crea una **GPO** que la reparteix. Quan la GPO s'aplica, la impressora **apareix sola**. Si després es treu la GPO (amb l'acció *Suprimeix*), la impressora també desapareix de tots els equips.

Es pot assignar a l'**equip** (tothom qui hi entri la tindrà) o a l'**usuari** (la tindrà a qualsevol equip on iniciï sessió). Per evitar el problema dels controladors (vegeu la [teoria](01-teoria-impressio.md), apartat 6), aquí es fa a l'**equip**.

### Com es fa al PR2

#### 1. Preparar

- La impressora `Aula-BN` ha d'estar **compartida** al WS1 (apartat [e.1](07-e1-cua-publicada-ad.md)).
- WC1 ha de ser en una **UO** pròpia, per exemple `Equips-Aula`. Si és al contenidor `Computers`, mou-lo: les GPO no s'enllacen a contenidors.

#### 2. Crear la GPO

1. Obre `gpmc.msc` al WS1. Clic dret a la UO `Equips-Aula` → **Crea una GPO en aquest domini i enllaça-la aquí** → nom `GPO-Impressora-Aula`.
2. Edita-la: *Configuració de l'equip → Preferències → Configuració del Tauler de control → Impressores*.
3. Clic dret → *Nou → Impressora compartida*.
   - **Acció:** *Actualitza*.
   - **Camí compartit:** `\\ws1.grupX.xxx.yyy\Aula-BN`.
   - Marca **Defineix aquesta impressora com a predeterminada** si vols.

També ho pots fer des de l'eina del servidor d'impressió: a *Administració d'impressió*, clic dret a `Aula-BN` → **Desplega amb la directiva de grup**, tria la GPO i marca *Equips als quals s'aplica aquest GPO*.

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
- La GPO a `gpresult /r` (a *Objectes de directiva de grup aplicats*).
- Una impressió de prova que arriba a la cua del WS1.

### Errors habituals

- Enllaçar la GPO a una UO on no hi ha l'equip (o l'usuari, si l'has posada a la part d'usuari).
- WC1 al contenidor `Computers`: no rep cap GPO enllaçada a una UO.
- Assignar-la a l'usuari i que surti un error de controlador: és la protecció de *PrintNightmare*. Fes-la a l'equip o instal·la el controlador abans.
- No reiniciar: la configuració de l'equip s'aplica en arrencar.

---
[← Anterior: i.2](13-i2-tres-config-windows.md) · [Inici](README.md) · Següent →
