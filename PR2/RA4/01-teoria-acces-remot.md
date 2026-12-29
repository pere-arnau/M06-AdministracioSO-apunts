[M06](../../README.md) › **Projecte 2 (PR2)** › [RA4 · Administració remota](README.md)

← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)

# Teoria · Accés remot a través de tallafocs i escriptoris remots a Linux

> **Què has de saber:** Com arriba una connexió remota a una màquina que és darrere de dos tallafocs, quines maneres hi ha de veure l'escriptori d'un Linux a distància (VNC i RDP, sessió compartida o sessió nova), com es fan servir les claus SSH des de Windows i com es demostra si una connexió va xifrada.

Aquesta pàgina és la **teoria nova** de la RA4 al PR2. La teoria bàsica (per què s'administra a distància, SSH, claus, RDP, VNC, ports i comptes) és a la [teoria de la RA4 del PR1](../../PR1/RA4/01-teoria-acces-remot.md). Repassa-la si no la recordes: aquí no es repeteix.

### 1. Una connexió que travessa dos tallafocs

Al PR1, les màquines que administraves eren a la mateixa xarxa que tu, o a una xarxa a la qual arribaves directament. Al PR2, l'Ubuntu Desktop que has d'administrar és a la **zona Green de l'IPFire**, que és darrere del **pfSense**:

```
PC de l'aula → pfSense (tallafocs 1) → IPFire (tallafocs 2) → Ubuntu Desktop (zona Green)
```

Un tallafocs **bloqueja per defecte** tot el que entra des de fora. Perquè una connexió remota arribi, **cada tallafocs del camí** l'ha de deixar passar. Hi ha dues maneres de fer-ho:

| | Encaminament + regla | Redirecció de port (*port forwarding*, DNAT) |
|---|---|---|
| A quina adreça et connectes | A la de la màquina final (10.50.X.10) | A la del tallafocs (10.30.X.254) |
| Què fa el tallafocs | Deixa passar el paquet tal com és | Canvia l'adreça de destinació i el reenvia a la màquina interna |
| Què cal | Que el client tingui **ruta** cap a la xarxa interna | Només la regla de redirecció |
| La màquina final veu… | L'adreça real del client | L'adreça del tallafocs (si també fa NAT d'origen) |

L'enunciat del PR2 demana **NAT + port forwarding** a l'IPFire. És el que fan les empreses per publicar un servei intern: el client només coneix l'adreça del tallafocs, i la xarxa interna queda amagada.

**Consell per diagnosticar:** prova el camí **per trams**. Primer, que arribes al primer tallafocs. Després, des del primer, que arribes al segon. I així fins a la màquina final. Una connexió que es queda penjada (*timed out*) vol dir que algun tallafocs **descarta** el paquet. Un *connection refused* vol dir que el paquet **ha arribat** però al port no hi escolta ningú.

### 2. Veure l'escriptori d'un Linux a distància

A Windows, l'escriptori remot és sempre RDP. A Linux hi ha més opcions, i convé distingir dues preguntes.

**Quin protocol?**

| | VNC (RFB) | RDP |
|---|---|---|
| Port | 5900 | 3389 |
| Com funciona | Envia **imatges** de la pantalla | Envia **ordres de dibuix** i imatges comprimides |
| Xifratge | El VNC clàssic **no xifra** (només la contrasenya, amb un mètode feble) | Xifrat amb **TLS** |
| Clients a Windows | Cal instal·lar-ne un (TigerVNC, RealVNC, TightVNC) | Ja el porta (`mstsc`) |

**Quina sessió?**

- **Compartir l'escriptori:** veus **la mateixa sessió** que hi ha oberta a la pantalla. Serveix per donar suport a l'usuari que hi ha davant. A Ubuntu ho fa l'eina integrada: **vino** fins a la 20.04 (VNC) i **gnome-remote-desktop** a partir de la 22.04 (RDP; a la 22.04 també pot fer VNC, a la 24.04 ja no).
- **Sessió nova:** el servidor crea una sessió gràfica **només per a tu**, encara que no hi hagi ningú davant de la màquina. A Ubuntu ho fa **xrdp** (o, a la 24.04, l'*inici de sessió remot* de gnome-remote-desktop).

Dos serveis no poden escoltar al mateix port. Si l'eina integrada fa servir RDP al 3389, el xrdp no hi pot escoltar. Al PR2 es reparteixen: **xrdp al 3389**, la **compartició integrada per RDP al 3390** (a la 24.04) i el **VNC al 5900**.

### 3. Claus SSH des de Windows

La idea és la del PR1: la **clau privada** es queda al client i la **pública** va a `~/.ssh/authorized_keys` del servidor. El que canvia a Windows són les eines:

| | PuTTY | OpenSSH de Windows |
|---|---|---|
| Generar la clau | **PuTTYgen** | `ssh-keygen -t ed25519` |
| Format de la clau privada | `.ppk` (propi de PuTTY) | `id_ed25519` (el mateix que Linux) |
| On es configura | *Connection → SSH → Auth → Credentials* | `~\.ssh\` o `ssh -i` |
| Agent (no repetir la frase de pas) | **Pageant** | Servei `ssh-agent` |

La **frase de pas** xifra la clau privada al disc. És una segona protecció: qui robi el fitxer no el pot fer servir sense la frase. Quan les claus funcionen, es pot **prohibir l'entrada amb contrasenya** (`PasswordAuthentication no`): així ja no serveix provar contrasenyes a l'atzar.

### 4. Comptes nominals per administrar

Un **compte nominal** és el d'una persona concreta (`anna.garcia`), no un de genèric (`admin`). Si cada administrador té el seu, els registres diuen **qui** ha fet cada cosa, i quan algú marxa n'hi ha prou de desactivar el seu compte. A Linux, el permís d'administrador es dona amb el grup **`sudo`**. Als tallafocs, cada producte té la seva gestió d'usuaris: el pfSense en té, l'IPFire no (només `admin` i `root`).

### 5. Demostrar el xifratge amb una captura

Una **captura de trànsit** desa els paquets que passen per una interfície. Amb `tcpdump` es fan les captures i amb **Wireshark** s'analitzen, perquè reconeix els protocols:

```bash
sudo tcpdump -i any -nn -w captura.pcap port 5900
```

En una connexió **xifrada** només es pot llegir la negociació inicial (la versió del protocol i, a l'RDP, de vegades el nom d'usuari). En una **sense xifrar** es veuen les dades: al VNC, cada **tecla** que es prem. La solució habitual per al VNC és un **túnel SSH** (`ssh -L`, que ja vas fer servir al PR1): el VNC viatja dins de l'SSH i queda xifrat.

### Per saber-ne més

- Ubuntu Desktop: *Share your desktop* i *Remote desktop* (ajuda de GNOME); `man grdctl`; `man x11vnc`.
- xrdp: documentació del projecte (github.com/neutrinolabs/xrdp).
- PuTTY: manual de PuTTYgen i Pageant.
- IPFire: *Firewall Rules* i *Port forwarding* (wiki.ipfire.org). pfSense: *Firewall Rules* i *Interfaces* (docs.netgate.com).
- Wireshark: *Display filters* per a `ssh`, `tls` i `vnc`.

---
← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)
