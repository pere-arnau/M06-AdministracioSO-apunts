[M06](../../README.md) › **Projecte 2 (PR2)** › [RA4 · Administració remota](README.md)

[← Anterior: Teoria](01-teoria-acces-remot.md) · [Inici](README.md) · [Següent: a.2 →](02-a2-ssh-des-de-windows.md)

# Context · La RA4 dins del PR2: administrar l'Ubuntu Desktop de la zona Green des de l'aula

> **Què has de saber:** Quines màquines intervenen a la RA4 del PR2, per on passa cada connexió, quins ports cal obrir a cada tallafocs i què ja vas fer al PR1.

Al PR1 la RA4 es va centrar en el domini (WS1, WC1), les màquines Vagrant i el Proxmox: túnels SSH, claus amb Ansible, RSAT, sessions simultànies. **Al PR2 no es repeteix res d'això.** La RA4 del PR2 es fa a la **Fita 2** (Ciberseguretat): l'Ubuntu Desktop de la **zona Green de l'IPFire** s'ha d'administrar des de l'aula per **SSH, VNC i RDP**, travessant els dos tallafocs.

## Les màquines que hi intervenen

| Màquina | Sistema | Adreça [FICTÍCIA] | Paper a la RA4 |
|---|---|---|---|
| **PC de l'aula** | Windows 11 (màquina física) | 10.20.X.Y | Client: SSH (OpenSSH o PuTTY), RDP (`mstsc`), VNC (client instal·lat) |
| **pfSense** | Tallafocs 1 | WAN 10.20.X.254 · LAN 10.30.X.1 | Deixa passar els ports 22, 3389 i 5900 cap a l'IPFire. S'hi crea un administrador addicional |
| **IPFire** | Tallafocs 2 | RED 10.30.X.254 · GREEN 10.50.X.1 | Redirigeix (DNAT) els ports cap a UDG. S'administra per web (444) i SSH (222) |
| **UDG** | Ubuntu Desktop 22.04 o 24.04 (zona Green, `vmbr3`) | 10.50.X.10 | Servidor: OpenSSH, compartició d'escriptori (a la 24.04, RDP 3390), VNC (5900), xrdp (RDP 3389) |

> Substitueix `X` (número de grup) i les adreces pels valors reals del teu grup.

## Per on passa cada connexió

```mermaid
flowchart LR
  PC["PC de l'aula<br/>Windows 11"] -->|"22 · 3389 · 5900"| PF["pfSense<br/>WAN 10.20.X.254"]
  PF -->|"regla WAN: pass"| IPF["IPFire<br/>RED 10.30.X.254"]
  IPF -->|"DNAT 22, 3389, 5900"| UDG["UDG<br/>10.50.X.10"]
```

| Servei | Port | Client (aula) | Servidor (UDG) | Apartats |
|---|---|---|---|---|
| SSH amb contrasenya | 22 | `ssh` o PuTTY | `openssh-server` | a.2 |
| SSH amb clau | 22 | PuTTY + `.ppk` o `ssh` + `id_ed25519` | `~/.ssh/authorized_keys` | a.3 |
| Escriptori compartit | 5900 (VNC) | TigerVNC / RealVNC / TightVNC | `x11vnc` a la 24.04; la compartició integrada a la 22.04 i la 20.04 | c.1, g.1 |
| Sessió nova | 3389 (RDP) | `mstsc` | xrdp | d.1, e.1 |
| Totes | 22 · 3389 · 5900 | — | `tcpdump` | h.1 |

## Ordre de treball recomanat

1. **Camí de xarxa:** regles al pfSense i a l'IPFire per al port 22 (necessàries, però s'avaluen a MP11) i SSH amb contrasenya (a.2).
2. **Claus:** la clau des del Windows de l'aula (a.3).
3. **Comptes:** administradors nominals a UDG, al pfSense i a l'IPFire, i l'usuari `remot` per a xrdp (f.2).
4. **Escriptori compartit:** activar la compartició integrada (c.1) i connectar-s'hi des de Windows per VNC (g.1).
5. **xrdp:** instal·lar-lo (d.1) i connectar-se des de l'aula (e.1).
6. **Captura:** SSH, RDP i VNC, i el túnel SSH per al VNC (h.1).

## Relació amb altres RA i amb el PR1

- **PR1 · RA4:** la teoria bàsica, el túnel SSH (`ssh -L`), les claus entre Linux, RSAT i l'escriptori remot de Windows. Aquí es fan servir però no s'avaluen de nou.
- **Fita 2 (MP11, tallafocs):** les regles del pfSense i de l'IPFire són de l'assignatura de seguretat. A la RA4 només es demana el que cal perquè l'accés remot funcioni, i que ho documentis.
- **RA6 (integració):** comprovar la connectivitat entre zones és de la RA6. Aquí només es comprova el camí dels serveis remots.

---
[← Anterior: Teoria](01-teoria-acces-remot.md) · [Inici](README.md) · [Següent: a.2 →](02-a2-ssh-des-de-windows.md)
