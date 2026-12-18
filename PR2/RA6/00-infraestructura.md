[M06](../../README.md) › **Projecte 2 (PR2)** › [RA6 · Integració de sistemes](README.md)

[← Anterior: Teoria](01-teoria-integracio-pr2.md) · [Inici](README.md) · [Següent: c.1 →](02-c1-connectivitat-zones.md)

# Context · La RA6 dins del PR2: serveis compartits entre zones

> **Què has de saber:** Quines màquines i zones intervenen a la RA6 del PR2, quins serveis comparteixen recursos i entre quins sistemes, i què ja vas fer al PR1.

Al PR1 la RA6 es va centrar en els **fitxers**: les carpetes SMB del WS1, l'NFS *BackUps* del TrueNAS i les carpetes compartides de VirtualBox, en una xarxa gairebé plana. **Al PR2 no es repeteix res d'això.** La RA6 del PR2 travessa les tres fites: el **correu, el webmail i el Jabber** del Zentyal a la zona Orange (Fita 2), el **disc iSCSI** del clúster Hyper-V (Fita 3) i, sobretot, la **connectivitat entre zones** del tallafocs.

## Les zones i les màquines

| Zona (pont Proxmox) | Xarxa [FICTÍCIA] | Màquines (sistema) | Paper a la RA6 |
|---|---|---|---|
| Aula (fora) | 10.20.X.Y | PC de l'aula (Windows 11) | Client: Thunderbird, navegador, Jabber |
| Red · `vmbr1` | 10.30.X.0/24 | pfSense LAN 10.30.X.1 · IPFire RED 10.30.X.254 | Camí de tot el que ve de fora |
| Blue · `vmbr2` | 10.40.X.0/24 | Clients Wi-Fi | Prova negativa (no entren a la LAN) |
| Green · `vmbr3` | 10.50.X.0/24 | Windows Server (DC) · UDG (Ubuntu Desktop) 10.50.X.10 · TrueNAS del grup 10.50.X.30 | Target iSCSI; client Linux (UDG) |
| Orange · `vmbr4` | 10.60.X.0/24 | nginx 10.60.X.10 · Zentyal 10.60.X.20 · nodes N1 10.60.X.31 i N2 10.60.X.32 (Windows Server 2022 + Hyper-V) | Correu, webmail, Jabber; iniciadors iSCSI |
| Professorat | 192.168.1.16 | TrueNAS del professorat | NFS de les còpies de la BBDD (PR2.1) |

> Substitueix `X` (número de grup) i les adreces pels valors reals del teu grup. L'esquema del projecte és el que mana.

## Qui comparteix què amb qui

```mermaid
flowchart LR
  PC["PC de l'aula<br/>Windows"] -->|"443"| NGX["nginx<br/>Orange"]
  NGX --> ZEN["Zentyal<br/>Orange"]
  UDG["UDG · Linux<br/>Green"] -->|"993 · 587 · 5222"| ZEN
  N1["N1 · Windows Server<br/>Orange"] -->|"3260 (forat DMZ)"| TN["TrueNAS del grup<br/>Green"]
  N2["N2 · Windows Server<br/>Orange"] -->|"3260 (forat DMZ)"| TN
```

| Servei | Servidor (sistema) | Clients (sistema) | Apartats |
|---|---|---|---|
| Correu (SMTP, IMAP) | Zentyal (Ubuntu) | Thunderbird a Windows i Linux | d.1, f.1, h.1 |
| Webmail (SOGo) | Zentyal, publicat per l'nginx | Navegador | d.1, f.1, h.1 |
| Jabber (XMPP) | Zentyal | Client XMPP a Windows i Linux | d.1, f.1, h.1 |
| Disc iSCSI | TrueNAS del grup (o Windows Server) | Nodes Hyper-V (Windows Server) | d.1, e.1, f.1, h.1 |
| NFS de còpies | TrueNAS del professorat | Linux i Proxmox | d.1, h.1 |
| Impressió | CUPS i Windows Server | Windows i Linux | d.1 (detall a la [RA5](../RA5/README.md)) |
| Tots | — | — | c.1 (el camí) |

## Ordre de treball recomanat

1. **Zones i camí (c.1):** la llista de connexions necessàries i les proves entre zones, a mesura que munteu cada fita. Comenceu el registre d'incidències el primer dia.
2. **Inventari (d.1):** quan el Zentyal i el TrueNAS ja hi siguin.
3. **iSCSI (e.1):** abans de crear el clúster Hyper-V.
4. **Proves des de Windows i Linux (f.1).**
5. **Documentació (h.1):** una fitxa per servei.

## Relació amb altres RA i amb el PR1

- **PR1 · RA6:** SMB, NFS, permisos dels recursos, VirtualBox i la matriu de connectivitat en xarxa plana. Aquí es fan servir però no s'avaluen de nou.
- **RA4 del PR2:** el camí de l'accés remot cap a la zona Green. A la RA6 es comprova el camí dels **serveis compartits**.
- **RA5 del PR2:** tot el que és impressió.
- **Altres mòduls:** la configuració del Zentyal (DNS, correu, certificats), de l'nginx, de l'IPFire i dels routers és dels mòduls de serveis, seguretat i xarxes. A la RA6 s'avalua la **integració**: quins recursos es comparteixen, entre quins sistemes, i que funcioni.

---
[← Anterior: Teoria](01-teoria-integracio-pr2.md) · [Inici](README.md) · [Següent: c.1 →](02-c1-connectivitat-zones.md)
