[M06](../../README.md) › **Projecte 2 (PR2)** › [RA1 · Servei de directori](README.md)

# Resum · PR2 · RA1 · Administració del servei de directori

[Inici](README.md)

Aquest resum recull el que has de saber i fer a la RA1 del PR2. Tens la teoria a la pàgina de [teoria](01-teoria-directori-pr2.md) i el detall de cada apartat a la [wiki](README.md).

## La idea en un paràgraf

El domini ja el saps muntar (PR1). Al PR2 l'administres com en una empresa: crees una **estructura d'UO** pròpia, **delegues** la gestió dels comptes d'una UO a un grup de tècnics (`G_Suport`) sense fer-los administradors, **cerques** objectes amb **filtres LDAP**, **comproves** que les GPO arriben on han d'arribar amb `gpupdate` i `gpresult`, i **documentes** tot el que és nou a partir de les dades del servidor.

## Conceptes clau

| Concepte | En una frase |
|---|---|
| Delegar | Donar a un **grup** permisos per fer una feina concreta sobre **una UO**, sense fer-lo administrador del domini |
| Privilegi mínim | Cadascú té només els permisos que necessita per a la seva feina |
| Llista de permisos | Cada objecte de l'AD diu **qui** pot fer **què** i sobre **quins objectes**. Els permisos d'una UO s'**hereten** cap avall |
| Filtre LDAP | La condició de la cerca: va entre parèntesis i amb l'operador **al davant** |
| Base i abast | On comença la cerca (una UO) i fins on arriba (només aquell nivell o tot el que hi ha a sota) |
| DN | El nom complet d'un objecte: `OU=Usuaris,OU=GrupX,DC=grupX,DC=xxx,DC=yyy` |
| GPO | Paquet de configuracions enllaçat a un lloc, un domini o una UO. Té una part d'**equip** i una d'**usuari** |
| GPO filtrada | Una GPO que **no** s'ha aplicat. `gpresult` diu el motiu |

## Com s'apliquen les GPO

- **Quan:** la part d'equip, en engegar; la part d'usuari, en iniciar la sessió. Després, totes dues cada 90 minuts (± 30). Per no esperar, `gpupdate /force`.
- **En quin ordre:** local → lloc → domini → UO (de la més gran a la més petita). Si dues GPO toquen el mateix paràmetre, guanya **l'última**, la que és més a prop de l'objecte.
- **A qui:** només als usuaris o equips que són **dins** de la UO. Un equip al contenidor `Computers` no rep cap GPO enllaçada a una UO.

## Apartats, què fer i com comprovar-ho

| Apartat | Què has de fer | Comprovació principal |
|---|---|---|
| d.3 | Delegar la UO `Usuaris` a `G_Suport` (crear usuaris i restablir contrasenyes) | `dsacls` · `tecnic1` crea un usuari a la UO i rep *Accés denegat* fora |
| f.1 | Tres filtres LDAP: usuaris d'una UO, desactivats o d'un grup, i equips | `Get-ADUser -LDAPFilter` · `dsquery` · consulta desada |
| i.1 | Forçar les GPO i comprovar-les a un usuari i a un equip | `gpupdate /force` · `gpresult /r` comentat · *Resultats de directiva de grup* |
| j.1 | Documentar UO, grups, delegació i GPO | Esquema + taules + `Get-GPOReport` |

## Com es fa, pas a pas

**d.3 · Delegar.** (1) Crea la UO `Usuaris`, el grup `G_Suport` i l'usuari `tecnic1`, membre del grup. (2) A `dsa.msc`, clic dret a la UO → *Delega el control…* → `G_Suport` → tasques de crear i gestionar comptes i de restablir contrasenyes. (3) Mira els permisos amb `dsacls`. (4) Entra com a `tecnic1` i fes les **dues proves**: dins de la UO pot, fora no.

**f.1 · Cercar.** (1) Escriu en una frase què vols trobar. (2) Tria la base (una UO) i escriu el filtre. (3) Executa'l amb PowerShell o `dsquery` i comenta si el resultat és el que esperaves. (4) Desa una consulta a `dsa.msc` → *Consultes desades*.

**i.1 · Comprovar GPO.** Al client calen **dues finestres** de `cmd`:

| Finestra | Ordres | Què ensenya |
|---|---|---|
| Normal, amb l'usuari de prova | `gpupdate /force` i `gpresult /r /scope user` | La part d'**usuari** |
| D'administrador | `gpresult /r /scope computer` i `gpresult /user DOMINI\usuari /h C:\informe-gpo.html` | La part d'**equip** i l'informe web |

Al DC, `gpupdate /force` i `gpresult /r`. Després, a `gpmc.msc` → *Resultats de directiva de grup*, fes l'informe d'un usuari i d'un equip. **Comenta** quin DC ha respost, quan s'han aplicat, quines GPO han arribat i quines s'han filtrat i per què.

**j.1 · Documentar.** Treu les dades del servidor (ordres de sota), no de memòria. El document té quatre parts: esquema de les UO, taula de grups, taula de delegacions i taula de GPO.

## Filtres LDAP que has de conèixer

| Filtre | Troba |
|---|---|
| `(&(objectCategory=person)(objectClass=user))` | Usuaris |
| `(userAccountControl:1.2.840.113556.1.4.803:=2)` | Comptes desactivats |
| `(memberOf=CN=G_Suport,…)` | Membres d'un grup |
| `(&(objectCategory=computer)(operatingSystem=Windows 11*))` | Equips amb Windows 11 |

## Operadors LDAP

| Operador | Vol dir | Exemple |
|---|---|---|
| `=` · `*` | Igual a · té qualsevol valor | `(department=Suport)` · `(mail=*)` |
| `&` | I: es compleixen totes | `(&(a)(b))` |
| `\|` | O: se'n compleix una | `(\|(a)(b))` |
| `!` | No | `(!(mail=*))` |

## Ordres que cal conèixer

| Per a… | Ordre |
|---|---|
| Veure la delegació | `dsacls "OU=Usuaris,OU=GrupX,DC=grupX,DC=xxx,DC=yyy"` |
| Obrir la consola com el tècnic | `runas /user:GRUPX\tecnic1 "mmc dsa.msc"` |
| Cercar | `Get-ADUser -LDAPFilter "…" -SearchBase "OU=…"` · `Get-ADComputer -LDAPFilter "…"` · `dsquery user -disabled` |
| Llistar les UO i copiar-ne el DN | `Get-ADOrganizationalUnit -Filter *` |
| Llistar les GPO | `Get-GPO -All` · `Get-GPInheritance -Target "OU=…"` |
| Informe d'una GPO | `Get-GPOReport -Name "GPO-Usuaris" -ReportType Html -Path C:\doc\GPO-Usuaris.html` |

## Errors que més es repeteixen

- Delegar a un usuari i no a un grup, o fer el tècnic administrador del domini.
- No fer la prova negativa de la delegació.
- Operadors LDAP al mig (`(a)&(b)`) en lloc de al davant (`(&(a)(b))`).
- Enganxar la sortida de `gpresult` sense comentar-la.
- Copiar la documentació del PR1.

## Si no funciona

| Què veus | Què has de mirar |
|---|---|
| *Directory object not found* | El DN de la **base** està mal escrit: falta una UO o un `DC=` |
| La cerca no troba res i no dona cap error | Un nom mal escrit **dins del filtre**. Prova'l amb un cas que ja saps que ha de sortir |
| En buscar usuaris surten equips | Falta `(objectCategory=person)` |
| `gpresult` no ensenya la part d'equip | La finestra no és d'administrador |
| `gpresult` diu que l'usuari no té dades (*RSOP data*) | La finestra és d'un altre compte: fes servir la normal o afegeix `/user DOMINI\usuari` |
| La GPO no arriba | El bloc de *filtrades* de `gpresult /r`, i si l'usuari o l'equip és a la UO |

## Abans de lliurar

- **d.3:** l'assistent amb el grup i les tasques, `dsacls` i les dues proves amb `tecnic1`, amb el missatge d'error.
- **f.1:** tres filtres **diferents** amb la sortida i una frase cadascun, i la consulta desada.
- **i.1:** sortides del client (usuari i equip) i del DC, comentades, i l'informe de la consola per a un usuari i per a un equip.
- **j.1:** esquema i taules. Cada GPO i cada delegació diu **on**, **què** i **com s'ha comprovat**.
