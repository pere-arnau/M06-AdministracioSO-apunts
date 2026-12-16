[M06](../../README.md) › **Projecte 1 (PR1)** › [RA1 · Servei de directori](README.md)

# Resum · PR1 · RA1 · Administració del servei de directori

[Inici](README.md)

Aquest resum recull en poques pàgines el que has de saber i fer a la RA1. Tens la teoria completa a la pàgina de [teoria](00-teoria.md) i el detall de cada apartat a la [wiki](README.md).

## La idea en un paràgraf

Un **servei de directori** guarda en un sol lloc tots els usuaris, equips i grups d'una xarxa. Així, cada usuari es crea **una sola vegada** i pot entrar a **qualsevol equip**. Al PR1 converteixes **WS1** en el **controlador de domini** de **GrupX.xxx.yyy**, hi crees l'estructura de l'empresa, hi uneixes un client Windows (**WC1**) i un de Linux (**UD1**) i demostres que els usuaris del domini poden entrar a tots dos.

## Conceptes clau

| Concepte | En una frase |
|---|---|
| Servei de directori | Base de dades centralitzada i en forma d'arbre amb els usuaris, equips i grups de la xarxa. |
| LDAP | El protocol per consultar el directori (port 389; xifrat, 636). |
| DC, OU, CN | Parts del nom d'un objecte: domini, unitat organitzativa i nom de l'objecte. |
| DN | El nom complet i únic d'un objecte: `CN=Anna,OU=Vendes,DC=empresa,DC=cat`. |
| Domini · arbre · bosc | Domini: usuaris i equips amb les mateixes normes. Arbre: dominis d'un mateix nom. Bosc: el nivell més alt. |
| Controlador de domini | El servidor on s'instal·la l'Active Directory: guarda la base de dades i comprova les contrasenyes. |
| Esquema | Les regles de quins objectes hi ha i quina informació guarden. No s'amplia al PR1. |
| UO | Contenidor per ordenar objectes i aplicar-hi GPO. |
| Grup | Conjunt d'usuaris que rep permisos. |
| AGDLP | Usuaris → grup global → grup local de domini → permís. |
| GPO | Normes que el domini aplica sols als equips i usuaris; també pot instal·lar programes MSI. |
| DNS i registres SRV | Els equips troben el DC preguntant al DNS. Sense DNS no hi ha Active Directory. |
| Delegació i reenviador | US1 passa el subdomini a WS1; WS1 passa a US1 el que no sap resoldre. |
| Kerberos | Inici de sessió amb tiquets (port 88). L'hora no pot variar més de 5 minuts. |
| realmd i SSSD | Les eines per unir un Linux al domini. |
| RDP i NLA | Escriptori remot (port 3389); NLA demana identificar-se abans. Màxim dues sessions d'administració. |

## Ports que has de conèixer

| 53 | 88 | 389 | 445 | 636 | 3389 |
|---|---|---|---|---|---|
| DNS | Kerberos | LDAP | Carpetes compartides (SMB) | LDAPS | Escriptori remot |

## Apartats, què fer i com comprovar-ho

| Apartat | Què has de fer | Com es comprova |
|---|---|---|
| a.1 | Inventari dels objectes del domini | `Get-ADUser`, `Get-ADGroup`, `Get-ADComputer`, `Get-GPO` |
| b.1 | UO, un usuari per membre, 2 grups (AGDLP) i 1 GPO vinculada | `Get-ADGroupMember`, `gpresult /r` |
| c.1 | Instal·lar l'Active Directory i promoure WS1 | `Get-ADDomainController`, `dcdiag` |
| d.1 | Taula amb la configuració del DC, explicada | `Get-ADDomain`, `Get-ADForest`, `netdom query fsmo` |
| d.2 | Instal·lar un programa MSI amb una GPO | `gpresult /r` i el programa instal·lat |
| e.1 | Delegació a US1 i reenviador a WS1 | `Resolve-DnsName -Type SRV` i `dig` des de 2 màquines |
| e.3 | 2 sessions d'Escriptori remot alhora, amb comptes diferents | `qwinsta` |
| f.1 | 3 cerques: administradors, grups de l'empresa i equips | `Get-ADGroupMember`, `Get-ADGroup`, `Get-ADComputer` |
| g.1 | Entrar amb un usuari del domini a WS1 (remot) i a WC1 | `whoami`, `%LOGONSERVER%`, `klist` |
| g.2 | Entrar amb un usuari del domini a UD1 | `id usuari@domini` i la carpeta a `/home` |
| h.1 | Unir WC1 i comprovar-ho des de WS1 i des de WC1 | `Get-ADComputer WC1`, `Test-ComputerSecureChannel` |
| h.2 | Unir UD1 i comprovar-ho des de WS1 i des d'UD1 | `Get-ADComputer UD1`, `realm list` |
| i.1 | `dcdiag` comentat, canvi de nom del DC, nom alternatiu i taula de consoles | `dcdiag /v`, `netdom`, `nslookup`, `where` |
| j.1 | Visió de conjunt del domini | Xarxa, UO, AGDLP, GPO, DNS, proves i bibliografia |

## Cinc errors habituals

1. Els clients tenen un DNS que no és WS1 i no troben el domini.
2. L'hora està desfasada més de 5 minuts i Kerberos falla.
3. Les captures no diuen de quina màquina són ni què demostren.
4. Tot es prova només des de WS1.
5. Hi ha contrasenyes visibles a la memòria.

## Abans d'una acció de risc

Fes una **instantània** de la màquina abans de promoure el DC, de canviar-li el nom o d'esborrar objectes. Si tornes un equip a una instantània antiga i perd la relació de confiança amb el domini, torna'l a unir.
