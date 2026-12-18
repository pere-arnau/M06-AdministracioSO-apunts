[M06](../../README.md) › **Projecte 2 (PR2)** › [RA1 · Servei de directori](README.md)

← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)

# Teoria · El directori al PR2: què hi ha de nou

> **Què has de saber:** Com es delega l'administració d'una part del directori, com s'escriu una cerca LDAP, com s'aplica i es comprova una directiva de grup (GPO) i com es documenta el directori, sense repetir el que ja vas fer al PR1.

La teoria general del servei de directori (què és l'AD, dominis, controladors, objectes, UO, grups i GPO) ja la vas treballar al **PR1**: la tens a la [teoria de la RA1 del PR1](../../PR1/RA1/00-teoria.md). Aquesta pàgina només explica el que és **nou** al PR2.

### 1. Recordatori: com s'aplica una GPO

Una **GPO** és un paquet de configuracions que s'enllaça a un **lloc**, un **domini** o una **UO**. S'aplica a tots els usuaris o equips que hi ha a dins.

| Part de la GPO | S'aplica… | Quan |
|---|---|---|
| **Configuració de l'equip** | A l'equip, sigui qui sigui l'usuari | En engegar l'equip i cada 90 minuts (± 30) |
| **Configuració de l'usuari** | A l'usuari, sigui on sigui que iniciï sessió | En iniciar la sessió i cada 90 minuts (± 30) |

Si hi ha diverses GPO, s'apliquen en aquest ordre: **local → lloc → domini → UO** (de la UO més gran a la més petita). Si dues GPO toquen el mateix paràmetre, guanya **l'última que s'aplica**, la que és més a prop de l'objecte.

### 2. Comprovar les GPO: `gpupdate` i `gpresult`

| Ordre o eina | Què fa |
|---|---|
| `gpupdate /force` | Torna a aplicar ara mateix totes les GPO, sense esperar els 90 minuts |
| `gpresult /r` | Resum: quines GPO s'han aplicat a l'equip i a l'usuari, i quines s'han filtrat i per què |
| `gpresult /h informe.html` | El mateix, en un informe web detallat |
| `gpresult /scope computer /v` | Només la part de l'equip, amb tot el detall |
| **Resultats de directiva de grup** (consola `gpmc.msc`) | Des del DC, l'informe de qualsevol usuari en qualsevol equip del domini |
| **RSoP** (`rsop.msc`) | Conjunt resultant de directives, en una consola gràfica |

### 3. Permisos dins del directori i delegació

Cada objecte de l'AD (una UO, un usuari, un grup) té una **llista de permisos**, igual que una carpeta NTFS. Cada entrada diu **qui** (un usuari o un grup), **què** pot fer (llegir, crear objectes fills, canviar la contrasenya…) i **a quins objectes** s'aplica (l'objecte, els fills, només els usuaris de dins…). Els permisos d'una UO s'**hereten** cap avall.

**Delegar** és donar a un grup permisos sobre una UO perquè hi pugui fer **una feina concreta**, sense fer-lo administrador del domini. És el **principi de privilegi mínim**: cadascú té només el que necessita.

| Opció | Què pot fer el personal de suport | Risc |
|---|---|---|
| Fer-lo *Admins. del domini* | **Tot**: servidors, GPO, altres administradors | Molt alt |
| **Delegar** la UO `Usuaris` | Crear i gestionar usuaris **només** d'aquella UO | Limitat |

L'**Assistent de delegació de control** de la consola posa els permisos per tu a partir d'una llista de tasques habituals. Per veure què ha fet: pestanya **Seguretat** avançada de la UO, o l'ordre `dsacls`.

### 4. Cercar amb filtres LDAP

L'AD es consulta amb el protocol **LDAP** (port 389). Una cerca té tres parts: la **base** (on comença, una UO), l'**abast** (només aquell nivell o tot el que hi ha a sota) i el **filtre** (quins objectes vull).

Un filtre LDAP va **entre parèntesis** i porta l'operador **al davant**:

| Operador | Exemple | Vol dir |
|---|---|---|
| `=` | `(department=Suport)` | Igual a |
| `*` | `(mail=*)` | Té qualsevol valor |
| `&` | `(&(a)(b))` | I: es compleixen totes dues |
| `\|` | `(\|(a)(b))` | O: se'n compleix una |
| `!` | `(!(a))` | No |

Hi ha atributs que guarden diverses opcions en un sol número. Per exemple, `userAccountControl` té el bit **2** per als comptes **desactivats**. Per mirar un bit es fa servir una regla especial: `(userAccountControl:1.2.840.113556.1.4.803:=2)`.

Els filtres es fan servir a PowerShell (`-LDAPFilter`), a `dsquery`, a les **consultes desades** de la consola i a qualsevol aplicació que s'autentiqui contra l'AD.

### 5. Documentar el directori

Una documentació útil es fa **a partir del servidor**, no de memòria: ordres que llisten les UO, els grups, les GPO i les delegacions, i els informes de les GPO (`Get-GPOReport`). Ha de permetre que **un altre tècnic** entengui l'estructura i la pugui refer: on és cada cosa, per què hi és i com s'ha comprovat.

### Per saber-ne més

- Microsoft Learn: *gpupdate*, *gpresult*, *Group Policy Results*.
- Microsoft Learn: *Delegating administration by using OU objects*, *dsacls*, *LDAP search filter syntax*, *Get-ADObject*.
