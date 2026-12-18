[M06](../../README.md) › **Projecte 2 (PR2)** › [RA1 · Servei de directori](README.md)

# Resum · PR2 · RA1 · Administració del servei de directori

[Inici](README.md)

Aquest resum recull el que has de saber i fer a la RA1 del PR2. Tens la teoria a la pàgina de [teoria](01-teoria-directori-pr2.md) i el detall de cada apartat a la [wiki](README.md).

## La idea en un paràgraf

El domini ja el saps muntar (PR1). Al PR2 l'administres com en una empresa: crees una **estructura d'UO** pròpia, **delegues** la gestió dels comptes d'una UO a un grup de tècnics (`G_Suport`) sense fer-los administradors, **cerques** objectes amb **filtres LDAP**, **comproves** que les GPO arriben on han d'arribar amb `gpupdate` i `gpresult`, i **documentes** tot el que és nou a partir de les dades del servidor.

## Apartats, què fer i com comprovar-ho

| Apartat | Què has de fer | Comprovació principal |
|---|---|---|
| d.3 | Delegar la UO `Usuaris` a `G_Suport` (crear usuaris i restablir contrasenyes) | `dsacls` · `tecnic1` crea un usuari a la UO i rep *Accés denegat* fora |
| f.1 | Tres filtres LDAP: usuaris d'una UO, desactivats o d'un grup, i equips | `Get-ADUser -LDAPFilter` · `dsquery` · consulta desada |
| i.1 | Forçar les GPO i comprovar-les a un usuari i a un equip | `gpupdate /force` · `gpresult /r` comentat · *Resultats de directiva de grup* |
| j.1 | Documentar UO, grups, delegació i GPO | Esquema + taules + `Get-GPOReport` |

## Filtres LDAP que has de conèixer

| Filtre | Troba |
|---|---|
| `(&(objectCategory=person)(objectClass=user))` | Usuaris |
| `(userAccountControl:1.2.840.113556.1.4.803:=2)` | Comptes desactivats |
| `(memberOf=CN=G_Suport,…)` | Membres d'un grup |
| `(&(objectCategory=computer)(operatingSystem=Windows 11*))` | Equips amb Windows 11 |

## Errors que més es repeteixen

- Delegar a un usuari i no a un grup, o fer el tècnic administrador del domini.
- No fer la prova negativa de la delegació.
- Operadors LDAP al mig (`(a)&(b)`) en lloc de al davant (`(&(a)(b))`).
- Enganxar la sortida de `gpresult` sense comentar-la.
- Copiar la documentació del PR1.
