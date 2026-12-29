[M06](../../README.md) › **Projecte 2 (PR2)** › **RA4 · Administració remota**

# M06 · PR2 · RA4 — Administració remota de sistemes

Guia de consulta del CFGS ASIX (curs 2026-27). La RA4 del PR2 tracta l'**accés remot a una màquina que és darrere de dos tallafocs**: l'Ubuntu Desktop de la zona Green de l'IPFire, administrat des de l'ordinador de l'aula per **SSH** (amb contrasenya i amb clau), **VNC** (escriptori compartit) i **RDP** (xrdp), amb comptes d'administrador nominals i la demostració de quines connexions van xifrades. El que ja es va fer al PR1 (túnels, claus amb Ansible, RSAT, sessions simultànies al WS1) no es repeteix. **No substitueix la rúbrica oficial ni les indicacions del professorat.**

Versió 1.2 · 29/12/2026 · També la tens en PDF: [`pdf/PR2_M06_RA4_Guia.pdf`](pdf/PR2_M06_RA4_Guia.pdf) · Resum: [`RESUM.md`](RESUM.md)

> **Rúbrica.** Aquesta guia segueix la rúbrica del PR2 aprovada el 29/12/2026 (8 files, 24 punts).

## Índex

| Apartat | Què has de saber |
|---|---|
| [Teoria · Accés remot a través de tallafocs i escriptoris remots a Linux](01-teoria-acces-remot.md) | Com travessa una connexió dos tallafocs, VNC i RDP, sessió compartida o nova, claus SSH des de Windows, comptes nominals i com es demostra el xifratge |
| [Context · La RA4 dins del PR2](00-infraestructura.md) | Les màquines, el camí de cada connexió, els ports de cada tallafocs i la relació amb el PR1 |
| [a.2 · Sessió SSH des del Windows de l'aula fins a l'Ubuntu Desktop de la zona Green](02-a2-ssh-des-de-windows.md) | Obrir una sessió SSH des de l'ordinador físic de l'aula (Windows) fins a l'Ubuntu Desktop que hi ha darrere dels dos tallafocs (pfSense i IPFire), i saber per on passa la connexió. |
| [a.3 · SSH amb clau des de Windows (PuTTY o OpenSSH) i clau protegida amb contrasenya](03-a3-ssh-amb-clau.md) | Entrar a UDG des del Windows de l'aula amb un parell de claus, amb la clau privada protegida amb una frase de pas, i saber configurar-la a PuTTY o a OpenSSH de Windows. |
| [c.1 · Activar la compartició d'escriptori integrada de l'Ubuntu Desktop](04-c1-compartir-escriptori.md) | Activar l'eina d'escriptori remot que ja porta Ubuntu Desktop perquè algú vegi i faci servir la sessió oberta a UDG, amb contrasenya, i saber quin protocol i quin port fa servir. |
| [d.1 · Instal·lar el servei xrdp a l'Ubuntu Desktop](05-d1-xrdp.md) | Instal·lar i deixar en marxa el servidor RDP lliure (xrdp) a UDG, que obre una sessió gràfica nova per a cada usuari que es connecta, i entendre en què es diferencia de compartir l'escriptori. |
| [e.1 · Connectar des de l'ordinador de l'aula a l'escriptori de l'Ubuntu Desktop (RDP)](06-e1-connexio-des-de-laula.md) | Connectar-se des del Windows de l'aula a UDG amb l'escriptori remot de Windows (mstsc) contra el xrdp, i gestionar la sessió (desconnectar, tancar, veure qui hi ha). |
| [f.2 · Administradors addicionals a l'Ubuntu Desktop, al pfSense i a l'IPFire](07-f2-administradors-addicionals.md) | Crear a cada sistema que s'administra a distància un segon compte amb permisos d'administrador, per persona i amb nom propi, i comprovar que funciona en remot. |
| [g.1 · Des de Windows, connectar-se per VNC a l'escriptori compartit de l'Ubuntu Desktop](08-g1-vnc-des-de-windows.md) | Fer servir un client VNC de Windows per connectar-se a l'escriptori compartit de UDG (c.1) des de l'aula, és a dir, administrar un sistema lliure des d'un de propietari amb un protocol obert. |
| [h.1 · Demostrar amb una captura la diferència entre una connexió xifrada i una que no ho és](09-h1-xifratge-captura.md) | Capturar el trànsit de l'SSH, de l'RDP i del VNC cap a UDG i ensenyar què es veu en cadascun: què va xifrat, què va en clar i què ho decideix. |

## Com fer servir aquesta guia

Comença per la [teoria](01-teoria-acces-remot.md) i el [context](00-infraestructura.md). Després segueix l'**ordre de treball** del context: primer el camí de xarxa i l'SSH (a.2, a.3), després els comptes (f.2), l'escriptori compartit (c.1, g.1), el xrdp (d.1, e.1) i, al final, les captures (h.1). Substitueix sempre `X` (número de grup) i les adreces pels valors del teu grup.

## Fonts

- Rúbrica PR2 - M06 (RA4) i enunciat PR2.2 (Fita 2, punt *Sistema d'accés remot dintre de la zona Green de l'IPFire*).
- Teoria Base 0374 (MP06), RA4 (*Administració remota*).
- Documentació oficial: ajuda de GNOME i `grdctl` (gnome-remote-desktop), `x11vnc`, xrdp, PuTTY (PuTTYgen i Pageant), OpenSSH de Windows (Microsoft Learn), IPFire i pfSense (*Firewall rules*, *Port forwarding*), Wireshark.

Les ordres s'han contrastat amb la documentació oficial. Les de Linux s'han provat en un Ubuntu 24.04 a part, sense l'escriptori GNOME. **No s'han provat al laboratori**, ni a Windows ni als tallafocs: comprova-les al teu entorn i fes instantànies abans de les accions de risc.
