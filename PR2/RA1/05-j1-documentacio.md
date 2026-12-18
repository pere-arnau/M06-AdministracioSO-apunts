[M06](../../README.md) › **Projecte 2 (PR2)** › [RA1 · Servei de directori](README.md)

[← Anterior: i.1](04-i1-gpupdate-gpresult.md) · [Inici](README.md) · Següent →

# j.1 · Documentar els canvis del directori al PR2

> **Què has de saber:** Documentar l'estructura del directori del PR2 (UO, grups, delegacions i GPO) de manera que un altre tècnic l'entengui i la pugui refer, i fer-ho a partir de les dades reals del domini, no de memòria.

**Què demana la rúbrica (proposta):** *Documenta els canvis del directori al PR2 (UO, delegació, GPO).*

### Què és

Al PR1 vas documentar el domini sencer. Al PR2 només cal documentar **el que hi has afegit o canviat**: l'estructura d'UO, els grups nous, la **delegació** i les **GPO**, amb on estan enllaçades i què fan. Una bona documentació es fa **a partir del que diu el servidor** (ordres i informes), perquè així és exacta.

### Com es fa al PR2

#### 1. Treure les dades del domini

```powershell
Get-ADOrganizationalUnit -Filter * -SearchBase "OU=GrupX,DC=grupX,DC=xxx,DC=yyy" | Format-Table Name, DistinguishedName
Get-ADGroup -Filter * -SearchBase "OU=GrupX,DC=grupX,DC=xxx,DC=yyy" | ForEach-Object { "$($_.Name): " + ((Get-ADGroupMember $_ | Select-Object -Expand Name) -join ", ") }
Get-GPO -All | Format-Table DisplayName, GpoStatus, ModificationTime
Get-GPInheritance -Target "OU=Usuaris,OU=GrupX,DC=grupX,DC=xxx,DC=yyy"
Get-GPOReport -Name "GPO-Usuaris" -ReportType Html -Path C:\doc\GPO-Usuaris.html
dsacls "OU=Usuaris,OU=GrupX,DC=grupX,DC=xxx,DC=yyy" | Select-String "G_Suport"
```

#### 2. Escriure el document

El document té quatre parts:

1. **Esquema de l'estructura.** Un dibuix de l'arbre d'UO amb el que hi ha a cada una. Per exemple:

```mermaid
flowchart TD
  D["grupX.xxx.yyy"] --> G["OU GrupX"]
  G --> U["OU Usuaris<br/>delegada a G_Suport<br/>GPO-Usuaris"]
  G --> E["OU Equips-Aula<br/>WC1 · GPO-Equips"]
  G --> GR["G_Suport · G_Impressio"]
```

2. **Taula de grups:** nom, àmbit, membres i per a què serveix.
3. **Taula de delegacions:** UO, grup, tasques delegades i com s'ha comprovat ([d.3](02-d3-delegacio-uo.md)).
4. **Taula de GPO:** nom, on està enllaçada, part d'equip o d'usuari, què configura i com s'ha comprovat ([i.1](04-i1-gpupdate-gpresult.md)). Adjunta l'informe HTML de `Get-GPOReport`.

### Com es comprova

- L'esquema coincideix amb `Get-ADOrganizationalUnit`.
- Cada GPO i cada delegació té **on**, **què** i **com s'ha comprovat**.
- Un company podria refer l'estructura només amb el document.

### Errors habituals

- Copiar la documentació del PR1: aquí només va el que és nou.
- Una llista de captures sense explicar.
- Documentar el que es volia fer i no el que hi ha realment al servidor.

---
[← Anterior: i.1](04-i1-gpupdate-gpresult.md) · [Inici](README.md) · Següent →
