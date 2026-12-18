[M06](../../README.md) › **Projecte 2 (PR2)** › [RA5 · Servidors d'impressió](README.md)

[← Anterior: b.1](04-b1-ports-protocols.md) · [Inici](README.md) · [Següent: d.1 →](06-d1-cups-web.md)

# c.1 · Eines gràfiques del sistema per gestionar impressores (no web)

> **Què has de saber:** Fer servir i documentar l'eina gràfica pròpia de cada sistema operatiu (no la web de CUPS) per afegir, configurar i gestionar impressores i cues.

**Què demana la rúbrica:** *Documenta l'operativitat de les eines gràfiques pròpies de cada sistema operatiu (NO web) per a la gestió d'impressores.*

### Què és

Cada sistema operatiu porta les seves eines gràfiques per gestionar impressores. La rúbrica diu clarament **NO web**: la interfície web de CUPS va a l'apartat [d.1](06-d1-cups-web.md). Aquí has de mostrar que saps fer les tasques habituals amb l'eina de **cada** sistema del projecte.

| Sistema | Eina gràfica | Com s'obre |
|---|---|---|
| Windows Server (WS1) | **Administració d'impressió** | `printmanagement.msc` |
| Windows Server i Windows 11 | **Configuració → Impressores i escàners** | Menú d'inici |
| Windows (clàssica) | **Propietats del servidor d'impressió** i *Dispositius i impressores* | `printui /s` · `control printers` |
| Ubuntu Desktop (UD1) | **Configuració → Impressores** (GNOME) | Menú d'aplicacions |
| Ubuntu Desktop | **system-config-printer** (més opcions) | `sudo apt install system-config-printer` |

### Com es fa al PR2

Per a **cada** eina, documenta amb captures almenys aquestes operacions:

1. **Veure** les impressores i el seu estat.
2. **Afegir** una impressora (o una connexió).
3. Canviar una **propietat**: la predeterminada, el color o la doble cara, la ubicació.
4. **Veure la cua**, **pausar** un treball i **cancel·lar-lo**.
5. Només a WS1: a *Administració d'impressió*, el node **Controladors** (quins controladors hi ha), **Ports** i el filtre **Impressores amb treballs**.

> **Truc:** pausa la impressora abans d'imprimir (*Pausa la impressió*). Així el treball es queda a la cua i tens temps de fer la captura de la gestió.

### Com es comprova

- Una seqüència de captures **per a cada sistema** (Windows i Linux), amb les cinc operacions.
- Cada captura té un peu que diu **què s'hi veu**.

### Errors habituals

- Posar captures de la web de CUPS (`:631`): no compten per a aquest apartat.
- Documentar només Windows o només Linux.
- Captures sense explicació, o amb l'eina oberta però sense fer cap operació.


---
[← Anterior: b.1](04-b1-ports-protocols.md) · [Inici](README.md) · [Següent: d.1 →](06-d1-cups-web.md)
