[M06](../../README.md) › **Projecte 2 (PR2)** › [RA4 · Administració remota](README.md)

[← Anterior: f.2](07-f2-administradors-addicionals.md) · [Inici](README.md) · [Següent: h.1 →](09-h1-xifratge-captura.md)

# g.1 · Des de Windows, connectar-se per VNC a l'escriptori compartit de l'Ubuntu Desktop

> **Què has de saber:** Fer servir un client VNC de Windows per connectar-se a l'escriptori compartit de UDG (c.1) des de l'aula, és a dir, administrar un sistema lliure des d'un de propietari amb un protocol obert.

**Què demana la rúbrica:** *Demostració que, des de Windows a l'aula, s'arriba a connectar al servidor de compartició d'escriptori de l'Ubuntu Desktop amb algun client VNC (o RDP) de Windows.*

### Què és

És la prova **entre sistemes heterogenis** (Windows → Linux) de la compartició que has activat a la [c.1](04-c1-compartir-escriptori.md). Windows no porta client VNC: cal instal·lar-ne un (**TigerVNC Viewer**, **RealVNC Viewer** o **TightVNC Viewer**). VNC és un protocol obert (RFB) i per això un client de Windows s'entén amb un servidor de Linux.

### Com es fa al PR2

1. A UDG, deixa la sessió oberta i desbloquejada, amb la compartició activa ([c.1](04-c1-compartir-escriptori.md)).
2. Al Windows de l'aula, obre el client VNC i connecta't a `10.30.X.254:5900` (o `10.30.X.254::5900`, segons el client).
3. Escriu la contrasenya de VNC.
4. Mou alguna cosa a UDG des de Windows: obre el gestor de fitxers o el terminal. Si algú mira la pantalla de UDG al Proxmox (consola noVNC), veu el mateix.

### Com es comprova

- Captura del client VNC connectat, amb l'escriptori de UDG.
- Captura de la consola de UDG al Proxmox **alhora**, on es veu el mateix: demostra que és la **mateixa sessió**.
- A UDG, `ss -tnp | grep 5900` amb la connexió establerta.

### Errors habituals

- *Connection refused*: la compartició no és activa, o la sessió s'ha tancat.
- El client es connecta però demana un tipus d'autenticació que no entén: amb gnome-remote-desktop, posa `grdctl vnc set-auth-method password`. Amb vino, `require-encryption false`.
- Pantalla negra: la pantalla de UDG està bloquejada.
- Fer la prova amb RDP i `mstsc` contra xrdp: això és l'[e.1](06-e1-connexio-des-de-laula.md), no aquest apartat.


---
[← Anterior: f.2](07-f2-administradors-addicionals.md) · [Inici](README.md) · [Següent: h.1 →](09-h1-xifratge-captura.md)
