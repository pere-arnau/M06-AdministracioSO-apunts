[M06](../../README.md) › **Projecte 1 (PR1)** › [RA1 · Servei de directori](README.md)

[← Anterior: Context](00-infraestructura.md) · [Inici](README.md) · [Següent: b.1 →](02-b1-usuaris-grups-gpo.md)

# a.1 · Identificar els objectes de l'Active Directory

> **Què has de saber:** Quins objectes té el teu domini i per a què serveix cadascun.

### Què és

El teu domini és un **arbre d'objectes** (teoria, apartat 2). A l'apartat a.1 has de fer l'**inventari**: dir quins objectes hi ha, on són i per a què serveixen.

```mermaid
flowchart TD
    D["grupX.xxx.yyy<br/>(domini)"]
    D --> DC["Domain Controllers<br/>WS1"]
    D --> E["OU Equips<br/>WC1 · UD1"]
    D --> A["OU Alumnes<br/>usuaris"]
    D --> G["OU Grups<br/>GG_* · DL_*"]
```

Els objectes que no poden faltar:

- El **controlador de domini** (WS1).
- Els **equips client** (WC1 i UD1), un cop units al domini.
- Els **usuaris** de l'empresa, com a mínim un per membre del grup.
- Els **grups**, que serveixen per donar permisos.
- Les **unitats organitzatives** (UO), que serveixen per ordenar i per aplicar GPO.
- Les **GPO**, les directives.

### Com es fa al PR1

1. Obre **Usuaris i equips de l'Active Directory** (`dsa.msc`) a WS1 i recorre l'arbre.
2. Fes una taula amb cada objecte: **nom, tipus, on és (UO) i per a què serveix**.
3. Confirma la taula amb PowerShell.

### Com es comprova

```powershell
Get-ADDomain | Format-List Name,DNSRoot,NetBIOSName
Get-ADOrganizationalUnit -Filter * | Select DistinguishedName
Get-ADUser -Filter * | Select Name,SamAccountName
Get-ADGroup -Filter * | Select Name,GroupScope
Get-ADComputer -Filter * | Select Name
Get-GPO -All | Select DisplayName
```

### Errors habituals

- Copiar una taula d'un altre lloc que no coincideix amb el teu domini.
- Oblidar els equips perquè només s'ha mirat una UO.
- No dir per a què serveix cada objecte.

---
[← Anterior: Context](00-infraestructura.md) · [Inici](README.md) · [Següent: b.1 →](02-b1-usuaris-grups-gpo.md)
