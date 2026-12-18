[M06](../../README.md) › **Projecte 2 (PR2)** › [RA4 · Administració remota](README.md)

[← Anterior: e.1](06-e1-connexio-des-de-laula.md) · [Inici](README.md) · [Següent: g.1 →](08-g1-vnc-des-de-windows.md)

# f.2 · Administradors addicionals a l'Ubuntu Desktop, al pfSense i a l'IPFire

> **Què has de saber:** Crear a cada sistema que s'administra a distància un segon compte amb permisos d'administrador, per persona i amb nom propi, i comprovar que funciona en remot.

**Què demana la rúbrica:** *Crea administradors addicionals en cada sistema que ha de ser administrat de forma remota. Comprova l'operativitat.*

### Què és

Si tothom entra com a `root` o `admin`, no se sap **qui ha fet cada canvi**, i si la contrasenya es filtra cal canviar-la a tothom. La bona pràctica és un **compte nominal per persona**, amb permisos d'administrador, i deixar els comptes genèrics per a emergències. Al PR1 ho vas fer al domini i al Proxmox. Aquí ho fas als sistemes nous del PR2.

### Com es fa al PR2

#### Ubuntu Desktop (UDG)

```bash
sudo adduser anna.garcia                 # un compte per persona
sudo usermod -aG sudo anna.garcia        # administradora
sudo adduser remot                       # compte per a xrdp (sense sudo)
```

Prova: `ssh anna.garcia@10.30.X.254` i `sudo -l` → `(ALL : ALL) ALL`.

#### pfSense

*System → User Manager → Users → Add*: nom, contrasenya i **Group membership: admins**. Si l'ha de fer servir per SSH (*System → Advanced → Admin Access → Secure Shell*), el grup `admins` ja té el privilegi *User - System: Shell account access*.

Prova: tanca la sessió d'`admin` i entra a la web (`https://10.20.X.254`) amb el compte nou. Mira *Status → System Logs → General*: hi surt el nom de qui ha entrat.

#### IPFire

L'IPFire **no** té gestió d'usuaris a la interfície web: només hi ha l'usuari `admin` (web) i `root` (consola i SSH al port 222). Per tenir accés nominal:

- **SSH:** activa'l (*System → SSH Access*) només amb **clau pública**, i posa la clau de cada persona a `/root/.ssh/authorized_keys` amb un comentari amb el seu nom (`ssh-ed25519 AAAA… anna.garcia`). Al registre (`/var/log/messages`) es veu quina clau ha entrat.
- **Web:** l'usuari `admin` es comparteix. Documenta-ho com a limitació del producte.

> **Pendent de confirmar amb el professorat:** la rúbrica proposada demana administradors addicionals també a l'IPFire. Com que l'IPFire no en permet, aquí es demana l'alternativa amb claus per persona i la justificació.

### Com es comprova

- Taula: sistema, compte nou, grup o permís, com s'hi entra en remot i la prova.
- Per a cada sistema, una captura **entrant en remot amb el compte nou**.
- Un registre on es vegi el nom del compte nou.

### Errors habituals

- Crear el compte però no posar-lo al grup d'administradors (`sudo`, `admins`).
- Un sol compte «admin2» compartit per tot el grup: no és nominal.
- Provar-ho al mateix equip, no en remot.


---
[← Anterior: e.1](06-e1-connexio-des-de-laula.md) · [Inici](README.md) · [Següent: g.1 →](08-g1-vnc-des-de-windows.md)
