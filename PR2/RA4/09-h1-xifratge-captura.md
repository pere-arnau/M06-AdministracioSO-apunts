[M06](../../README.md) › **Projecte 2 (PR2)** › [RA4 · Administració remota](README.md)

[← Anterior: g.1](08-g1-vnc-des-de-windows.md) · [Inici](README.md) · Següent →

# h.1 · Demostrar amb una captura la diferència entre una connexió xifrada i una que no ho és

> **Què has de saber:** Capturar el trànsit de l'SSH, de l'RDP i del VNC cap a UDG i ensenyar què es veu en cadascun: què va xifrat, què va en clar i què ho decideix.

**Què demana la rúbrica:** *Demostra amb una captura (tcpdump o Wireshark) la diferència entre una connexió remota xifrada (SSH o RDP) i una sense xifrar (VNC sense TLS).*

### Què és

Al PR1 vas **explicar** quins fluxos anaven xifrats. Al PR2 ho has de **demostrar**: si captures el trànsit d'una connexió, en una de xifrada només veus el començament de la negociació i després dades il·legibles; en una sense xifrar, hi pots llegir coses.

| Protocol | Què es veu a la captura |
|---|---|
| SSH (22) | La versió (`SSH-2.0-OpenSSH_…`) i la negociació de claus. Després, tot xifrat |
| RDP amb TLS (3389) | La salutació, on pot sortir el **nom d'usuari** (`mstshash=remot`), i la negociació TLS (*Client Hello*, *Server Hello*). Després, tot xifrat |
| VNC sense TLS (5900) | La versió (`RFB 003.008`), el tipus d'autenticació i, després, les **tecles** i el ratolí (*KeyEvent*, *PointerEvent*) i la imatge |

La contrasenya del VNC clàssic no viatja en clar (és un repte DES), però és **feble** i tota la resta sí que va en clar. Per això el VNC s'ha de fer passar per un **túnel SSH** o fer servir TLS.

### Com es fa al PR2

**Primer engega la captura i després connecta't.** Si et connectes abans, Wireshark no veu la salutació del VNC i no sap traduir les tecles. A UDG:

```bash
sudo tcpdump -i any -nn -w /tmp/remot.pcap 'port 22 or port 3389 or port 5900'
# ara, connecta't des de l'aula per SSH, RDP i VNC, i escriu un text inventat a cadascun
# Ctrl+C quan acabis
```

Obre `remot.pcap` amb **Wireshark** (a UDG o copiant-lo per `scp`):

- Filtre `ssh`: es veu el protocol i després *Encrypted packet*.
- Filtre `tls` o `tcp.port==3389`: *Client Hello*, *Server Hello* i després *Application Data*. El *Certificate* no hi surt si la connexió va amb TLS 1.3, perquè ja viatja xifrat: no és cap error.
- Filtre `vnc`: es veuen els missatges RFB. Amb `vnc.client_message_type == 4` queden només les tecles (*Key Event*): hi pots llegir, lletra per lletra, el que has escrit.

Sense Wireshark: `sudo tcpdump -i any -nn -A port 5900 | head -50` mostra `RFB 003.008` en clar.

#### La solució per al VNC: un túnel SSH

```powershell
ssh -L 5901:localhost:5900 usuari@10.30.X.254     # al Windows de l'aula
# i el client VNC es connecta a localhost:5901
```

Torna a capturar: ara el trànsit del VNC va **dins** de l'SSH (port 22) i ja no es veu. El 5900 encara surt, però només de `127.0.0.1` a `127.0.0.1`: és dins d'UDG, i no ha passat per cap cable.

### Com es comprova

- Tres captures de Wireshark (SSH, RDP i VNC), cadascuna amb una frase que digui què s'hi veu.
- La captura del VNC per túnel SSH, que demostra la solució.
- Una conclusió: quines connexions del PR2 van xifrades i com.

### Errors habituals

- Capturar a la interfície equivocada (a UDG, `-i any` evita el problema).
- Engegar la captura quan el VNC ja està connectat: no surten les tecles.
- Ensenyar la captura sense explicar-la.
- Deixar al document una captura amb contrasenyes o dades reals.


---
[← Anterior: g.1](08-g1-vnc-des-de-windows.md) · [Inici](README.md) · Següent →
