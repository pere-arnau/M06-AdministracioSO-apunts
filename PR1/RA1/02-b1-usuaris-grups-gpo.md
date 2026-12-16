[M06](../../README.md) › **Projecte 1 (PR1)** › [RA1 · Servei de directori](README.md)

[← Anterior: a.1](01-a1-objectes.md) · [Inici](README.md) · [Següent: c.1 →](03-c1-instal-lacio.md)

# b.1 · Crear usuaris, grups, UO i GPO

> **Què has de saber:** Dissenyar l'estructura i crear UO, usuaris, grups (AGDLP) i una GPO.

### Què és

- Una **UO** és un contenidor per **ordenar** objectes i aplicar-hi **GPO**.
- Un **grup** serveix per donar **permisos**.
- Un usuari és només a **una UO**, però pot ser a **molts grups**.

La bona pràctica per als grups és **AGDLP** (teoria, apartat 4):

```mermaid
flowchart LR
    A["Usuaris"] --> G["Grup global<br/>GG_Alumnes"]
    G --> DL["Grup local de domini<br/>DL_Software_Lectura"]
    DL --> P["Permís sobre<br/>el recurs"]
```

Així, quan arriba una persona nova, només l'has d'afegir al seu grup global i ja té tots els permisos.

L'**esquema** (les regles dels objectes) **no s'ha d'ampliar**: només has de crear objectes.

### Com es fa al PR1

1. **Dissenya** abans de crear: quines UO tindràs (per exemple, Equips, Alumnes, Professorat, Grups) i com posaràs els noms.
2. Crea les **UO**, un **usuari per membre** del grup i **dos grups** seguint AGDLP.
3. Crea una **GPO** que faci alguna cosa que es pugui comprovar i **vincula-la** a una UO (amb `gpmc.msc`).

Exemple amb PowerShell (canvia els noms pels teus):

```powershell
New-ADOrganizationalUnit -Name "Alumnes" -Path "DC=grupX,DC=xxx,DC=yyy"
New-ADGroup -Name "GG_Alumnes" -GroupScope Global -Path "OU=Grups,DC=grupX,DC=xxx,DC=yyy"
New-ADUser -Name "Nom Cognom" -SamAccountName ncognom `
  -Path "OU=Alumnes,DC=grupX,DC=xxx,DC=yyy" `
  -AccountPassword (Read-Host -AsSecureString "Contrasenya") -Enabled $true
Add-ADGroupMember -Identity GG_Alumnes -Members ncognom
New-GPO -Name "GPO_Alumnes" | New-GPLink -Target "OU=Alumnes,DC=grupX,DC=xxx,DC=yyy"
```

`Read-Host -AsSecureString` demana la contrasenya sense que quedi escrita enlloc.

### Com es comprova

```powershell
Get-ADGroupMember GG_Alumnes
gpresult /r          # a l'equip on s'ha d'aplicar la GPO
```

### Errors habituals

- Deixar tots els usuaris al contenidor *Users*.
- Crear la GPO però **no vincular-la** a cap UO.
- No explicar per què has fet cada UO o grup.

---
[← Anterior: a.1](01-a1-objectes.md) · [Inici](README.md) · [Següent: c.1 →](03-c1-instal-lacio.md)
