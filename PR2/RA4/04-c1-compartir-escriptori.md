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
| 24.04 | **gnome-remote-desktop** | RDP (3389). VNC es pot activar amb `grdctl` |

> Al PR2 el **xrdp** ([d.1](05-d1-xrdp.md)) farà servir el port 3389. Per no barallar-se pel mateix port, aquí s'activa la compartició **per VNC al 5900**. És el que demana l'enunciat («SSH, VNC i RDP»).

### Com es fa al PR2 (Ubuntu 22.04 o 24.04)

#### 1. Amb l'eina gràfica

*Configuració → Sistema → Escriptori remot* (a la 22.04, *Configuració → Compartició → Escriptori remot*):

1. Activa **Compartició de l'escriptori**.
2. Activa **Control remot** (si no, només es pot mirar).
3. Posa un **nom d'usuari** i una **contrasenya** d'accés.
4. A la 22.04, activa **Habilita el protocol VNC antic** (*legacy VNC protocol*).

#### 2. Amb ordres (per activar el VNC a la 24.04)

```bash
grdctl status                                  # estat de l'RDP i del VNC
grdctl rdp disable                             # deixem el 3389 per al xrdp
grdctl vnc enable
grdctl vnc set-auth-method password
grdctl vnc set-password                        # màxim 8 caràcters (limitació del VNC)
grdctl vnc disable-view-only                   # permet controlar, no només mirar
systemctl --user restart gnome-remote-desktop
ss -tlnp | grep 5900
```

> Les ordres `grdctl` s'executen amb **l'usuari que té la sessió oberta**, sense `sudo`: la compartició és de la seva sessió.

#### 3. Obrir el port a l'IPFire

Igual que a l'[a.2](02-a2-ssh-des-de-windows.md), amb una regla de *port forwarding* TCP 5900 cap a 10.50.X.10, i el 5900 permès a la regla WAN del pfSense.

#### Si encara teniu Ubuntu 20.04 (vino)

*Configuració → Compartició → Compartició de pantalla*: activa-la, marca *Permet connexions per controlar la pantalla* i posa una contrasenya. Molts clients VNC de Windows no entenen el xifratge de vino. Si no s'hi poden connectar: `gsettings set org.gnome.Vino require-encryption false`. Recorda-ho a l'[h.1](09-h1-xifratge-captura.md): aleshores **va en clar**.

### Com es comprova

- Captura de la configuració amb la compartició activada, el control remot i l'autenticació per contrasenya.
- `grdctl status` i `ss -tlnp | grep 5900` a UDG.
- La prova de connexió des de Windows és la [g.1](08-g1-vnc-des-de-windows.md).

### Errors habituals

- La compartició només funciona **amb la sessió oberta i desbloquejada** a UDG. Si la pantalla es bloqueja, molts clients es queden en negre.
- Activar-la amb un usuari i executar `grdctl` amb un altre (o amb `sudo`).
- Deixar l'RDP de gnome-remote-desktop i el xrdp alhora al 3389: un dels dos no arrenca.


---
[← Anterior: a.3](03-a3-ssh-amb-clau.md) · [Inici](README.md) · [Següent: d.1 →](05-d1-xrdp.md)
