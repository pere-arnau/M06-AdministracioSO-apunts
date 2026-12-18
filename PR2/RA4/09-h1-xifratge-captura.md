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
| RDP amb TLS (3389) | La negociació TLS (*Client Hello*, certificat). Després, tot xifrat |
| VNC sense TLS (5900) | La versió (`RFB 003.008`), el tipus d'autenticació i, després, les **tecles** i el ratolí (*KeyEvent*, *PointerEvent*) i la imatge |

La contrasenya del VNC clàssic no viatja en clar (és un repte DES), però és **feble** i tota la resta sí que va en clar. Per això el VNC s'ha de fer passar per un **túnel SSH** o fer servir TLS.

### Com es fa al PR2

A UDG, mentre et connectes des de l'aula amb cada protocol:

```bash
sudo tcpdump -i any -nn -w /tmp/remot.pcap 'port 22 or port 3389 or port 5900'
# Ctrl+C quan acabis
```

Obre `remot.pcap` amb **Wireshark** (a UDG o copiant-lo per `scp`):

- Filtre `ssh`: es veu el protocol i després *Encrypted packet*.
- Filtre `tls` o `tcp.port==3389`: *Client Hello*, *Certificate* i després *Application Data*.
- Filtre `vnc`: es veuen els missatges RFB. A *Key event* hi ha cada tecla que has premut (per exemple, el que has escrit al terminal remot).

Sense Wireshark: `sudo tcpdump -i any -nn -A port 5900 | head -50` mostra `RFB 003.008` en clar.

#### La solució per al VNC: un túnel SSH

```powershell
ssh -L 5901:localhost:5900 usuari@10.30.X.254     # al Windows de l'aula
# i el client VNC es connecta a localhost:5901
```

Torna a capturar: ara el trànsit del VNC va **dins** de l'SSH (port 22) i ja no es veu.

### Com es comprova

- Tres captures de Wireshark (SSH, RDP i VNC), cadascuna amb una frase que digui què s'hi veu.
- La captura del VNC per túnel SSH, que demostra la solució.
- Una conclusió: quines connexions del PR2 van xifrades i com.

### Errors habituals

- Capturar a la interfície equivocada (a UDG, `-i any` evita el problema).
- Ensenyar la captura sense explicar-la.
- Deixar al document una captura amb contrasenyes o dades reals.


---
[← Anterior: g.1](08-g1-vnc-des-de-windows.md) · [Inici](README.md) · Següent →
