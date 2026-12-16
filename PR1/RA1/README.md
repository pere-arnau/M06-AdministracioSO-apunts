[M06](../../README.md) › **Projecte 1 (PR1)** › **RA1 · Servei de directori**

# M06 · PR1 · RA1 — Administració del servei de directori

Guia de consulta del CFGS ASIX (curs 2026-27). Hi trobaràs, apartat per apartat de la rúbrica, què has de saber i com es fa al projecte. **No substitueix la rúbrica oficial ni les indicacions del professorat.**

Versió 2.0 · 16/12/2026 · També la tens en PDF: [`pdf/PR1_M06_RA1_Guia.pdf`](pdf/PR1_M06_RA1_Guia.pdf) · Resum: [`RESUM.md`](RESUM.md)

## Índex

| Apartat | Què has de saber |
|---|---|
| [Teoria · El servei de directori explicat de manera senzilla](00-teoria.md) | Què és un directori, LDAP, Active Directory, el DNS, Kerberos, els objectes del domini i els clients |
| [Context · La xarxa del PR1 i el paper de la RA1](00-infraestructura.md) | Quines màquines intervenen a la RA1 i com es connecten |
| [a.1 · Identificar els objectes de l'Active Directory](01-a1-objectes.md) | Quins objectes té el teu domini i per a què serveix cadascun |
| [b.1 · Crear usuaris, grups, UO i GPO](02-b1-usuaris-grups-gpo.md) | Dissenyar l'estructura i crear UO, usuaris, grups (AGDLP) i una GPO |
| [c.1 · Instal·lar l'Active Directory i promoure el controlador de domini](03-c1-instal-lacio.md) | Preparar el servidor, instal·lar el rol AD DS i promoure WS1 |
| [d.1 · Configurar el controlador de domini](04-d1-configuracio-dc.md) | Llegir i justificar la configuració del controlador de domini |
| [d.2 · Instal·lar programari amb una GPO](05-d2-programari-gpo.md) | Assignar o publicar un paquet MSI a tots els equips o usuaris d'una UO |
| [e.1 · Fer que el DNS i l'Active Directory treballin junts](06-e1-dns.md) | Registres SRV, delegació des d'US1 i reenviador des de WS1 |
| [e.3 · Dues sessions remotes alhora al controlador de domini](07-e3-sessions-remotes.md) | Escriptori remot (RDP), NLA i el límit de dues connexions |
| [f.1 · Fer cerques al directori](08-f1-cerques.md) | Tres cerques amb filtres i l'explicació de cada filtre |
| [g.1 · Iniciar sessió amb un usuari del domini (Windows)](09-g1-sessio-windows.md) | Autenticació centralitzada i Kerberos, al DC i a WC1 |
| [g.2 · Iniciar sessió amb un usuari del domini (Linux)](10-g2-sessio-linux.md) | realmd i SSSD a UD1, i la carpeta personal automàtica |
| [h.1 · Unir el client Windows al domini](11-h1-client-windows.md) | Unir WC1 i comprovar-ho des del DC i des del client |
| [h.2 · Unir el client Linux al domini](12-h2-client-linux.md) | Comprovar des del DC i des d'UD1 que UD1 és membre del domini |
| [i.1 · Eines gràfiques i comandes d'administració](13-i1-eines-comandes.md) | dcdiag, canviar el nom del DC, nom alternatiu i taula de consoles |
| [j.1 · Documentar l'estructura i la implantació](14-j1-documentacio.md) | La visió de conjunt del teu domini, perquè una altra persona el pugui entendre i refer |

## Com fer servir aquesta guia

Comença per la pàgina de [teoria](00-teoria.md), que explica els conceptes generals, i després per la del [context](00-infraestructura.md), que situa les màquines del PR1. Després segueix l'ordre de la rúbrica. Cada pàgina té les mateixes parts: **què és**, **com es fa al PR1**, **com es comprova** i **errors habituals**. Substitueix sempre `GrupX.xxx.yyy`, `GRUPX`, `<IP_WS1>` i `<IP_US1>` pels valors del teu grup.

## Fonts

- Rúbriques PR1 - M06 (RA1), actualitzades el 09/12/2026.
- Esquema del projecte PR1 (Rev. 29-10-2026): és la referència que mana en noms, xarxes i serveis.
- Teoria Base 0374 (MP06).
- Documentació oficial de Microsoft Learn (Install-ADDSForest, dcdiag, netdom computername, nivells funcionals, instal·lació de programari per GPO) i de Canonical (SSSD amb Active Directory).

Llicència: ús docent del centre. Les comandes s'han contrastat amb la documentació oficial; comprova-les sempre al teu entorn i fes instantànies abans de les accions de risc.
