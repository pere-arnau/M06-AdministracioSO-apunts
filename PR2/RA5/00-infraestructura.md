[M06](../../README.md) › **Projecte 2 (PR2)** › [RA5 · Servidors d'impressió](README.md)

[← Anterior: Teoria](01-teoria-impressio.md) · [Inici](README.md) · [Següent: a.1 →](02-a1-impressio-ad.md)

# Context · La RA5 dins del PR2: dos servidors d'impressió que es comparteixen impressores

> **Què has de saber:** Quines màquines del PR2 intervenen a la impressió, quines impressores lògiques has de crear, com es comparteixen entre Windows i Linux i com es relaciona la RA5 amb les altres RA.

La RA5 és **nova al PR2**: al PR1 la impressió només s'esmentava a la RA6. Es treballa sobretot a la **Fita 1** (Windows Server amb cues d'impressió protegides i CUPS a Linux), i la **Fita 3** la reprèn per a la documentació.

La idea de tota la RA és muntar **dos servidors d'impressió**, un de Windows i un de Linux, i fer que **cadascun faci servir les impressores de l'altre**.

## Les màquines que hi intervenen

| Màquina | Sistema | Paper a la RA5 |
|---|---|---|
| **WS1** | Windows Server (controlador del domini) | Servidor d'impressió de Windows: rol *Serveis d'impressió i documents*, impressores `Aula-BN`, `Aula-Color` i `PDF-Compartida`, publicades a l'AD |
| **WC1** | Windows 11, membre del domini | Client: troba les impressores a l'AD i hi imprimeix |
| **US1** | Ubuntu Server | Servidor CUPS: impressora `PDF` (CUPS-PDF), la impressora de l'aula i la impressora del WS1 |
| **UD1** | Ubuntu Desktop | Client Linux: imprimeix a CUPS i a les impressores del WS1 i gestiona la cua amb eines gràfiques |
| **Impressora de l'aula** | Impressora de xarxa (al carro d'un grup) | Impressora física compartida per tots els grups. L'adreça te la dona el professorat |

> **Atenció:** substitueix sempre `X` (número de grup), `grupX.xxx.yyy` (domini) i `10.20.0.Z` (impressora de l'aula) pels valors reals del teu grup. Les adreces dels exemples són fictícies.

## Les impressores lògiques que has de tenir

| Impressora lògica | Servidor | Va a… | Compartida amb… | Apartats |
|---|---|---|---|---|
| `Aula-BN` | WS1 | Impressora de l'aula (port TCP/IP, 9100) en blanc i negre | Domini, publicada a l'AD, només el grup de seguretat `G_Impressio` | a.1, e.1, i.2 |
| `Aula-Color` | WS1 | La mateixa impressora, en color | Domini, publicada a l'AD | e.1, i.2 |
| `PDF-Compartida` | WS1 | Fitxer PDF al servidor (Microsoft Print to PDF) | Xarxa (SMB) | e.2, g.1, h.2 |
| `PDF` | US1 | Fitxer PDF a US1 (CUPS-PDF) | Xarxa (IPP) | a.2, d.1, h.1, i.1 |
| `Aula-CUPS` | US1 | Impressora de l'aula (IPP o 9100) | Xarxa (IPP) | a.2, d.1 |
| `WS1-PDF` | US1 | La `PDF-Compartida` del WS1, per SMB | Clients Linux | g.1, h.2 |
| `US1-PDF` | WS1 | La `PDF` de US1, per IPP | Clients Windows | h.1 |

Les impressores PDF fan que **puguis provar-ho tot sense gastar paper** i que les evidències siguin **fitxers concrets**, amb data i hora, que pots ensenyar. La impressora de l'aula serveix per demostrar que també funciona amb paper de debò.

## L'esquema de la RA5

```mermaid
flowchart LR
  subgraph W[Windows]
    WC1[WC1 · Windows 11]
    WS1[WS1 · Windows Server<br/>Aula-BN · Aula-Color<br/>PDF-Compartida · US1-PDF]
  end
  subgraph L[Linux]
    UD1[UD1 · Ubuntu Desktop]
    US1[US1 · CUPS<br/>PDF · Aula-CUPS · WS1-PDF]
  end
  IMP[(Impressora de l'aula<br/>10.20.0.Z)]
  AD[(Active Directory)]
  WC1 -- SMB/RPC --> WS1
  UD1 -- IPP 631 --> US1
  WS1 -- 9100 --> IMP
  US1 -- IPP 631 / 9100 --> IMP
  US1 -- SMB 445 (h.2, g.1) --> WS1
  WS1 -- IPP 631 (h.1) --> US1
  WS1 -. publica .-> AD
  WC1 -. cerca .-> AD
```

## Relació amb les altres RA

- **RA1 (directori):** la RA1 del PR2 també parla d'impressores. La **d.2** assigna una impressora per GPO i l'**e.1** integra les impressores compartides a l'AD. A la RA5 crees la impressora i la publiques; a la RA1 la despleges als usuaris. Les evidències es poden reaprofitar, però a cada RA les has d'explicar des del seu punt de vista.
- **RA6 (integració):** les impressores compartides entre Windows i Linux són recursos compartits en xarxa. Afegeix-les a l'inventari de serveis de la RA6 (d.1) i a les proves de funcionament (f.1).
- **RA4 (accés remot):** la interfície web de CUPS és administració remota. Fes-la servir amb HTTPS i amb un usuari del grup `lpadmin`.

## Ordre de treball recomanat

1. **WS1:** instal·lar el rol, crear `Aula-BN`, `Aula-Color` i `PDF-Compartida`, i compartir-les (e.1, e.2).
2. **WC1:** trobar les impressores a l'AD i imprimir-hi (a.1).
3. **US1:** instal·lar CUPS i CUPS-PDF, obrir la web i crear `PDF` i `Aula-CUPS` (d.1, a.2).
4. **Creuar:** `US1-PDF` al WS1 (h.1) i `WS1-PDF` a US1 (h.2); imprimir-hi des de Linux i gestionar-ne la cua (g.1).
5. **Documentar:** els ports (b.1), les eines gràfiques (c.1), una impressora de CUPS (i.1) i les tres configuracions de Windows (i.2).
