[M06](../../README.md) › **Projecte 1 (PR1)** › [RA1 · Servei de directori](README.md)

[← Anterior: e.1](06-e1-dns.md) · [Inici](README.md) · [Següent: f.1 →](08-f1-cerques.md)

# e.3 · Dues sessions remotes alhora al controlador de domini

> **Què has de saber:** Escriptori remot (RDP), NLA i el límit de dues connexions.

### Què és

L'**Escriptori remot** (protocol **RDP**, port **3389**) permet obrir una sessió gràfica a WS1 des d'un altre equip: amb `mstsc` des de Windows o amb **Remmina** des de Linux. Amb **NLA**, l'usuari s'ha d'identificar **abans** de rebre l'escriptori, cosa que protegeix el servidor.

Un Windows Server permet **dues sessions d'administració alhora** sense llicències addicionals. El PR1 demana precisament això: **dues sessions simultànies amb dos comptes diferents**.

```mermaid
flowchart LR
    WC1["WC1 · mstsc<br/>GRUPX\usuari1"] -- "RDP 3389" --> WS1["WS1<br/>2 sessions"]
    UD1["UD1 · Remmina<br/>GRUPX\usuari2"] -- "RDP 3389" --> WS1
```

### Com es fa al PR1

1. Activa l'Escriptori remot a WS1 (*Configuració → Sistema → Escriptori remot*).
2. Comprova quins comptes hi poden entrar (els administradors del domini ja en tenen permís).
3. Connecta't des de **WC1** amb un compte i, **alhora**, des d'**UD1** amb un **altre** compte.

### Com es comprova

A WS1, amb les dues sessions obertes:

```bat
qwinsta
```

Ha de mostrar **dues sessions actives** de comptes diferents. Aquest apartat també serveix per a la RA4.

### Errors habituals

- Fer les dues connexions amb el **mateix compte**: la segona expulsa la primera.
- Fer-les en moments diferents en lloc de fer-les **alhora**.

---
[← Anterior: e.1](06-e1-dns.md) · [Inici](README.md) · [Següent: f.1 →](08-f1-cerques.md)
