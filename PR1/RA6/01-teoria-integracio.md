[M06](../../README.md) › **Projecte 1 (PR1)** › [RA6 · Integració de sistemes](README.md)

← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)

# Teoria · La integració de sistemes explicada de manera senzilla

> **Què has de saber:** Què és un escenari heterogeni, què cal perquè els equips s'entenguin, com es comparteixen fitxers amb SMB i NFS, els permisos, els usuaris comuns i altres recursos compartits.


Aquesta pàgina és la **teoria general** de la RA6. No parla encara del projecte: explica els conceptes que després faràs servir a cada apartat. És el mateix que la presentació de classe.

### 1. Què és un escenari heterogeni

Un **escenari heterogeni** és una xarxa on conviuen **sistemes operatius diferents**:

- **Lliures:** Linux (Ubuntu, Debian), TrueNAS, Proxmox…
- **Propietaris:** Windows, Windows Server, macOS…

És el cas **més habitual** a les empreses: servidors Linux, ordinadors amb Windows, mòbils… L'objectiu és que **tots puguin compartir recursos** (fitxers, impressores, usuaris) com si fossin del mateix sistema. Això s'anomena **interoperabilitat**.

Hi ha dues maneres d'organitzar una xarxa:

| | Grup de treball (igualitària) | Domini (centralitzada) |
|---|---|---|
| Organització | Tots els equips són **iguals** | Hi ha un **servidor** que mana |
| Usuaris | Cada equip té **els seus** usuaris | Usuaris **comuns** a tota la xarxa |
| Administració | Equip per equip | Des d'**un sol lloc** |
| Adequada per a… | Xarxes petites (casa, oficina petita) | Empreses i centres educatius |

### 2. Què cal perquè els equips s'entenguin

Abans de compartir res, els equips s'han de **poder comunicar**:

- **Xarxa:** adreces IP de la mateixa xarxa o un encaminador entre elles.
- **Noms:** un **DNS** comú perquè es trobin pel nom.
- **Hora** sincronitzada (sobretot si hi ha Kerberos).
- **Ports** oberts al tallafoc i un **protocol comú** (SMB, NFS…).

Es comprova amb `ping`, `nslookup` i, per a un port concret, `Test-NetConnection -Port 445` (Windows) o `nc -zv equip 445` (Linux).

### 3. SMB i Samba

**SMB** (*Server Message Block*) és el protocol de Windows per compartir **carpetes** i **impressores**. Fa servir el **port 445**.

- A Windows, es comparteix una carpeta des de les seves **Propietats → Compartir**.
- A Linux, el programa **Samba** permet compartir carpetes amb SMB, de manera que els equips Windows les veuen com si fossin d'un Windows.

Una carpeta que acaba amb el signe `$` (per exemple, `Software$`) és **oculta**: no surt a la llista, però s'hi pot entrar si se'n sap el nom.

El mateix recurs es pot fer servir des de sistemes diferents:

| Des de… | Com s'hi accedeix |
|---|---|
| Windows (Explorador) | Escriure `\\servidor\recurs` a la barra d'adreces |
| Windows (ordres) | `net use Z: \\servidor\recurs` connecta una unitat de xarxa |
| Linux (gràfic) | Al gestor de fitxers: `smb://servidor/recurs` |
| Linux (ordres) | `smbclient //servidor/recurs -U usuari` o muntar-lo amb `mount -t cifs` |

### 4. NFS

**NFS** (*Network File System*) és el sistema per compartir carpetes propi de **Linux i Unix**. Fa servir el **port 2049**.

Al servidor, el fitxer `/etc/exports` diu què es comparteix i amb qui:

```text
/dades  192.168.1.0/24(rw)
```

```bash
sudo exportfs -ra                                   # aplica els canvis (servidor)
sudo mount -t nfs servidor:/dades /mnt/dades        # munta la carpeta (client)
```

El servidor decideix **quins equips** hi poden accedir (per adreça IP) i si poden **escriure** (`rw`) o només **llegir** (`ro`). Per muntar-lo cada vegada que arrenca l'equip, s'afegeix a `/etc/fstab`.

### 5. SMB o NFS?

| | SMB | NFS |
|---|---|---|
| Origen | Windows | Linux / Unix |
| Port | 445 | 2049 |
| Qui pot entrar | Es controla per **usuari i contrasenya** | Es controla sobretot per **equip** (adreça IP) |
| Ús típic | Carpetes compartides amb **usuaris** de Windows i Linux | Carpetes entre **servidors** Linux (còpies, màquines virtuals) |

Tots dos es poden fer servir des de Windows i des de Linux.

### 6. Compartir fitxers o compartir discos

Hi ha dues maneres d'oferir emmagatzematge per la xarxa:

- **Compartir fitxers** (**NAS**): el servidor ofereix **carpetes** amb SMB o NFS. Diversos equips hi poden treballar alhora.
- **Compartir blocs** (**SAN**, per exemple **iSCSI**): el servidor ofereix un **disc sencer**. El client el veu com un disc propi i l'ha de formatar. Normalment només el fa servir un equip.

Un **TrueNAS** pot fer les dues coses.

### 7. Permisos dels recursos compartits

Una carpeta compartida de **Windows** té **dos nivells de permisos**:

- **Permisos del recurs compartit:** s'apliquen quan s'hi entra **per la xarxa** (Lectura, Canvi, Control total).
- **Permisos NTFS** (pestanya **Seguretat**): s'apliquen **sempre**, també en local, i són més detallats.

Quan s'hi entra per la xarxa, **guanya el més restrictiu** dels dos. Per exemple: recurs amb Control total i NTFS amb Lectura = **Lectura**.

A **NFS**, la seguretat es basa sobretot en **quins equips** poden muntar la carpeta:

- A `/etc/exports` es posen **només** les adreces que ho necessiten, no tota la xarxa.
- `ro` o `rw`: només lectura o lectura i escriptura.
- **root_squash** (per defecte): el root del client **no** és root al servidor.
- A més, s'apliquen els **permisos de Linux** de la carpeta (propietari, grup i altres).

Cal fer sempre una **prova positiva** (un equip o usuari permès hi entra) i una **negativa** (un de no permès no hi entra).

### 8. Usuaris comuns

Si cada sistema té els seus usuaris, cal crear-los **a tots els equips** i recordar moltes contrasenyes. La solució és una **identitat comuna** per a tota la xarxa:

- Un **domini d'Active Directory**: els equips Linux s'hi uneixen amb **SSSD** (RA1).
- **Kerberos**: l'usuari s'identifica una vegada i accedeix als recursos sense tornar a escriure la contrasenya.

Així, el mateix usuari pot obrir una carpeta SMB des de **Windows** i des de **Linux**.

### 9. Altres recursos compartits

**Impressores:**

- **Windows:** es comparteixen amb **SMB** des de les propietats de la impressora.
- **Linux:** el servei **CUPS** gestiona les impressores i les comparteix amb el protocol **IPP** (port **631**).
- Moltes impressores actuals tenen **xarxa pròpia** i parlen IPP directament.

**Màquines virtuals:** també cal compartir coses entre l'**amfitrió** (el portàtil) i el **convidat** (la màquina virtual):

- **Porta-retalls compartit:** copiar en un sistema i enganxar a l'altre.
- **Carpetes compartides:** una carpeta de l'amfitrió es veu dins de la màquina virtual.

A VirtualBox calen les **Guest Additions** instal·lades al convidat, i es pot configurar perquè sigui **bidireccional** (en tots dos sentits).

### Resum

- Un **escenari heterogeni** barreja sistemes **lliures** i **propietaris** que han de poder treballar junts.
- Primer cal **connectivitat**: xarxa, DNS, hora i ports.
- **SMB** (445) i **Samba** comparteixen carpetes per usuari; **NFS** (2049) les comparteix per equip.
- A Windows guanya el permís **més restrictiu** entre el del recurs i l'NTFS.
- Una **identitat comuna** (domini i Kerberos) permet fer servir el mateix usuari a tot arreu.

La pàgina següent explica com es fa tot això a la **xarxa del PR1**.



---
← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)
