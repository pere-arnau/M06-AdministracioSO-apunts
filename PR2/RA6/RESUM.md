[M06](../../README.md) › **Projecte 2 (PR2)** › [RA6 · Integració de sistemes](README.md)

# Resum · PR2 · RA6 · Integració de sistemes

[Inici](README.md)

Aquest resum recull el que has de saber i fer a la RA6 del PR2. Tens la teoria a la pàgina de [teoria](01-teoria-integracio-pr2.md) i el detall de cada apartat a la [wiki](README.md).

## La idea en un paràgraf

La xarxa del PR2 està dividida en **zones** (Red, Green, Orange, Blue). La zona de confiança (Green) pot anar a tot arreu; la resta, només on una regla ho permet. Hi ha serveis que comparteixen recursos entre sistemes diferents: el **Zentyal** (Linux, a l'Orange) comparteix bústies (IMAP, SMTP, webmail) i converses (Jabber) amb clients **Windows i Linux**, i el **TrueNAS** del grup (Green) comparteix dos **discos iSCSI** amb els nodes Hyper-V (Windows Server, a l'Orange) a través d'un **forat de la DMZ**. Cal comprovar el camí, el servei i que funciona des dels dos sistemes, i documentar-ho.

## Apartats, què fer i com comprovar-ho

| Apartat | Què has de fer | Comprovació principal |
|---|---|---|
| c.1 | Llista de connexions necessàries entre zones i grups, proves (també negatives) i registre d'incidències | `Test-NetConnection -Port` · `nc -zv` · registres de l'IPFire |
| d.1 | Inventari dels serveis compartits: servidor, clients, port i utilitat | `ss -tlnp` · `Get-NetTCPConnection -State Listen` |
| e.1 | LUN iSCSI de 5 GB (testimoni) i 40 GB (dades) al TrueNAS, només per als dos nodes | `Get-IscsiSession` · `Get-Disk` als dos nodes |
| f.1 | Correu, webmail, Jabber i discos iSCSI provats des de Windows i des de Linux | Taula de proves amb evidències |
| h.1 | Una fitxa per servei i l'esquema de qui comparteix què | Coherència amb les proves de l'f.1 |

## Ports que cal conèixer

| Servei | Port |
|---|---|
| SMTP · *submission* | 25 · 587 |
| IMAP xifrat | 993 |
| Webmail (HTTPS) | 443 |
| XMPP (Jabber) | 5222 |
| iSCSI | 3260 |
| NFS | 2049 |

## Els cinc errors més habituals

1. Fer `ping` en lloc de provar el **port** del servei.
2. Obrir **tota** l'Orange cap a la Green en lloc d'un forat d'un sol port.
3. Deixar el target iSCSI obert a **qualsevol** iniciador, o formatar el disc des dels **dos** nodes.
4. Comprovar-ho tot des del **mateix sistema operatiu** o des del mateix servidor.
5. Documentar com s'instal·la, però no com està configurat ni com es comprova.
