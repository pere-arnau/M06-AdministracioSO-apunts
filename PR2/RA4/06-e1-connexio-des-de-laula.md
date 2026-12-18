[M06](../../README.md) › **Projecte 2 (PR2)** › [RA4 · Administració remota](README.md)

[← Anterior: d.1](05-d1-xrdp.md) · [Inici](README.md) · [Següent: f.2 →](07-f2-administradors-addicionals.md)

# e.1 · Connectar des de l'ordinador de l'aula a l'escriptori de l'Ubuntu Desktop (RDP)

> **Què has de saber:** Connectar-se des del Windows de l'aula a UDG amb l'escriptori remot de Windows (mstsc) contra el xrdp, i gestionar la sessió (desconnectar, tancar, veure qui hi ha).

**Què demana la rúbrica:** *Connecta des de màquina d'aula a l'escriptori de l'Ubuntu Desktop (zona Green de l'IPFire).*

### Què és

És la prova del servei que has instal·lat a la [d.1](05-d1-xrdp.md): des de la màquina física de l'aula, amb el client RDP de Windows, obrir una sessió gràfica a UDG. A més de connectar-te, has de saber **gestionar** el servei: veure qui és connectat, desconnectar-te sense tancar la sessió i tancar-la del tot.

### Com es fa al PR2

1. Al Windows de l'aula: `mstsc` → *Ordinador*: `10.30.X.254` (l'IPFire redirigeix el 3389 cap a UDG).
2. Accepta l'avís del **certificat** (és autosignat). Mira'n la **petjada** abans d'acceptar.
3. A la pantalla de xrdp, sessió **Xorg**, usuari i contrasenya de UDG (un usuari que **no** tingui la sessió oberta a la pantalla local).
4. Fes alguna cosa visible: obre un terminal i executa `hostname; who`.

#### Gestionar el servei i les sessions

```bash
who                                    # sessions obertes, la de xrdp surt com a :10 o semblant
loginctl list-sessions                 # sessions de systemd
sudo systemctl status xrdp xrdp-sesman
sudo tail -f /var/log/xrdp-sesman.log  # entrades i sortides
```

- **Desconnectar** (tancar la finestra de `mstsc`): la sessió continua oberta a UDG i, si et tornes a connectar, la recuperes.
- **Tancar la sessió** (*Tanca la sessió* dins d'Ubuntu): s'acaba del tot.

### Com es comprova

- Captura de `mstsc` amb l'adreça, la sessió oberta i el terminal amb `hostname`.
- `who` a UDG amb la sessió de xrdp.
- Una desconnexió i una reconnexió que recupera la mateixa sessió.

### Errors habituals

- Connectar-se a `10.50.X.10` des de l'aula sense ruta: has de fer servir l'adreça que redirigeix l'IPFire (10.30.X.254), o tenir la ruta i una regla sense NAT.
- Fer servir el mateix usuari que té la sessió local (pantalla negra; vegeu la [d.1](05-d1-xrdp.md)).
- Confondre aquesta prova amb la [g.1](08-g1-vnc-des-de-windows.md): aquí és una **sessió nova** per RDP; a la g.1 és l'**escriptori compartit** per VNC.


---
[← Anterior: d.1](05-d1-xrdp.md) · [Inici](README.md) · [Següent: f.2 →](07-f2-administradors-addicionals.md)
