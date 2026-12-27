[M06](../../README.md) › **Projecte 2 (PR2)** › [RA4 · Administració remota](README.md)

# Resum · PR2 · RA4 · Administració remota

[Inici](README.md)

Aquest resum recull en poques pàgines el que has de saber i fer a la RA4 del PR2. Tens la teoria a la pàgina de [teoria](01-teoria-acces-remot.md) i el detall de cada apartat a la [wiki](README.md).

## La idea en un paràgraf

L'Ubuntu Desktop de la zona **Green** de l'IPFire (`UDG`) s'ha d'administrar des de l'ordinador de l'aula. Entre els dos hi ha **dos tallafocs** (pfSense i IPFire), i tots dos han de deixar passar cada servei: **SSH** (22), **RDP** (3389) i **VNC** (5900). A UDG instal·les el servidor SSH, actives la **compartició d'escriptori** (la mateixa sessió, per VNC) i instal·les **xrdp** (una sessió nova, per RDP). Entres per SSH amb **contrasenya** i amb **clau protegida amb frase de pas**, crees **administradors nominals** i demostres amb una **captura** que l'SSH i l'RDP van xifrats i el VNC no.

## Conceptes clau

| Concepte | En una frase |
|---|---|
| Redirecció de port (DNAT) | Et connectes a l'adreça del **tallafocs** i ell reenvia el port a la màquina interna |
| Encaminament + regla | Et connectes a l'adreça de la **màquina final**: cal una ruta i que el tallafocs ho permeti |
| Compartir l'escriptori | Veus **la mateixa sessió** que hi ha a la pantalla. Serveix per donar suport |
| Sessió nova (xrdp) | Un escriptori **només per a tu**, encara que no hi hagi ningú davant |
| Clau privada · pública | La privada es queda al client; la pública va a `~/.ssh/authorized_keys` del servidor |
| Frase de pas | Xifra la clau privada al disc: qui robi el fitxer no la pot fer servir |
| Agent | Recorda la frase de pas durant la sessió: Pageant (PuTTY) o `ssh-agent` (OpenSSH) |
| Compte nominal | El d'una persona (`anna.garcia`): el registre diu **qui** ha fet cada canvi |
| Túnel SSH | Fa passar un altre servei per dins de l'SSH, que el xifra |

## El camí de la connexió

```
PC de l'aula (10.20.X.Y) → pfSense (WAN 10.20.X.254) → IPFire (RED 10.30.X.254) → UDG (10.50.X.10)
```

- El **pfSense** deixa passar els ports 22, 3389 i 5900 cap a l'IPFire (regla a la WAN).
- L'**IPFire** els redirigeix cap a UDG. Per això el client es connecta a **10.30.X.254**, no a 10.50.X.10.
- L'SSH del mateix IPFire és al port **222** i la seva web al **444**.

## Apartats, què fer i com comprovar-ho

| Apartat | Què has de fer | Comprovació principal |
|---|---|---|
| a.2 | SSH amb contrasenya des del Windows de l'aula a UDG, a través del pfSense i l'IPFire | `ssh usuari@10.30.X.254` · `hostname` a UDG · la connexió arriba des de l'IPFire (`ss -tnp`) |
| a.3 | SSH amb clau: PuTTYgen (`.ppk`) o `ssh-keygen`, amb frase de pas | La connexió demana la frase de pas de la clau, no la contrasenya |
| c.1 | Activar la compartició d'escriptori integrada (VNC 5900) | Configuració · `grdctl status` · `ss -tlnp` |
| d.1 | Instal·lar xrdp (RDP 3389) | `systemctl status xrdp` · `ss -tlnp` |
| e.1 | Connectar des de l'aula a UDG amb `mstsc` (xrdp) i gestionar la sessió | Escriptori remot obert · `who` · desconnectar i reconnectar |
| f.2 | Administradors nominals a UDG (`sudo`), al pfSense (`admins`) i accés per clau nominal a l'IPFire | Entrada remota amb el compte nou · registre |
| g.1 | Des de Windows, client VNC a l'escriptori compartit | Client connectat i la mateixa imatge a la consola del Proxmox |
| h.1 | Captura de SSH, RDP i VNC; túnel SSH per al VNC | Wireshark: *Encrypted packet*, TLS, *Key event* |

## Com es fa, pas a pas

**a.2 · SSH amb contrasenya.** (1) `sudo apt install openssh-server` a UDG. (2) Obre el camí als **dos** tallafocs. (3) Des de Windows, `ssh usuari@10.30.X.254`. (4) Demostra on ets amb `hostname; ip -br a`.

**a.3 · SSH amb clau.**

| | PuTTY | OpenSSH de Windows |
|---|---|---|
| Generar la clau | PuTTYgen, tipus Ed25519, amb *passphrase* | `ssh-keygen -t ed25519` |
| Clau privada | `.ppk` | `id_ed25519` |
| Clau pública a UDG | Enganxa la línia `ssh-ed25519 AAAA…` a `authorized_keys` | `type …\id_ed25519.pub \| ssh …` (Windows no té `ssh-copy-id`) |

Permisos a UDG: `700` a `~/.ssh` i `600` a `authorized_keys`. Quan la clau funcioni, pots posar `PasswordAuthentication no`, però prova-la abans en **una altra finestra** sense tancar la que tens oberta.

**c.1 i g.1 · Escriptori compartit (VNC).** Activa la compartició, el **control remot** i una contrasenya a *Configuració*. A la 24.04, el VNC s'activa amb `grdctl vnc enable`, amb l'usuari de la sessió i **sense `sudo`**. Des de Windows, client VNC a `10.30.X.254:5900`.

**d.1 i e.1 · Sessió nova (RDP).** `sudo apt install xrdp`, `sudo adduser xrdp ssl-cert` i el fitxer `~/.xsessionrc`. Des de Windows, `mstsc` a `10.30.X.254`. **Desconnectar** deixa la sessió oberta; **tancar la sessió** l'acaba.

**f.2 · Administradors nominals.**

| Sistema | Com es fa |
|---|---|
| UDG | `sudo adduser anna.garcia` i `sudo usermod -aG sudo anna.garcia` |
| pfSense | *System → User Manager*, grup `admins` |
| IPFire | No té gestió d'usuaris: una **clau SSH per persona**, amb el nom al comentari, i documentar la limitació |

**h.1 · Captura.** `sudo tcpdump -i any -nn -w /tmp/remot.pcap 'port 22 or port 3389 or port 5900'` a UDG, i Wireshark amb els filtres `ssh`, `tls` i `vnc`.

## Què va xifrat

| Connexió | Què es pot llegir a la captura |
|---|---|
| SSH | La versió del protocol; després, tot xifrat |
| RDP (TLS) | La negociació i el certificat; després, tot xifrat |
| VNC clàssic | Les **tecles**, el ratolí i la imatge. La contrasenya no va en clar, però és feble |

La solució per al VNC: `ssh -L 5901:localhost:5900 usuari@10.30.X.254` i el client VNC a `localhost:5901`.

## Ports i eines

| Servei | Port | Servidor a UDG | Client a Windows |
|---|---|---|---|
| SSH | 22 | `openssh-server` | `ssh`, PuTTY |
| RDP | 3389 | xrdp | `mstsc` |
| VNC | 5900 | gnome-remote-desktop (vino a la 20.04) | TigerVNC, RealVNC, TightVNC |

## Errors que més es repeteixen

- Obrir el port en un tallafocs i oblidar l'altre (*timed out*).
- El pfSense bloqueja les xarxes privades a la WAN: cal desmarcar-ho.
- xrdp amb el mateix usuari que té la sessió oberta a la pantalla (pantalla negra).
- RDP de gnome-remote-desktop i xrdp alhora al 3389.
- Clau SSH sense frase de pas, o la `.ppk` enganxada a `authorized_keys`.
- Un sol compte «admin2» per a tot el grup: no és nominal.

## Si no funciona

| Què veus | Què vol dir i on has de mirar |
|---|---|
| *Connection timed out* | Un tallafocs **descarta** el paquet, o falta la ruta. Prova el camí **per trams** |
| *Connection refused* | El paquet **arriba**, però no hi ha cap servei al port: `ss -tlnp` a UDG |
| *Permission denied* | Hi arribes, però falla l'usuari, la contrasenya o la clau |
| *Server refused our key* | Permisos de `~/.ssh` massa oberts, o la clau partida en diverses línies |
| Pantalla negra amb xrdp | El mateix usuari té la sessió oberta a la pantalla de UDG |
| Pantalla negra amb VNC | La pantalla de UDG està bloquejada |
| xrdp no arrenca | El 3389 està ocupat: `grdctl rdp disable` |

## Abans de lliurar

- **a.2 i a.3:** la connexió des del **Windows físic de l'aula**, `hostname` a UDG i, amb clau, la petició de la **frase de pas**.
- **c.1 i g.1:** la configuració, el port 5900 i el client VNC al costat de la consola del Proxmox amb la mateixa imatge.
- **d.1 i e.1:** xrdp al 3389, `who` i una desconnexió que recupera la mateixa sessió.
- **f.2:** taula de sistemes i comptes, i una entrada **en remot** amb cada compte nou.
- **h.1:** tres captures explicades, la del VNC pel túnel i una conclusió. Sense contrasenyes ni la clau privada a la vista.
