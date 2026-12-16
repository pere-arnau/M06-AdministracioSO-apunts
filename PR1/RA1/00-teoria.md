[M06](../../README.md) › **Projecte 1 (PR1)** › [RA1 · Servei de directori](README.md)

← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)

# Teoria · El servei de directori explicat de manera senzilla

> **Què has de saber:** Què és un directori, LDAP, Active Directory, el DNS, Kerberos, els objectes del domini i els clients.

Aquesta pàgina és la **teoria general** de la RA1. No parla encara del projecte: explica els conceptes que després faràs servir a cada apartat. És el mateix que la presentació de classe.

### 1. Per què necessitem un directori?

Imagina una empresa amb **50 ordinadors** i **50 treballadors**. Si cada ordinador té els seus propis usuaris, cal crear cada usuari a cada equip: **50 × 50 = 2.500 comptes**. I si algú canvia la contrasenya o deixa l'empresa, cal anar equip per equip. **No és escalable.**

La solució és un **servei de directori**: una **base de dades centralitzada** que guarda tots els usuaris, equips i grups de la xarxa. L'usuari es crea **una sola vegada** i pot iniciar sessió a **qualsevol equip**.

Un directori és diferent d'una base de dades normal:

- És **jeràrquic**: s'organitza en forma d'**arbre**, com les carpetes d'un disc.
- Està **optimitzat per a la lectura**: es consulta molt (cada inici de sessió) i es modifica poc.
- Pot ser **distribuït**: la informació es copia entre diversos servidors perquè el servei no s'aturi.

Exemples: **Active Directory** (Microsoft, el que farem servir), **OpenLDAP** (lliure) i **Samba** (un Linux fent de controlador de domini).

### 2. LDAP i els noms del directori

Per consultar el directori s'utilitza el protocol **LDAP**, pel **port 389**. La versió xifrada, **LDAPS**, fa servir el **636**.

Les dades formen un arbre. A dalt hi ha el **domini**; a sota, les **unitats organitzatives** (com carpetes) i, dins seu, els **objectes**:

```mermaid
flowchart TD
    D["empresa.cat"] --> V["OU=Vendes"]
    D --> E["OU=Equips"]
    V --> A["CN=Anna"]
    V --> J["CN=Joan"]
    E --> P["CN=PC01"]
```

Cada element té un nom del tipus **atribut = valor**:

| Sigla | Significat | Exemple |
|---|---|---|
| DC | *Domain Component*: cada part del nom del domini | `DC=empresa,DC=cat` |
| OU | *Organizational Unit*: unitat organitzativa | `OU=Vendes` |
| CN | *Common Name*: el nom de l'objecte | `CN=Anna Serra` |

El **DN** (*Distinguished Name*) és el nom complet i únic d'un objecte, des de l'objecte fins a l'arrel: `CN=Anna Serra,OU=Vendes,DC=empresa,DC=cat`. Compte: aquí **DC** vol dir *Domain Component*, no controlador de domini.

Per buscar s'utilitzen **filtres** entre parèntesis: `(objectClass=user)` troba tots els usuaris i `(cn=Anna*)` els que comencen per Anna. Els operadors són **&** (i), **|** (o) i **!** (no).

### 3. Active Directory

- **Domini**: usuaris i equips que comparteixen la mateixa base de dades i les mateixes normes. Té un nom DNS, per exemple `empresa.cat`.
- **Arbre**: dominis que pengen d'un mateix nom (`vendes.empresa.cat`).
- **Bosc**: un o més arbres. És el nivell més alt.
- **Controlador de domini (DC)**: el servidor on s'instal·la l'Active Directory. Guarda la base de dades (`NTDS.dit`), comprova les contrasenyes i aplica les normes.
- **Esquema**: les regles que diuen quins tipus d'objecte hi ha (`user`, `group`, `computer`) i quina informació guarden. És com el formulari de cada objecte.

**Sense DNS no hi ha Active Directory.** Els equips troben el DC preguntant al DNS per uns registres especials, els **SRV**. Per això els clients han de tenir el **DC com a servidor DNS**.

Per iniciar sessió, l'Active Directory fa servir **Kerberos** (port 88): quan l'usuari s'identifica, rep un **tiquet** que li obre els serveis del domini sense tornar a escriure la contrasenya. Els tiquets porten l'hora: si el rellotge del client i el del servidor es diferencien en **més de 5 minuts**, l'inici de sessió falla.

Per crear un domini: **preparar** el servidor (nom, IP fixa, DNS) → **instal·lar el rol** AD DS → **promoure'l** a controlador de domini → **reiniciar i comprovar** amb `dcdiag`.

### 4. Objectes del domini

| Objecte | Què és |
|---|---|
| Usuari | El compte d'una persona per iniciar sessió a qualsevol equip del domini |
| Grup | Un conjunt d'usuaris. Els permisos es donen al grup, no a cada usuari |
| Equip | El compte de cada ordinador unit al domini |
| Unitat organitzativa (UO) | Un contenidor per ordenar objectes, aplicar-hi directives i delegar-ne l'administració |

Tipus de grups: **global** (agrupa persones), **local de domini** (rep permisos sobre un recurs) i **universal** (per a diversos dominis). La bona pràctica és **AGDLP**: usuaris → grup **global** → grup **local de domini** → **permís**.

Una **directiva de grup (GPO)** és un conjunt de normes que el domini aplica sol als equips i usuaris: un fons d'escriptori, prohibir el tauler de control o **instal·lar un programa**. S'aplica en aquest ordre: **local → lloc → domini → UO**. Si dues normes xoquen, guanya l'última.

### 5. Clients i eines

- **Client Windows**: DNS apuntant al DC, *Sistema → Canviar el nom → Domini*, credencials d'un administrador i reiniciar.
- **Client Linux**: DNS i hora correctes, paquets **realmd** i **SSSD**, `realm join nom.del.domini`.
- **Eines**: *Usuaris i equips d'AD* (`dsa.msc`), *Administració de directives* (`gpmc.msc`), *DNS* (`dnsmgmt.msc`), PowerShell (`Get-ADUser`...) i `dcdiag`.

La pàgina següent explica com es fa tot això a la **xarxa del PR1**.

---
← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)
