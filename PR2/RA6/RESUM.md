[M06](../../README.md) › **Projecte 2 (PR2)** › [RA6 · Integració de sistemes](README.md)

# Resum · PR2 · RA6 · Integració de sistemes

[Inici](README.md)

Aquest resum recull el que has de saber i fer a la RA6 del PR2. Tens la teoria a la pàgina de [teoria](01-teoria-integracio-pr2.md) i el detall de cada apartat a la [wiki](README.md).

## La idea en un paràgraf

La xarxa del PR2 està dividida en **zones** (Red, Green, Orange, Blue). La zona de confiança (Green) pot anar a tot arreu; la resta, només on una regla ho permet. Hi ha serveis que comparteixen recursos entre sistemes diferents: el **Zentyal** (Linux, a l'Orange) comparteix bústies (IMAP, SMTP, webmail) i converses (Jabber) amb clients **Windows i Linux**. Quan una zona de menys confiança necessita un servei d'una altra, cal un **forat** d'un sol port. Cal comprovar el camí, el servei i que funciona des dels dos sistemes, i documentar-ho.

## Conceptes clau

| Concepte | En una frase |
|---|---|
| Zona | Part de la xarxa amb un nivell de confiança. El tallafocs decideix què passa d'una a l'altra |
| DMZ (Orange) | La zona dels servidors que es publiquen. Si un cau en mans d'un atacant, no ha de poder entrar a la LAN |
| Forat (*pinhole*) | Regla que obre **un port**, des d'**uns orígens** i cap a **una destinació** |
| Redirecció de port (DNAT) | El camí per arribar des de fora (Red) a un servidor intern |
| Prova negativa | Comprovar que el que **no** ha de passar no passa. També és un resultat correcte |
| IMAP i no POP3 | Amb IMAP la bústia es queda al servidor i es veu igual des de tots els clients |
| Servidor intermediari invers | L'nginx de l'Orange: rep el web (443) i el passa al servidor que toca |
| Estàndard obert | SMTP, IMAP i XMPP funcionen igual amb clients de qualsevol sistema |
| Interoperabilitat | Sistemes diferents que fan servir el mateix servei amb el mateix resultat |

## Qui pot anar on (política per defecte de l'IPFire)

| Zona | Què hi va | Cap a on pot anar |
|---|---|---|
| **Green** (LAN) | Equips i servidors interns, UDG | A tot arreu |
| **Orange** (DMZ) | Zentyal, nginx | Només a fora (Red). Cap a la Green, cal un forat |
| **Blue** (Wi-Fi) | Dispositius sense fil | Enlloc, sense *Blue Access*. Cap a la Green, cal un forat |
| **Red** (fora) | L'aula i la xarxa del pfSense | Enlloc, sense redirecció de port |

L'Orange tampoc no pot fer servir el DNS ni el DHCP de l'IPFire.

## Apartats, què fer i com comprovar-ho

| Apartat | Què has de fer | Comprovació principal |
|---|---|---|
| c.1 | Llista de connexions necessàries entre zones i grups, proves (també negatives) i registre d'incidències | `Test-NetConnection -Port` · `nc -zv` · registres de l'IPFire |
| d.1 | Inventari dels serveis compartits: servidor, clients, port i utilitat | `ss -tlnp` · `Get-NetTCPConnection -State Listen` |
| f.1 | Correu, webmail i Jabber provats des de Windows i des de Linux | Taula de proves amb evidències |
| h.1 | Una fitxa per servei i l'esquema de qui comparteix què | Coherència amb les proves de l'f.1 |

## Com es fa, pas a pas

**c.1 · Connectivitat.**

1. Escriu **abans** la llista de connexions: origen, destinació, port, si ha de funcionar i per què.
2. Prova cada una en tres nivells: el **camí** (`tracert -d`, `tracepath -n`), el **nom** (`Resolve-DnsName`, `dig`) i el **port** (`Test-NetConnection -Port`, `nc -zv`).
3. Fes-ho des d'un Windows i des d'un Linux, i inclou-hi les proves que **han de fallar**.
4. Apunta cada problema al registre d'incidències: data, símptoma, prova, causa, solució i prova que ja funciona.

**d.1 · Inventari.** Per a cada servei: servidor (sistema i zona), clients, protocol i port, què comparteix i la utilitat en **una frase**.

| Servei | Servidor | Què comparteix |
|---|---|---|
| Correu i webmail (SOGo) | Zentyal, a l'Orange. El webmail passa per l'nginx | Les bústies |
| Jabber | Zentyal, a l'Orange | Converses i presència |
| NFS de les còpies | TrueNAS del professorat | Una carpeta |
| Impressió | CUPS i Windows Server | Impressores (detall a la [RA5](../RA5/README.md)) |

**f.1 · Proves des del client.**

| Servei | Prova |
|---|---|
| Correu | Thunderbird, *Configura manualment*: IMAP 993 (SSL/TLS) i SMTP 587 (STARTTLS). Windows → Linux, Linux → Windows i un altre grup. Capçaleres amb **Ctrl+U** |
| Webmail | `https://mail.grupX.lan/SOGo` des dels dos sistemes: hi ha els mateixos correus |
| Jabber | Una conversa entre un Windows i un Linux (per exemple, amb Gajim) |

**h.1 · Fitxa per servei.** Servidor, recurs, clients, protocol i port, **regles del tallafocs**, com es connecta, com es comprova, i riscos i millores.

## Ports que cal conèixer

| Servei | Port |
|---|---|
| SMTP · *submission* | 25 · 587 |
| IMAP xifrat | 993 |
| Webmail (HTTPS) | 443 |
| XMPP (Jabber) | 5222 |
| NFS | 2049 |

## Els cinc errors més habituals

1. Fer `ping` en lloc de provar el **port** del servei.
2. Obrir **tota** l'Orange cap a la Green en lloc d'un forat d'un sol port.
3. Configurar el client de correu amb **POP3** en lloc d'IMAP: la bústia deixa d'estar compartida entre els dispositius.
4. Comprovar-ho tot des del **mateix sistema operatiu** o des del mateix servidor.
5. Documentar com s'instal·la, però no com està configurat ni com es comprova.

## Si no funciona

| Què veus | Què has de mirar |
|---|---|
| *Timed out* des de l'aula | La ruta i la regla WAN del pfSense |
| *Timed out* de Red cap a l'Orange | Falta la redirecció de port a l'IPFire |
| *Timed out* d'Orange cap a Green | És la política per defecte: si cal, un forat d'un sol port |
| *Connection refused* | El paquet arriba, però el servei no escolta: `ss -tlnp` |
| Des de l'Orange no es resolen noms | L'Orange no pot fer servir el DNS de l'IPFire: cal un DNS propi o una regla |
| Un grup no arriba a un altre | La ruta o l'ACL del router |
| Reps correu i no en pots enviar | El servidor de sortida: 587, STARTTLS i usuari |

Per veure què descarta l'IPFire: *Logs → Firewall Logs*.

## Abans de lliurar

- **c.1:** la llista de connexions amb les que **sí** i les que **no**, proves des de Windows i Linux, almenys una de negativa i **dues incidències** reals resoltes.
- **d.1:** la taula completa i una prova que cada servei existeix.
- **f.1:** una fila per prova: servei, client, què s'ha fet, resultat esperat, resultat obtingut i evidència.
- **h.1:** una fitxa per servei i l'esquema, sense contrasenyes, coherents amb l'f.1.
