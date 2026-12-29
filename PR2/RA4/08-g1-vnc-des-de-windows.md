[M06](../../README.md) › **Projecte 2 (PR2)** › [RA4 · Administració remota](README.md)

[← Anterior: f.2](07-f2-administradors-addicionals.md) · [Inici](README.md) · [Següent: h.1 →](09-h1-xifratge-captura.md)

# g.1 · Des de Windows, connectar-se per VNC a l'escriptori compartit de l'Ubuntu Desktop

> **Què has de saber:** Fer servir un client VNC de Windows per connectar-se a l'escriptori compartit de UDG (c.1) des de l'aula, és a dir, administrar un sistema lliure des d'un de propietari amb un protocol obert.

**Què demana la rúbrica:** *Demostració que, des de Windows a l'aula, s'arriba a connectar al servidor de compartició d'escriptori de l'Ubuntu Desktop amb algun client VNC (o RDP) de Windows.*

### Què és

És la prova **entre sistemes heterogenis** (Windows → Linux) de la compartició que has activat a la [c.1](04-c1-compartir-escriptori.md). Windows no porta client VNC: cal instal·lar-ne un (**TigerVNC Viewer**, **RealVNC Viewer** o **TightVNC Viewer**). VNC és un protocol obert (RFB) i per això un client de Windows s'entén amb un servidor de Linux.

### Com es fa al PR2

#### 1. Tenir un servidor VNC a UDG

- **20.04 i 22.04:** ja el tens. És la compartició integrada de la [c.1](04-c1-compartir-escriptori.md), amb el VNC activat.
- **24.04:** l'eina integrada només parla RDP. Cal **`x11vnc`**, un programa que ofereix per VNC la pantalla que hi ha oberta.

`x11vnc` necessita una sessió **Xorg**. Ubuntu fa servir per defecte Wayland, que no deixa que un programa miri la pantalla dels altres. Tanca la sessió i, a la pantalla d'entrada, tria l'usuari; abans d'escriure la contrasenya, clica la roda dentada de baix a la dreta → ***Ubuntu on Xorg***. Després:

```bash
sudo apt install -y x11vnc
echo $XDG_SESSION_TYPE                    # ha de dir x11
x11vnc -storepasswd                       # contrasenya, màxim 8 caràcters; respon y
x11vnc -rfbauth ~/.vnc/passwd -rfbport 5900 -forever -shared
```

Ha de sortir `PORT=5900`. El terminal queda ocupat: si el tanques, s'acaba la compartició. S'atura amb Ctrl+C.

> **També val per RDP.** A la 24.04 pots fer aquest apartat amb `mstsc` contra la compartició integrada de la [c.1](04-c1-compartir-escriptori.md): obre el port **3390** als tallafocs i connecta't a `10.30.X.254:3390`. El VNC et farà falta igualment per a la captura de l'[h.1](09-h1-xifratge-captura.md), i per això aquí s'explica amb VNC.

#### 2. Obrir el port 5900

Igual que a l'[a.2](02-a2-ssh-des-de-windows.md): a l'IPFire, una regla de *port forwarding* TCP 5900 cap a 10.50.X.10, i el 5900 permès a la regla WAN del pfSense.

#### 3. Connectar-se

1. A UDG, deixa la sessió oberta i desbloquejada.
2. Al Windows de l'aula, obre el client VNC i connecta't a `10.30.X.254:5900` (o `10.30.X.254::5900`, segons el client).
3. Escriu la contrasenya de VNC.
4. Mou alguna cosa a UDG des de Windows: obre el gestor de fitxers o el terminal. Si algú mira la pantalla de UDG al Proxmox (consola noVNC), veu el mateix.

### Com es comprova

- Captura del client VNC (o RDP) connectat, amb l'escriptori de UDG.
- Captura de la consola de UDG al Proxmox **alhora**, on es veu el mateix: demostra que és la **mateixa sessió**.
- A UDG, `ss -tnp | grep 5900` (o `3390`, per RDP) amb la connexió establerta.

### Errors habituals

- *Connection refused*: el servidor VNC no està engegat, o la sessió s'ha tancat.
- `x11vnc` diu *unable to open display*: la sessió és Wayland. Torna a entrar amb *Ubuntu on Xorg*.
- El client es connecta però demana un tipus d'autenticació que no entén: passa amb vino (20.04): `require-encryption false`, i recorda que aleshores va en clar.
- Pantalla negra: la pantalla de UDG està bloquejada.
- Fer la prova amb RDP i `mstsc` contra xrdp: això és l'[e.1](06-e1-connexio-des-de-laula.md), no aquest apartat.


---
[← Anterior: f.2](07-f2-administradors-addicionals.md) · [Inici](README.md) · [Següent: h.1 →](09-h1-xifratge-captura.md)
