[M06](../../README.md) › **Projecte 2 (PR2)** › [RA4 · Administració remota](README.md)

[← Anterior: Context](00-infraestructura.md) · [Inici](README.md) · [Següent: a.3 →](03-a3-ssh-amb-clau.md)

# a.2 · Sessió SSH des del Windows de l'aula fins a l'Ubuntu Desktop de la zona Green

> **Què has de saber:** Obrir una sessió SSH des de l'ordinador físic de l'aula (Windows) fins a l'Ubuntu Desktop que hi ha darrere dels dos tallafocs (pfSense i IPFire), i saber per on passa la connexió.

**Què demana la rúbrica:** *Demostració de sessió SSH des de màquina física (Windows) a una màquina dintre del Proxmox (Ubuntu Desktop de la zona «Green» de l'IPFire).*

### Què és

Al PR1 ja vas fer servir SSH entre màquines de la mateixa xarxa. La novetat del PR2 és el **camí**: l'Ubuntu Desktop (`UDG`) és a la zona **Green** de l'IPFire, que és darrere del pfSense. Perquè l'SSH arribi, **els dos tallafocs** l'han de deixar passar. Si n'oblides un, la connexió es queda penjada i no surt cap error clar.

```
PC de l'aula (10.20.X.Y) → pfSense (WAN 10.20.X.254 · LAN 10.30.X.1) → IPFire (RED 10.30.X.254 · GREEN 10.50.X.1) → UDG (10.50.X.10:22)
```

Aquest apartat avalua l'SSH **amb contrasenya**. El de clau és l'[a.3](03-a3-ssh-amb-clau.md).

### Com es fa al PR2

#### 1. Servidor SSH a UDG

Ubuntu Desktop no porta el servidor SSH instal·lat:

```bash
sudo apt update && sudo apt install -y openssh-server
systemctl status ssh          # active (listening)
ss -tlnp | grep :22           # escolta al port 22
```

> A Ubuntu 24.04, `ssh` s'engega per **socket** (`ssh.socket`). Si canvies el port, cal `sudo systemctl daemon-reload` i `sudo systemctl restart ssh.socket`.

#### 2. Obrir el camí als tallafocs

**pfSense** (*Interfaces → WAN*): desmarca **Block private networks and loopback addresses**. La xarxa de l'aula (10.20.0.0/16) és privada i, si no, el pfSense la bloqueja a l'entrada. Després, a *Firewall → Rules → WAN*, afegeix una regla **Pass** TCP des de `10.20.0.0/16` cap a `10.30.X.254` (l'IPFire) als ports que obriràs (22, 3389 i 5900).

**IPFire** (*Firewall → Firewall Rules → New rule*):

| Camp | Valor |
|---|---|
| Source | *Standard networks: RED* (o `10.20.0.0/16`) |
| NAT | **Destination NAT (Port forwarding)**, *Firewall: RED* |
| Destination | *Destination address* `10.50.X.10` (UDG) |
| Protocol | TCP, *Destination port* `22` (extern `22`) |
| Action | ACCEPT |

L'IPFire fa servir el port **222** per al seu propi SSH, així que el 22 queda lliure per redirigir-lo a UDG.

#### 3. Connectar-se des del Windows de l'aula

Windows 10 i 11 porten el client OpenSSH. A PowerShell:

```powershell
ssh usuari@10.30.X.254           # l'IPFire redirigeix el 22 cap a UDG
```

La primera vegada et demana confirmar la **clau de l'equip** (`yes`). També ho pots fer amb **PuTTY** (*Host Name* `10.30.X.254`, port 22).

### Com es comprova

- Captura del Windows de l'aula amb l'ordre `ssh`, el missatge de benvinguda d'Ubuntu i `hostname; ip -br a` que demostren que ets a UDG (10.50.X.10).
- A UDG, `who` o `ss -tnp | grep :22`: la connexió arriba **des de l'IPFire** (10.50.X.1), perquè l'IPFire ha fet NAT.
- Les regles dels tallafocs les has de fer perquè el camí funcioni, però **no són evidència d'aquesta RA**: el seu disseny s'avalua a MP11. Aquí la prova és que la connexió des de fora arriba a UDG.

### Errors habituals

- *Connection timed out*: un dels dos tallafocs no deixa passar el trànsit. Comprova'ls d'un en un: des del pfSense (*Diagnostics → Test Port* cap a 10.30.X.254:22) i des de l'IPFire (`nc -zv 10.50.X.10 22` per SSH al port 222).
- *Connection refused*: el trànsit arriba però a UDG no hi ha `openssh-server` o no escolta.
- El PC de l'aula no té la **ruta** cap a 10.30.X.0/24 via 10.20.X.254: `route print` i, si cal, `route add 10.30.X.0 mask 255.255.255.0 10.20.X.254`.


---
[← Anterior: Context](00-infraestructura.md) · [Inici](README.md) · [Següent: a.3 →](03-a3-ssh-amb-clau.md)
