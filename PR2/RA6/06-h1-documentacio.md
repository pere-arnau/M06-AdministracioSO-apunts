[M06](../../README.md) › **Projecte 2 (PR2)** › [RA6 · Integració de sistemes](README.md)

[← Anterior: f.1](05-f1-comprovar-serveis.md) · [Inici](README.md) · Següent →

# h.1 · Documentar la configuració dels serveis compartits del PR2

> **Què has de saber:** Fer una fitxa per a cada servei compartit del PR2 (correu, webmail, Jabber, iSCSI, NFS de les còpies, impressió) perquè un altre tècnic el pugui entendre, comprovar i tornar a muntar.

**Què demana la rúbrica:** *Documenta la configuració dels serveis instal·lats en la infraestructura informàtica de l'empresa.* (Proposta PR2: documenta la configuració dels serveis compartits del PR2.)

### Què és

La documentació d'un servei compartit respon a les preguntes que es farà el tècnic que vingui després de tu: **on és**, **qui el fa servir**, **com està configurat**, **per on passa** i **com sé que funciona**. Si no pot respondre-les amb el teu document, li falta alguna cosa.

### Com es fa al PR2

#### Model de fitxa *[FICTÍCIA]*

| Camp | Disc iSCSI del clúster |
|---|---|
| Servidor | TrueNAS del grup · `10.50.X.30` · Green |
| Recurs | Target `iqn.2005-10.org.freenas.ctl:cluster-grupx` · LUN 0 `testimoni` (zvol 5 GiB) · LUN 1 `dades` (zvol 40 GiB) |
| Clients | N1 i N2 (Windows Server 2022 · Orange), autoritzats pel seu IQN |
| Protocol i port | iSCSI · TCP 3260 · sense CHAP (laboratori) |
| Regles del tallafocs | IPFire: forat de la DMZ N1, N2 → 10.50.X.30:3260 |
| Com es connecta | Iniciador iSCSI, connexió persistent |
| Com es comprova | `Get-IscsiSession` i `Get-Disk` als dos nodes; validació d'emmagatzematge del clúster |
| Riscos i millores | Xarxa iSCSI pròpia i CHAP en producció |

Fes el mateix per al **correu** (dominis, comptes, ports, certificat, registres DNS MX i A, quota de les bústies), el **webmail** (URL, nginx, certificat), **Jabber** (domini, port, qui hi té compte), l'**NFS** de les còpies (una línia si no canvia respecte del PR1) i la **impressió** (enllaç a la RA5).

#### Un esquema de qui comparteix què

```mermaid
flowchart LR
  subgraph Orange
    ZEN["Zentyal<br/>correu · Jabber · SOGo"]
    NGX["nginx"]
    N1["Node N1"]
    N2["Node N2"]
  end
  subgraph Green
    TN["TrueNAS del grup<br/>iSCSI"]
    UDG["UDG (Linux)"]
  end
  PC["PC de l'aula (Windows)"] -->|443| NGX --> ZEN
  UDG -->|"993 · 587 · 5222"| ZEN
  N1 -->|3260| TN
  N2 -->|3260| TN
```

#### Treu les dades del sistema

```bash
sudo ss -tlnp                                     # Zentyal: ports en servei
```

```powershell
Get-IscsiSession | Format-List *                  # nodes: sessions iSCSI
Get-IscsiServerTarget | Format-List               # si el target és un Windows Server
```

Del TrueNAS i del Zentyal, una captura de cada pantalla de configuració, retallada i amb una frase que digui què s'hi veu.

### Com es comprova

- Una fitxa per servei, amb tots els camps.
- L'esquema de qui comparteix què.
- Coherència: el que diu la documentació és el que surt a les proves de l'[f.1](05-f1-comprovar-serveis.md).

### Errors habituals

- Documentar només com s'instal·la i no com està configurat.
- Escriure contrasenyes a la documentació (digues on es guarden, no quines són).
- Oblidar les regles del tallafocs: sense elles, el servei no és reproduïble.


---
[← Anterior: f.1](05-f1-comprovar-serveis.md) · [Inici](README.md) · Següent →
