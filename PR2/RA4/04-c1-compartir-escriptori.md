[M06](../../README.md) › **Projecte 2 (PR2)** › [RA4 · Administració remota](README.md)

[← Anterior: a.3](03-a3-ssh-amb-clau.md) · [Inici](README.md) · [Següent: d.1 →](05-d1-xrdp.md)

# c.1 · Activar la compartició d'escriptori integrada de l'Ubuntu Desktop

> **Què has de saber:** Activar l'eina d'escriptori remot que ja porta Ubuntu Desktop perquè algú vegi i faci servir la sessió oberta a UDG, amb contrasenya, i saber quin protocol i quin port fa servir.

**Què demana la rúbrica:** *Activació de la compartició d'escriptori integrada a Ubuntu Desktop (zona Green de l'IPFire).*

### Què és

Ubuntu Desktop porta una eina pròpia per **compartir l'escriptori que està obert**: qui s'hi connecta veu el mateix que hi ha a la pantalla de UDG i pot fer servir el ratolí i el teclat. És útil per donar suport a un usuari («ensenya'm què et passa»).

L'eina ha canviat amb les versions:

| Versió d'Ubuntu | Eina | Protocol per defecte |
|---|---|---|
| 20.04 i anteriors | **vino** | VNC (port 5900) |
| 22.04 | **gnome-remote-desktop** | RDP (3389), amb una opció per activar VNC (5900) |
| 24.04 | **gnome-remote-desktop** | **Només RDP** (3389). Ja no porta VNC |

Mira primer quina versió tens: `lsb_release -rs`.

> **Un port, un programa.** Al PR2 el **xrdp** ([d.1](05-d1-xrdp.md)) farà servir el port 3389. Per no barallar-se pel mateix port, la compartició de la 24.04 es mou al **3390**. A la 22.04 i la 20.04 pots fer servir el VNC, al 5900.

> **Compte amb els tutorials.** Molts diuen que a la 24.04 el VNC s'activa amb `grdctl vnc enable`. Aquesta ordre hi ensenya l'ajuda i prou: el paquet d'Ubuntu 24.04 ve sense VNC. La versió anterior d'aquesta guia també ho deia.

### Com es fa al PR2 (Ubuntu 22.04 o 24.04)

#### 1. Amb l'eina gràfica

*Configuració → Sistema → Escriptori remot* (a la 22.04, *Configuració → Compartició → Escriptori remot*):

1. Activa **Compartició de l'escriptori**.
2. Activa **Control remot** (si no, només es pot mirar).
3. Posa un **nom d'usuari** i una **contrasenya** d'accés.
4. Només a la 22.04: activa **Habilita el protocol VNC antic** (*legacy VNC protocol*), que obre el 5900.

#### 2. El port, amb ordres (24.04)

```bash
grdctl rdp set-port 3390                       # deixem el 3389 per al xrdp
systemctl --user restart gnome-remote-desktop  # perquè agafi el canvi
grdctl status                                  # activada, port i si es pot controlar
ss -tlnp | grep 339                            # qui escolta
```

A `grdctl status` has de veure, a l'apartat RDP, `Status: enabled`, `Port: 3390` i `View-only: no`.

> Les ordres `grdctl` s'executen amb **l'usuari que té la sessió oberta**, sense `sudo`: la compartició és de la seva sessió.

A la 22.04, amb el VNC activat, apaga l'RDP de la compartició amb `grdctl rdp disable`, per deixar el 3389 al xrdp, i comprova el 5900 amb `ss -tlnp | grep 5900`.

La connexió des de Windows es fa a la [g.1](08-g1-vnc-des-de-windows.md), per VNC. A la 24.04 hi farà falta un programa més, i allà hi ha com es posa.

#### Si encara teniu Ubuntu 20.04 (vino)

*Configuració → Compartició → Compartició de pantalla*: activa-la, marca *Permet connexions per controlar la pantalla* i posa una contrasenya. Molts clients VNC de Windows no entenen el xifratge de vino. Si no s'hi poden connectar: `gsettings set org.gnome.Vino require-encryption false`. Recorda-ho a l'[h.1](09-h1-xifratge-captura.md): aleshores **va en clar**.

### Com es comprova

- Captura de la configuració amb la compartició activada, el control remot i l'autenticació per contrasenya.
- `grdctl status` i `ss -tlnp` a UDG, i una frase que digui **quina versió** d'Ubuntu és, **quin protocol** fa servir i **per quin port** (24.04: RDP, 3390; 22.04 i 20.04: VNC, 5900).
- La prova de connexió des de Windows és la [g.1](08-g1-vnc-des-de-windows.md).

### Errors habituals

- La compartició només funciona **amb la sessió oberta i desbloquejada** a UDG. Si la pantalla es bloqueja, molts clients es queden en negre.
- Activar-la amb un usuari i executar `grdctl` amb un altre (o amb `sudo`).
- Deixar la compartició i el xrdp alhora al 3389: el segon no arrenca.
- Dir només «compartició activada», sense el protocol ni el port.


---
[← Anterior: a.3](03-a3-ssh-amb-clau.md) · [Inici](README.md) · [Següent: d.1 →](05-d1-xrdp.md)
