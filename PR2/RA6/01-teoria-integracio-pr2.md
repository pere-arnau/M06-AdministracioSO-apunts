[M06](../../README.md) › **Projecte 2 (PR2)** › [RA6 · Integració de sistemes](README.md)

← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)

# Teoria · Integrar sistemes en una xarxa dividida en zones

> **Què has de saber:** Per què una xarxa d'empresa es divideix en zones i què vol dir per als serveis compartits, quins serveis de xarxa comparteixen recursos a més de les carpetes (correu, missatgeria, webmail), què és compartir un disc per blocs amb iSCSI i per què el fa servir un clúster, i com es comprova que tot funciona des de sistemes diferents.

Aquesta pàgina és la **teoria nova** de la RA6 al PR2. La teoria bàsica (escenaris heterogenis, SMB i NFS, permisos, usuaris comuns) és a la [teoria de la RA6 del PR1](../../PR1/RA6/01-teoria-integracio.md). Repassa-la si no la recordes: aquí no es repeteix.

### 1. Per què es divideix la xarxa en zones

Al PR1 gairebé totes les màquines eren a la mateixa xarxa: si una queia en mans d'un atacant, podia arribar a totes les altres. Les empreses separen la xarxa en **zones** segons el **nivell de confiança**, i un tallafocs decideix què pot passar d'una a l'altra.

L'IPFire fa servir quatre colors:

| Zona | Què hi va | Confiança |
|---|---|---|
| **Green** (LAN) | Els equips i servidors interns: el controlador de domini, l'Ubuntu Desktop, el TrueNAS del grup | Alta |
| **Orange** (DMZ) | Els servidors que es publiquen: correu (Zentyal), web, el clúster amb l'Apache | Mitjana: són accessibles des de fora |
| **Blue** (Wi-Fi) | Els dispositius sense fil | Baixa |
| **Red** (WAN) | Tot el que és fora: per a l'IPFire, la xarxa del pfSense i l'aula | Cap |

La regla general: **de més confiança a menys, es pot; de menys a més, no**, si no hi ha una regla que ho permeti. Per això, quan un servidor de l'Orange necessita alguna cosa del Green (per exemple, un disc iSCSI), cal obrir un **forat** (*pinhole*): **un port**, des d'**uns orígens**, cap a **una destinació**. Ni més ni menys.

**Què vol dir per a la integració.** Compartir un recurs ja no és només configurar el servidor i el client: cal que el **camí** existeixi (rutes), que el tallafocs el deixi passar (regles, redirecció de ports) i que el nom es resolgui (DNS) des de la zona del client. Molts problemes de la RA6 del PR2 no són del servei, sinó del camí.

### 2. Compartir és més que carpetes: els serveis de comunicació

Al PR1 vas compartir **fitxers** (SMB, NFS). Al PR2 hi ha serveis que comparteixen altres recursos:

| Servei | Protocol i port | Què comparteix |
|---|---|---|
| Enviar correu | SMTP: 25 (entre servidors), 587 (*submission*, des dels clients) | El transport dels missatges |
| Llegir correu | IMAP: 143, o **993** xifrat | La **bústia**, que es queda al servidor |
| Webmail | HTTPS 443 | La mateixa bústia, des del navegador |
| Missatgeria | XMPP (Jabber): **5222** clients, 5269 entre servidors | Converses i presència (connectat, absent) |

**IMAP i no POP3.** Amb IMAP els correus es queden al servidor i es veuen igual des del Thunderbird de Windows, el de Linux i el webmail. Amb POP3 es descarregarien a un sol equip. Per això IMAP és el que fa que la bústia sigui un recurs **compartit** entre dispositius.

**Protocols estàndard, clients de qualsevol sistema.** SMTP, IMAP i XMPP són estàndards oberts: el servidor (Zentyal, un Linux) no sap ni li importa si el client és Windows, Linux o un mòbil. Aquesta és la clau de la interoperabilitat.

**Un servidor tot en un.** El Zentyal és una distribució basada en Ubuntu Server que configura des d'una web diversos serveis: DNS, correu (Postfix i Dovecot), webmail (SOGo), missatgeria (Jabber), tallafocs i antivirus. Per a la RA6 no importa com s'instal·la (això és d'un altre mòdul), sinó **quins recursos comparteix i amb qui**.

**El servidor intermediari invers (*reverse proxy*).** L'nginx de l'Orange rep les peticions web (80 i 443) i les passa al servidor que toca (el webmail del Zentyal, la web del clúster). Així només hi ha **una porta** web publicada, amb un certificat, i els servidors de darrere no queden exposats directament.

### 3. Compartir un disc: iSCSI

**Fitxers o blocs.** Hi ha dues maneres de compartir espai de disc:

| | Compartir fitxers (NAS) | Compartir blocs (SAN) |
|---|---|---|
| Protocols | SMB, NFS | **iSCSI**, Fibre Channel |
| Què veu el client | Una carpeta de xarxa | **Un disc** sense format |
| Qui gestiona el sistema de fitxers | El servidor | **El client** |
| Diversos clients alhora | Sí, el servidor ho coordina | Només amb un sistema de fitxers de clúster |
| Ús típic | Documents, còpies | Discos de màquines virtuals, bases de dades, clústers |

**Com funciona iSCSI.** El **target** (servidor) publica un o més discos, anomenats **LUN**. L'**iniciador** (client) es connecta al **portal** del target (adreça IP i port **3260**) i a partir d'aquí el sistema operatiu veu un disc nou, com si fos un disc SATA connectat a la placa. Cada target i cada iniciador té un nom únic, l'**IQN** (*iSCSI Qualified Name*), per exemple `iqn.1991-05.com.microsoft:n1.grupx.lan`.

**Seguretat.** El target ha de dir **quins iniciadors** s'hi poden connectar (per IQN o per IP) i, si pot ser, demanar una contrasenya amb **CHAP**. A les empreses, l'iSCSI va per una **xarxa separada**, perquè el trànsit no va xifrat.

**Per què el fa servir un clúster.** Un **clúster de commutació per error** són dos o més servidors (nodes) que poden executar els mateixos serveis. Si un node cau, un altre continua. Perquè una màquina virtual pugui passar d'un node a l'altre, el seu disc ha de ser en un lloc que vegin **tots** els nodes: un disc iSCSI compartit. El clúster també necessita un **testimoni** (*witness*): un disc petit que fa de vot de desempat quan els nodes es perden de vista, perquè no passi que tots dos es creguin els amos i escriguin alhora (*split brain*).

### 4. Comprovar des del client i des de sistemes diferents

La comprovació d'un servei compartit es fa en tres passos, des de **fora** del servidor:

1. **El camí:** el client arriba al port del servidor (`Test-NetConnection`, `nc -zv`).
2. **El servei:** el client fa servir el servei de veritat (envia un correu, xateja, veu el disc).
3. **La interoperabilitat:** ho fa des d'un **Windows** i des d'un **Linux**, i el resultat és el mateix.

I una prova **negativa**: el que no s'ha de poder fer no es pot fer (la DMZ no entra a la LAN; un equip no autoritzat no es connecta al disc iSCSI).

### Per saber-ne més

- IPFire: *Default policy* i *DMZ pinholes* (documentació oficial).
- TrueNAS 25.10: *Adding iSCSI Block Shares*.
- Microsoft Learn: mòduls `iSCSI` i `IscsiTarget` de PowerShell, *Failover Clustering*.
- Zentyal 8.1: guies de correu, SOGo i Jabber.

---
← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)
