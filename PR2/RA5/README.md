[M06](../../README.md) › **Projecte 2 (PR2)** › **RA5 · Servidors d'impressió**

# M06 · PR2 · RA5 — Administració de servidors d'impressió

Guia de consulta del CFGS ASIX (curs 2026-27). La RA5 tracta la **impressió en xarxa**: muntar un servidor d'impressió a Windows Server (WS1) i un altre a Linux amb CUPS (US1), crear-hi impressores lògiques, publicar-les a l'Active Directory, compartir-les entre Windows i Linux, saber per quins ports i protocols viatgen els treballs i gestionar les cues. És una RA **nova al PR2**: al PR1 no es va treballar. **No substitueix la rúbrica oficial ni les indicacions del professorat.**

Versió 1.3 · 29/12/2026 · També la tens en PDF: [`pdf/PR2_M06_RA5_Guia.pdf`](pdf/PR2_M06_RA5_Guia.pdf) · Resum: [`RESUM.md`](RESUM.md)

## Índex

| Apartat | Què has de saber |
|---|---|
| [Teoria · La impressió en xarxa explicada de manera senzilla](01-teoria-impressio.md) | Què fa un servidor d'impressió, què és una cua, un controlador i una impressora lògica, els sistemes d'impressió de Windows i Linux, els protocols i ports i les eines |
| [Context · La RA5 dins del PR2](00-infraestructura.md) | Quines màquines hi intervenen, quines impressores lògiques has de crear, com es comparteixen entre Windows i Linux i la relació amb les altres RA |
| [a.1 · Imprimir a impressores publicades a l'AD des d'equips del domini](02-a1-impressio-ad.md) | Des d'un equip membre del domini (WC1), trobar una impressora publicada a l'Active Directory, connectar-s'hi i imprimir-hi, i demostrar que el treball passa pel servidor WS1. |
| [a.2 · Imprimir a impressores configurades al servidor CUPS](03-a2-impressio-cups.md) | Imprimir des d'un client (UD1 i, si pot ser, també un Windows) a les impressores del servidor CUPS de US1, i demostrar on arriba el treball. |
| [b.1 · Protocols i ports de la impressió](04-b1-ports-protocols.md) | Identificar quins protocols fa servir cada tram d'impressió del projecte, per quin port, i demostrar-ho amb una ordre o una captura. |
| [c.1 · Eines gràfiques del sistema per gestionar impressores (no web)](05-c1-eines-grafiques.md) | Fer servir i documentar l'eina gràfica pròpia de cada sistema operatiu (no la web de CUPS) per afegir, configurar i gestionar impressores i cues. |
| [d.1 · Configurar les impressores amb la interfície web de CUPS](06-d1-cups-web.md) | Instal·lar CUPS a US1, obrir-ne la interfície web de manera segura i configurar-hi les impressores demanades (PDF i la de l'aula), compartides a la xarxa del grup. |
| [e.1 · Cua d'impressió publicada a l'Active Directory](07-e1-cua-publicada-ad.md) | Instal·lar el rol de servidor d'impressió al WS1, crear les impressores lògiques de l'aula (blanc i negre i color), compartir-les, publicar-les a l'AD i protegir-les amb un grup de seguretat. |
| [e.2 · Compartir una impressora PDF al Windows Server](08-e2-impressora-pdf.md) | Crear al WS1 una impressora lògica que genera PDF sense intervenció de l'usuari, compartir-la a la xarxa i demostrar que un client hi imprimeix i el fitxer apareix al servidor. |
| [g.1 · Imprimir des de Linux a impressores compartides de Windows i gestionar-ne la cua](09-g1-linux-a-windows.md) | Imprimir des de Linux (US1 o UD1) a una impressora compartida pel WS1 i gestionar els treballs i la cua amb ordres i amb eines gràfiques. |
| [h.1 · Afegir una impressora compartida de Linux al Windows Server](10-h1-linux-compartida-windows.md) | Fer que el WS1 faci servir la impressora PDF compartida per CUPS a US1, com a impressora de xarxa, i demostrar que el treball arriba a Linux. |
| [h.2 · Afegir una impressora compartida de Windows al servidor Linux](11-h2-windows-compartida-linux.md) | Afegir al servidor CUPS de US1 la impressora PDF-Compartida del WS1 com a impressora de xarxa (SMB), de manera que els clients Linux la puguin fer servir. |
| [i.1 · Documentar la configuració d'una impressora de CUPS](12-i1-doc-cups.md) | Fer la fitxa d'una impressora gestionada per CUPS a US1 amb totes les dades necessàries perquè un altre tècnic la pugui tornar a crear. |
| [i.2 · Tres configuracions de Windows per a la impressora física de l'aula: AD, CUPS i directa](13-i2-tres-config-windows.md) | Documentar tres maneres de fer servir des de Windows la impressora de l'aula: a través de l'AD (Windows Server), a través de CUPS (Ubuntu) i directament des del client. |
| [g.2 · Assignar una impressora de xarxa per GPO](14-g2-impressora-gpo.md) | Fer que la impressora `Aula-BN` del WS1 arribi sola als equips (o als usuaris) d'una UO mitjançant una GPO, i demostrar-ho en un client que no la tenia. |

## Com fer servir aquesta guia

Comença per la [teoria](01-teoria-impressio.md) i el [context](00-infraestructura.md). Després segueix l'**ordre de treball** del context, que no és el de la rúbrica: primer el WS1 (e.1, e.2), després el client Windows (a.1), després CUPS (d.1, a.2), després la compartició creuada (h.1, h.2, g.1) i al final el desplegament per GPO (g.2). Moltes proves serveixen per a més d'un apartat i la pàgina de cada apartat t'ho diu. Substitueix sempre `X` (número de grup), `grupX.xxx.yyy` i `10.20.0.100` pels valors del teu grup.

## Fonts

- Rúbriques PR2 - M06 (RA5), la versió que teniu aquest curs.
- Enunciat PR2.1 (Fita 1: *Windows Server AD amb cues d'impressió protegides*) i esquemes del PR2.
- Teoria Base 0374 (MP06), RA5 (*Administració de servidors d'impressió*).
- Documentació oficial: Microsoft Learn (*Print and Document Services*, mòdul `PrintManagement`, *RPC connection updates for print in Windows 11*, *Print to file without user intervention*), OpenPrinting CUPS (`lpadmin`, `cupsctl`, `cupsd.conf`), Ubuntu Server (*CUPS print server*) i Red Hat (*Using Samba to print to a Windows print server*).

Les ordres de Linux s'han provat en un Ubuntu 24.04 a part, amb un Samba en lloc de Windows. Les de Windows s'han contrastat amb la documentació oficial. **Res no s'ha provat al laboratori**: comprova-les al teu entorn i fes instantànies abans de les accions de risc.
