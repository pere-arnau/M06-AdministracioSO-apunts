[M06](../../README.md) › **Projecte 2 (PR2)** › [RA6 · Integració de sistemes](README.md)

[← Anterior: d.1](03-d1-serveis-compartits.md) · [Inici](README.md) · [Següent: h.1 →](05-h1-documentacio.md)

# f.1 · Comprovar els serveis compartits des de clients Windows i Linux

> **Què has de saber:** Demostrar que cada servei compartit del PR2 funciona per als seus usuaris, des d'un client Windows i des d'un client Linux: correu amb Thunderbird, webmail i Jabber.

**Què demana la rúbrica:** *Comprova el funcionament de tots els serveis instal·lats.* (Al PR2: des de clients Windows i Linux: Thunderbird a tots dos, webmail i Jabber.)

### Què és

Un servei **engegat** no vol dir un servei que **funciona per a qui el fa servir**. La comprovació de la RA6 es fa des del **client**, i amb **sistemes diferents**: si el correu és en un Linux, cal demostrar que un Windows hi envia i en rep, i que un Linux també. És la interoperabilitat que dona nom a la RA.

### Com es fa al PR2

#### 1. Correu amb Thunderbird, a Windows i a Linux

Configura el mateix tipus de compte als dos sistemes (per exemple, `anna@grupX.lan` al PC de l'aula i `bernat@grupX.lan` a UDG):

| Camp | Valor *[FICTÍCIA]* |
|---|---|
| Servidor d'entrada | IMAP · `mail.grupX.lan` · 993 · SSL/TLS |
| Servidor de sortida | SMTP · `mail.grupX.lan` · 587 · STARTTLS |
| Autenticació | Contrasenya normal (viatja dins de la connexió xifrada) |
| Usuari | El compte del Zentyal |

Tria ***Configura manualment***: el Thunderbird no pot endevinar un servidor d'una xarxa privada. Rebre i enviar són **dues configuracions**: si reps correu i no en pots enviar, mira la de sortida.

**L'avís del certificat.** El certificat del Zentyal és **autosignat**: xifra la conversa, però ningú de fora no garanteix qui és el servidor. Al laboratori l'acceptes, perquè saps quin servidor és, i **ho escrius a la memòria**. Pot sortir dues vegades: en rebre i en enviar.

Prova: **Windows → Linux** i **Linux → Windows**, i un correu a un altre grup. A cada correu rebut, obre les **capçaleres completes** (*Més → Mostra l'origen*, o **Ctrl+U**). Les línies `Received:` són com els segells dels servidors per on ha passat:

```text
Received: from [10.50.X.10] (…)
        by mail.grupX.lan (Postfix) with ESMTPSA id 14A95F4321
        for <anna@grupX.lan>; Tue, 16 Mar 2027 10:15:39 +0100
```

- `from` és qui l'ha entregat: aquí, l'adreça d'UDG.
- `by … with ESMTPSA` és qui l'ha rebut i com: la **S** vol dir xifrat i la **A**, que l'usuari s'ha identificat.
- `for` és per a qui, i a quina hora.

#### 2. Webmail

Des d'un navegador a Windows i un altre a Linux: `https://mail.grupX.lan/SOGo` (passa per l'nginx de l'Orange). Entra amb un compte i comprova que hi ha els mateixos correus que al Thunderbird: és la **mateixa bústia** vista des de dos clients. Si llegeixes un missatge al webmail, al cap d'uns segons surt com a llegit al Thunderbird.

#### 3. Jabber (XMPP)

Instal·la un client XMPP a cada sistema (per exemple, Gajim, que n'hi ha per a Windows i Linux, o Pidgin). Compte `anna@grupX.lan`, servidor `mail.grupX.lan`, port 5222. Afegeix el company com a contacte i fes una conversa **Windows ↔ Linux**. Quan un dels dos tanca el client, l'altre ho ha de veure: la **presència** també es comparteix.

```bash
nc -zv mail.grupX.lan 5222          # abans de res, el port respon?
```

### Com es comprova

Una taula amb una fila per prova: **servei · client (sistema) · què s'ha fet · resultat esperat · resultat obtingut · evidència**. Com a mínim: correu en tots dos sentits entre Windows i Linux, webmail des dels dos, i Jabber entre els dos. Omple la columna *esperat* **abans** de provar:

| Servei | Client (sistema) | Què has fet | Esperat | Obtingut | Evidència |
|---|---|---|---|---|---|
| Correu | Thunderbird · Windows | anna → bernat | Arriba | … | Capçaleres |
| Correu | Thunderbird · Linux | bernat → anna | Arriba | … | Capçaleres |
| Webmail | Navegador · tots dos | Mirar la bústia | El mateix | … | Dues captures |
| Jabber | Gajim · tots dos | Un missatge en cada sentit | Arriba | … | Captura |

### Errors habituals

- Comprovar-ho tot des del mateix sistema operatiu.
- Comprovar el servei des del mateix servidor (`localhost`): no passa pel tallafocs ni pel DNS.
- Acceptar el certificat autosignat sense dir-ho a la memòria.


---
[← Anterior: d.1](03-d1-serveis-compartits.md) · [Inici](README.md) · [Següent: h.1 →](05-h1-documentacio.md)
