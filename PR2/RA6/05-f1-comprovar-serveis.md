[M06](../../README.md) › **Projecte 2 (PR2)** › [RA6 · Integració de sistemes](README.md)

[← Anterior: e.1](04-e1-lun-iscsi.md) · [Inici](README.md) · [Següent: h.1 →](06-h1-documentacio.md)

# f.1 · Comprovar els serveis compartits des de clients Windows i Linux

> **Què has de saber:** Demostrar que cada servei compartit del PR2 funciona per als seus usuaris, des d'un client Windows i des d'un client Linux: correu amb Thunderbird, webmail, Jabber i els discos iSCSI als nodes.

**Què demana la rúbrica:** *Comprova el funcionament de tots els serveis instal·lats.* (Proposta PR2: des de clients Windows i Linux: Thunderbird a tots dos, webmail, Jabber i discos iSCSI als nodes.)

### Què és

Un servei **engegat** no vol dir un servei que **funciona per a qui el fa servir**. La comprovació de la RA6 es fa des del **client**, i amb **sistemes diferents**: si el correu és en un Linux, cal demostrar que un Windows hi envia i en rep, i que un Linux també. És la interoperabilitat que dona nom a la RA.

### Com es fa al PR2

#### 1. Correu amb Thunderbird, a Windows i a Linux

Configura el mateix tipus de compte als dos sistemes (per exemple, `anna@grupX.lan` al PC de l'aula i `bernat@grupX.lan` a UDG):

| Camp | Valor *[FICTÍCIA]* |
|---|---|
| Servidor d'entrada | IMAP · `mail.grupX.lan` · 993 · SSL/TLS |
| Servidor de sortida | SMTP · `mail.grupX.lan` · 587 · STARTTLS |
| Usuari | El compte del Zentyal |

Prova: **Windows → Linux** i **Linux → Windows**, i un correu a un altre grup. A cada correu rebut, obre les **capçaleres completes** (*Visualitza → Capçaleres → Totes*): les línies `Received:` diuen per quins servidors ha passat.

#### 2. Webmail

Des d'un navegador a Windows i un altre a Linux: `https://mail.grupX.lan/SOGo` (passa per l'nginx de l'Orange). Entra amb un compte i comprova que hi ha els mateixos correus que al Thunderbird: és la **mateixa bústia** vista des de dos clients.

#### 3. Jabber (XMPP)

Instal·la un client XMPP a cada sistema (per exemple, Gajim, que n'hi ha per a Windows i Linux, o Pidgin). Compte `anna@grupX.lan`, servidor `mail.grupX.lan`, port 5222. Afegeix el company com a contacte i fes una conversa **Windows ↔ Linux**.

```bash
nc -zv mail.grupX.lan 5222          # abans de res, el port respon?
```

#### 4. Discos iSCSI als nodes

A cada node Hyper-V:

```powershell
Get-IscsiSession | Select-Object TargetNodeAddress, IsConnected, IsPersistent
Get-Disk | Where-Object BusType -eq iSCSI | Format-Table Number, Size, OperationalStatus
```

Prova de funcionament real: a N1, crea un fitxer al disc de dades. Si el clúster ja hi és, mou el disc a N2 (*Failover Cluster Manager* → *Discos* → *Mou*) i comprova que el fitxer hi és.

Des d'un Linux (UDG) pots demostrar que el target respon **sense connectar-hi** el disc (si el connectes i l'escrius, el corromps):

```bash
sudo apt install -y open-iscsi
sudo iscsiadm -m discovery -t sendtargets -p 10.50.X.30
```

Si l'IQN de UDG no és a la llista d'iniciadors, el target no li deixarà fer login: és la prova negativa que la restricció funciona.

### Com es comprova

Una taula amb una fila per prova: **servei · client (sistema) · què s'ha fet · resultat esperat · resultat obtingut · evidència**. Com a mínim: correu en tots dos sentits entre Windows i Linux, webmail des dels dos, Jabber entre els dos, i els discos a tots dos nodes.

### Errors habituals

- Comprovar-ho tot des del mateix sistema operatiu.
- Comprovar el servei des del mateix servidor (`localhost`): no passa pel tallafocs ni pel DNS.
- Acceptar el certificat autosignat sense dir-ho a la memòria.
- Connectar el disc iSCSI des d'un tercer equip «per provar»: es pot fer malbé el disc del clúster.


---
[← Anterior: e.1](04-e1-lun-iscsi.md) · [Inici](README.md) · [Següent: h.1 →](06-h1-documentacio.md)
