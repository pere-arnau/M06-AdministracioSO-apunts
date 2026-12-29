[M06](../../README.md) › **Projecte 2 (PR2)** › [RA6 · Integració de sistemes](README.md)

[← Anterior: Context](00-infraestructura.md) · [Inici](README.md) · [Següent: d.1 →](03-d1-serveis-compartits.md)

# c.1 · Connectivitat entre les zones del tallafocs i entre grups

> **Què has de saber:** Comprovar que els sistemes de les diferents zones de l'IPFire (Red, Green, Orange i Blue) i dels altres grups es veuen quan s'han de veure i no es veuen quan no toca, i resoldre i registrar les incidències (rutes, NAT, redirecció de ports, forats de la DMZ, ACL).

**Què demana la rúbrica:** *Comprova la interconnectivitat dels diferents nodes de la xarxa de la infraestructura informàtica de l'empresa. Resol els problemes de connectivitat apareguts en el desplegament i ús de la infraestructura.* (Al PR2: connectivitat entre sistemes diferents a les zones del tallafocs i entre grups, amb la resolució d'incidències.)

### Què és

Al PR1 vas fer una **matriu de connectivitat** dins d'una xarxa gairebé plana: tothom havia de veure tothom. Al PR2 la xarxa està **dividida en zones** i la pregunta canvia: no és *«es veuen tots?»*, sinó *«es veuen els que s'han de veure, i només aquests?»*. Una connexió que **no** passa també pot ser un resultat correcte.

L'IPFire té quatre zones, i cada una té una **política per defecte**:

| Des de ↓ / cap a → | Red | Green | Orange | Blue | IPFire |
|---|---|---|---|---|---|
| **Green** (LAN) | Sí | — | Sí | Sí | Sí |
| **Orange** (DMZ) | Sí | **No** (cal un *forat* o *pinhole*) | — | No | **No** (ni DNS ni DHCP) |
| **Blue** (Wi-Fi) | No (cal *Blue Access*) | No (cal un *forat*) | No (cal *Blue Access*) | — | No (cal *Blue Access*) |
| **Red** (fora) | — | No (cal redirecció de port) | No (cal redirecció de port) | No | No |

La idea és senzilla: **la zona de confiança (Green) pot anar a tot arreu; la resta només pot fer el que una regla li permeti**. La DMZ (Orange) té els servidors que es publiquen, i si un d'ells cau en mans d'un atacant, no ha de poder arribar a la LAN.

### Com es fa al PR2

#### 1. Fes la llista del que s'ha de veure

Abans de fer cap `ping`, escriu quines connexions **necessita** el projecte. Per exemple *[FICTÍCIA]*:

| Origen (sistema · zona) | Destinació (sistema · zona) | Servei / port | Ha de funcionar? | Per què |
|---|---|---|---|---|
| PC de l'aula (Windows · fora) | Zentyal (Ubuntu · Orange) | 443 a través de l'nginx | Sí | Webmail des de fora (redirecció de port) |
| UDG (Ubuntu Desktop · Green) | Zentyal (Orange) | 993, 587, 5222 | Sí | Thunderbird i Jabber des de la LAN |
| Zentyal (Orange) | UDG (Green) | qualsevol | **No** | La DMZ no ha d'entrar a la LAN |
| Mòbil (Blue) | WS (Green) | 445 | **No** | La Wi-Fi no entra a la LAN |
| PC del grup 2 (fora) | Zentyal del grup X (Orange) | 25 | Sí | Correu entre grups |

#### 2. Prova en tres nivells, des de cada sistema

La idea dels tres nivells (adreça, nom, port) ja la vas fer al PR1. Ara la fas **creuant zones** i **amb sistemes diferents** a cada costat:

```powershell
# Windows (PC de l'aula, WS)
Test-NetConnection 10.60.X.20 -Port 993          # port obert?
Resolve-DnsName mail.grupX.lan                   # el nom es resol?
tracert -d 10.50.X.30                            # per on passa?
```

```bash
# Linux (UDG, Zentyal)
nc -zv 10.60.X.20 5222                           # port obert?
dig +short mail.grupX.lan                        # el nom es resol?
tracepath -n 10.50.X.30                          # per on passa?
```

Una prova que **ha de fallar** també es fa i s'apunta: per exemple, des del Zentyal, `nc -zv -w3 10.50.X.10 22` ha de donar *timed out*.

#### 3. Quan no funciona: on mirar

| Símptoma | Causa probable al PR2 | On es resol |
|---|---|---|
| *Timed out* des de l'aula cap a una zona | Falta la **ruta** a l'aula o al pfSense, o la regla del pfSense | Rutes estàtiques (10.40–10.60 via 10.20.X.254) i regla WAN del pfSense |
| *Timed out* de Red cap a un servidor de l'Orange | Falta la **redirecció de port** (DNAT) a l'IPFire | *Firewall → Firewall Rules* amb *Destination NAT* |
| *Timed out* d'Orange cap a Green | És la política per defecte | Un **forat de la DMZ**: regla Orange → Green només per al port que cal |
| Des de l'Orange no es resolen noms | L'Orange no pot fer servir el DNS de l'IPFire | DNS propi a la DMZ (Zentyal) o regla cap al DNS |
| *Connection refused* | El paquet arriba, però el servei no escolta | El servei (`ss -tlnp`, `Get-NetTCPConnection -State Listen`) |
| Un grup no arriba a un altre | Ruta o **ACL** del router 1841 | Taula d'encaminament i ACL de l'MP de xarxes |

Per veure què descarta l'IPFire, mira *Logs → Firewall Logs*: cada línia diu la zona d'origen, la de destinació i el port. Si el paquet **hi surt**, ha arribat al tallafocs i li falta una regla. Si **no hi surt**, s'ha perdut abans: mira les rutes.

**Prova-ho a trossos**, i el primer que falla és el culpable:

1. **Des del mateix servidor:** escolta? (`sudo ss -tlnp`)
2. **Des d'una altra màquina de la mateixa zona:** hi arribo, sense passar pel tallafocs?
3. **Des de l'altra zona:** hi arribo, passant-hi?

**Quan obris un forat**, digues-ne les tres coses en veu alta: **un origen, una destinació i un port**. Després fes dues proves: la que fallava, que ja ha de passar, i una que ha de continuar tancada. La segona demostra que no has obert de més.

#### 4. El registre d'incidències

Cada problema, en una fila: **data, símptoma, prova que el demostra, causa, solució i prova que demostra que s'ha resolt**. És la part «resol els problemes» de la rúbrica: sense registre, només hi ha la meitat de la fila. Un exemple *[FICTÍCIA]*:

| Data | Símptoma | Prova | Causa | Solució | Prova que ja va |
|---|---|---|---|---|---|
| Setmana 6, 10:15 | Des de l'aula no s'obre el webmail | `Test-NetConnection` al 443: *False*. Al registre, paquet descartat a la RED | Falta la redirecció del 443 | 443 de la RED cap a `10.60.X.10` | *True*, i el 22 continua tancat |

Apunta-la **el mateix dia**: al cap d'un mes ningú no recorda la prova.

### Com es comprova

- La taula de connexions necessàries, amb les que **sí** i les que **no** han de funcionar.
- Les proves des de **com a mínim un Windows i un Linux** a cada costat, amb la sortida (captura o text).
- Almenys una prova negativa (la DMZ que no arriba a la LAN).
- El registre d'incidències amb un mínim de dues incidències reals resoltes.

### Errors habituals

- Fer `ping` a tot i prou: l'ICMP pot estar bloquejat i el servei funcionar (o al revés). Prova el **port**.
- Obrir *tot* de l'Orange al Green «perquè funcioni». El forat ha de ser **un port, des d'uns orígens concrets, cap a una destinació concreta**.
- Repetir la matriu del PR1 sense zones.
- Un registre d'incidències on totes diuen «ja funciona».


---
[← Anterior: Context](00-infraestructura.md) · [Inici](README.md) · [Següent: d.1 →](03-d1-serveis-compartits.md)
