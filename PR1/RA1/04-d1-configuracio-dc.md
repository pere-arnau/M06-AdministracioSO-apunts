[M06](../../README.md) › **Projecte 1 (PR1)** › [RA1 · Servei de directori](README.md)

[← Anterior: c.1](03-c1-instal-lacio.md) · [Inici](README.md) · [Següent: d.2 →](05-d2-programari-gpo.md)

# d.1 · Configurar el controlador de domini

> **Què has de saber:** Llegir i justificar la configuració del controlador de domini.

### Què és

A d.1 has de mostrar **com ha quedat configurat** el controlador de domini i **explicar cada dada**. No n'hi ha prou amb una captura de l'assistent: has de llegir cada dada amb una comanda.

| Dada | Què vol dir |
|---|---|
| Nom DNS i nom NetBIOS | El nom llarg (`grupX.xxx.yyy`) i el curt (`GRUPX`) del domini |
| Nivell funcional | Quines funcions té el domini i quines versions de Windows Server poden ser DC. Windows Server 2025 admet els nivells **2016** i **2025** |
| Rols FSMO | Cinc tasques que només pot fer **un** DC alhora. Amb un sol DC, totes són a WS1 |
| Catàleg global | Una còpia resumida de tot el bosc per fer cerques ràpides. Amb un sol DC, és WS1 |
| Rutes de `NTDS.dit` i `SYSVOL` | On es guarden la base de dades i les directives |
| Font horària | Qui dona l'hora al domini. Recorda que Kerberos no tolera més de 5 minuts de diferència |

### Com es fa al PR1

Fes una taula **Dada · Valor · Per què** amb totes les dades anteriors i la comanda que la demostra.

### Com es comprova

```powershell
Get-ADDomain | Format-List DNSRoot,NetBIOSName,DomainMode
Get-ADForest | Format-List ForestMode,GlobalCatalogs
netdom query fsmo
w32tm /query /status
```

### Errors habituals

- Deixar el nivell funcional per defecte **sense saber què vol dir**.
- Posar valors que no coincideixen amb la sortida de les comandes.

---
[← Anterior: c.1](03-c1-instal-lacio.md) · [Inici](README.md) · [Següent: d.2 →](05-d2-programari-gpo.md)
