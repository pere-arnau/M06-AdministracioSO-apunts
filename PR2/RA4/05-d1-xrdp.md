[M06](../../README.md) › **Projecte 2 (PR2)** › [RA4 · Administració remota](README.md)

[← Anterior: c.1](04-c1-compartir-escriptori.md) · [Inici](README.md) · [Següent: e.1 →](06-e1-connexio-des-de-laula.md)

# d.1 · Instal·lar el servei xrdp a l'Ubuntu Desktop

> **Què has de saber:** Instal·lar i deixar en marxa el servidor RDP lliure (xrdp) a UDG, que obre una sessió gràfica nova per a cada usuari que es connecta, i entendre en què es diferencia de compartir l'escriptori.

**Què demana la rúbrica:** *Instal·la el servei xrdp a Ubuntu Desktop.*

### Què és

**xrdp** és un servidor **RDP** lliure per a Linux. El client pot ser el mateix *Connexió a escriptori remot* de Windows (`mstsc`). La diferència amb la [c.1](04-c1-compartir-escriptori.md) és important:

| | Compartició d'escriptori (c.1) | xrdp (d.1) |
|---|---|---|
| Què veus | La **mateixa sessió** que hi ha oberta a la pantalla | Una **sessió nova**, només teva |
| Cal que algú hagi iniciat sessió a UDG? | Sí | No |
| Diversos usuaris alhora | No (és una sola pantalla) | Sí, cadascú la seva |
| Ús típic | Suport a un usuari | Treballar en un servidor o equip remot |

### Com es fa al PR2

```bash
sudo apt update && sudo apt install -y xrdp
sudo adduser xrdp ssl-cert          # perquè xrdp pugui llegir el certificat TLS
sudo systemctl enable --now xrdp
systemctl status xrdp               # active (running)
ss -tlnp | grep 3389
```

Obre el port **3389** a l'IPFire (port forwarding cap a 10.50.X.10) i al pfSense, com a l'[a.2](02-a2-ssh-des-de-windows.md).

#### Perquè surti l'escriptori d'Ubuntu (i no una pantalla negra)

A Ubuntu 22.04 i 24.04, l'usuari que es connectarà per xrdp ha de tenir aquest fitxer al seu directori personal:

```bash
cat > ~/.xsessionrc <<'EOF'
export GNOME_SHELL_SESSION_MODE=ubuntu
export XDG_CURRENT_DESKTOP=ubuntu:GNOME
export XDG_CONFIG_DIRS=/etc/xdg/xdg-ubuntu:/etc/xdg
EOF
```

I sobretot: **el mateix usuari no pot tenir la sessió oberta a la pantalla de UDG i per xrdp alhora**. GNOME només permet una sessió per usuari. Tanca la sessió local o fes servir un altre usuari (per exemple, el `remot` de la [f.2](07-f2-administradors-addicionals.md)).

### Com es comprova

- `systemctl status xrdp` i `ss -tlnp | grep 3389`.
- `/var/log/xrdp.log` i `/var/log/xrdp-sesman.log` amb la connexió de prova.
- La connexió real des de l'aula és l'[e.1](06-e1-connexio-des-de-laula.md).

### Errors habituals

- Pantalla negra o la connexió es tanca en entrar: l'usuari té la sessió oberta a la pantalla de UDG.
- El certificat TLS no es pot llegir (`xrdp` fora del grup `ssl-cert`): el client avisa d'error de seguretat.
- Port 3389 ocupat per la compartició integrada: mou-la amb `grdctl rdp set-port 3390` a la 24.04, o apaga'n l'RDP amb `grdctl rdp disable` a la 22.04 ([c.1](04-c1-compartir-escriptori.md)).
- Finestres que demanen la contrasenya per «crear un dispositiu gestionat per color»: és una política de polkit. Es pot acceptar o cancel·lar, no impedeix treballar.


---
[← Anterior: c.1](04-c1-compartir-escriptori.md) · [Inici](README.md) · [Següent: e.1 →](06-e1-connexio-des-de-laula.md)
