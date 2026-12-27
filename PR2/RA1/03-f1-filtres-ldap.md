[M06](../../README.md) › **Projecte 2 (PR2)** › [RA1 · Servei de directori](README.md)

[← Anterior: d.3](02-d3-delegacio-uo.md) · [Inici](README.md) · [Següent: i.1 →](04-i1-gpupdate-gpresult.md)

# f.1 · Cercar objectes del directori amb filtres LDAP

> **Què has de saber:** Escriure filtres LDAP per trobar objectes concrets del teu domini (comptes d'una UO, desactivats, membres d'un grup, equips amb un sistema operatiu) i fer-los servir amb PowerShell, amb `dsquery` i en una consulta desada de la consola.

**Què demana la rúbrica (proposta):** *Aplica filtres de cerca sobre els objectes del PR2: comptes de la UO delegada, grups i equips, amb una consulta LDAP (`Get-ADObject -LDAPFilter` o `dsquery`) i el resultat comentat.*

### Què és

Al PR1 vas cercar objectes amb la finestra *Cerca* de la consola. Per darrere, totes les cerques a l'AD són consultes **LDAP**, i les pots escriure tu amb un **filtre**. És el que fan els scripts, les aplicacions que s'autentiquen contra l'AD i els administradors quan han de trobar coses que la cerca senzilla no troba.

Un filtre LDAP s'escriu **entre parèntesis** i amb l'operador **al davant**:

| Filtre | Què troba |
|---|---|
| `(objectClass=user)` | Objectes de la classe usuari (també els equips, que en deriven) |
| `(&(objectCategory=person)(objectClass=user))` | Només usuaris de debò: **i** (`&`) |
| `(\|(department=Suport)(department=Sistemes))` | Un departament **o** (`\|`) l'altre |
| `(!(mail=*))` | Que **no** (`!`) tinguin correu (`*` = qualsevol valor) |
| `(sAMAccountName=prova*)` | Que el nom comenci per *prova* |
| `(userAccountControl:1.2.840.113556.1.4.803:=2)` | Comptes **desactivats** (bit 2 d'aquest atribut) |
| `(memberOf=CN=G_Suport,OU=GrupX,DC=grupX,DC=xxx,DC=yyy)` | Membres directes d'un grup |
| `(&(objectCategory=computer)(operatingSystem=Windows 11*))` | Equips amb Windows 11 |

A més del filtre, una cerca té una **base** (on comença: una UO) i un **abast** (només aquell nivell o tot el que hi ha a sota).

### Com es fa al PR2

#### 1. Amb PowerShell

```powershell
$base = "OU=Usuaris,OU=GrupX,DC=grupX,DC=xxx,DC=yyy"
Get-ADUser -LDAPFilter "(&(objectCategory=person)(objectClass=user))" -SearchBase $base | Format-Table Name, Enabled
Get-ADUser -LDAPFilter "(userAccountControl:1.2.840.113556.1.4.803:=2)" -SearchBase "OU=GrupX,DC=grupX,DC=xxx,DC=yyy"
Get-ADUser -LDAPFilter "(memberOf=CN=G_Suport,OU=GrupX,DC=grupX,DC=xxx,DC=yyy)" | Select-Object Name
Get-ADComputer -LDAPFilter "(operatingSystem=Windows 11*)" -Properties operatingSystem | Format-Table Name, operatingSystem
```

#### 2. Amb `dsquery` (cmd)

```cmd
dsquery * "OU=Usuaris,OU=GrupX,DC=grupX,DC=xxx,DC=yyy" -filter "(&(objectCategory=person)(objectClass=user))" -attr sAMAccountName whenCreated
dsquery user -disabled
```

#### 3. Una consulta desada a la consola

`dsa.msc` → **Consultes desades** → clic dret → *Nou → Consulta* → nom *Comptes desactivats GrupX* → *Arrel de la consulta*: la UO `GrupX` → *Defineix la consulta* → *Cerca personalitzada* → pestanya **Avançat** → enganxa el filtre dels desactivats. La consulta queda desada i s'actualitza sola.

### Com es comprova

- Com a mínim **tres filtres diferents** sobre objectes del teu domini (usuaris d'una UO, desactivats o d'un grup, i equips), amb la sortida.
- Per a cada filtre, una frase que digui **què demana** i si el resultat és el que esperaves.
- Captura de la consulta desada.

### Errors habituals

- Fer servir només `(objectClass=user)`: també surten els equips.
- Escriure l'operador al mig, com en matemàtiques (`(a)&(b)`): a LDAP va al davant, `(&(a)(b))`.
- Escriure malament el DN de la **base** (falta una UO o un `DC=`): surt l'error *Directory object not found*. Copia'l de `Get-ADOrganizationalUnit -Filter *`.
- Escriure malament un nom **dins del filtre** (l'atribut o el DN del grup): la cerca no troba res i **no dona cap error**. Prova sempre el filtre amb un cas que ja saps que ha de sortir.
- Enganxar la sortida sense dir què volies trobar.

---
[← Anterior: d.3](02-d3-delegacio-uo.md) · [Inici](README.md) · [Següent: i.1 →](04-i1-gpupdate-gpresult.md)
