[M06](../../README.md) › **Projecte 2 (PR2)** › [RA4 · Administració remota](README.md)

# Resum · PR2 · RA4 · Administració remota

[Inici](README.md)

Aquest resum recull en poques pàgines el que has de saber i fer a la RA4 del PR2. Tens la teoria a la pàgina de [teoria](01-teoria-acces-remot.md) i el detall de cada apartat a la [wiki](README.md).

## La idea en un paràgraf

L'Ubuntu Desktop de la zona **Green** de l'IPFire (`UDG`) s'ha d'administrar des de l'ordinador de l'aula. Entre els dos hi ha **dos tallafocs** (pfSense i IPFire), i tots dos han de deixar passar cada servei: **SSH** (22), **RDP** (3389) i **VNC** (5900). A UDG instal·les el servidor SSH, actives la **compartició d'escriptori** (la mateixa sessió, per VNC) i instal·les **xrdp** (una sessió nova, per RDP). Entres per SSH amb **contrasenya** i amb **clau protegida amb frase de pas**, crees **administradors nominals** i demostres amb una **captura** que l'SSH i l'RDP van xifrats i el VNC no.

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
