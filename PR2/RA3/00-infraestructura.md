[M06](../../README.md) › **Projecte 2 (PR2)** › [RA3 · Automatització de tasques](README.md)

[← Anterior: Teoria](01-teoria-automatitzacio-pr2.md) · [Inici](README.md) · [Següent: c.1 →](02-c1-restriccions.md)

# Context · La RA3 dins del PR2: tasques programades segures i comprovades

> **Què has de saber:** Quines tasques s'automatitzen a la RA3 del PR2, a quines màquines, i què ja vas fer al PR1.

Al PR1 la RA3 es va centrar en l'**apagada automàtica del Proxmox**, les **màquines amb Vagrant** i les **còpies** del programari i de les màquines virtuals. **Al PR2 no es repeteix res d'això.** La RA3 del PR2 posa el focus en fer les tasques **amb seguretat** (qui pot programar, amb quin compte), en la **còpia de la base de dades** del PR2.1 cap al TrueNAS (amb rotació i restauració), en l'**alta i baixa de comptes** a Linux, en les **eines gràfiques** i en programar el **guió de la MAC** de la RA7.

## Les tasques i les màquines

| Apartat | Tasca | Màquina [FICTÍCIA] | Eina |
|---|---|---|---|
| c.1 | Restringir qui programa; compte de servei | Servidor de la base de dades (`ha1`) | `cron.allow`, `at.allow`, `useradd -r` |
| d.1 | Còpia diària de la base de dades al TrueNAS | `ha1` → NFS `192.168.1.16:/mnt/NFS/GX` | `mysqldump`, cron |
| e.1 | Alta i baixa de comptes a partir d'un fitxer | Un Linux del PR2 (UDG) | `newusers`, `chpasswd`, guió |
| f.1 | Eina gràfica de planificació | Un servidor Linux | Webmin (o Zeit) |
| g.1 | Guió de la MAC cada 15 minuts | Windows Server o Windows 11 | Programador de tasques |
| h.1 | Inventari de totes les tasques | Totes | Documentació |

> Substitueix `X` (número de grup) i les adreces pels valors reals del teu grup.

## Ordre de treball recomanat

1. **Restriccions i compte de servei (c.1)** abans de programar res.
2. **Còpia de la base de dades (d.1)** quan la base de dades del PR2.1 ja funcioni. Deixa-la uns dies per tenir rotació.
3. **Comptes (e.1)** i **eina gràfica (f.1)**, en qualsevol moment.
4. **Guió de la MAC (g.1)** quan la RA7 en tingui la versió no interactiva.
5. **Documentació (h.1)** al final.

## Relació amb altres RA i amb el PR1

- **PR1 · RA3:** cron, temporitzadors de systemd, Programador de tasques, còpies amb Proxmox i Vagrant. Aquí es fan servir però no s'avaluen de nou.
- **RA2 del PR2:** la persistència d'un procés no identificat es busca a cron i a les tasques programades. Si les tasques bones estan documentades (h.1), les dolentes es veuen.
- **RA7 del PR2:** el guió de la MAC (e.2) i la seva versió no interactiva (f.1). La RA3 el programa.
- **RA6 del PR1:** l'NFS del TrueNAS on van les còpies.

---
[← Anterior: Teoria](01-teoria-automatitzacio-pr2.md) · [Inici](README.md) · [Següent: c.1 →](02-c1-restriccions.md)
