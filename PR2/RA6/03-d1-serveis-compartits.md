[M06](../../README.md) › **Projecte 2 (PR2)** › [RA6 · Integració de sistemes](README.md)

[← Anterior: c.1](02-c1-connectivitat-zones.md) · [Inici](README.md) · [Següent: f.1 →](04-f1-comprovar-serveis.md)

# d.1 · Serveis del PR2 que comparteixen recursos i en quin sistema funcionen

> **Què has de saber:** Fer l'inventari dels serveis del PR2 que comparteixen recursos en xarxa (correu, missatgeria, webmail, NFS de les còpies, impressores): en quin sistema funciona cada un, qui el fa servir des de quin sistema, per quin port i per a què serveix.

**Què demana la rúbrica:** *Especifica els serveis (i els sistemes informàtics en què funcionen) que permeten compartir recursos en xarxa mitjançant la infraestructura informàtica de l'empresa. Descriu breument la seva utilitat.* (Al PR2: correu, Jabber i webmail del Zentyal, NFS de les còpies de la BBDD, impressores.)

### Què és

**Compartir un recurs en xarxa** no és només compartir carpetes. Un servidor de correu comparteix les **bústies**; un servidor de missatgeria, les **converses**; un TrueNAS amb NFS, una **carpeta** (les còpies de la BBDD); un servidor d'impressió, una **impressora**. A la RA6 cal saber, per a cada servei, **quin sistema el dona** i **des de quins sistemes s'hi accedeix**, perquè aquesta és la integració: un servei que corre en un Linux i el fan servir clients Windows, o al revés.

La rúbrica demana descriure la utilitat **breument**: una frase clara, no una pàgina copiada.

### Com es fa al PR2

#### Model d'inventari *[FICTÍCIA]*

| Servei | Protocol · port | Servidor (sistema · zona) | Clients (sistema) | Recurs que es comparteix | Utilitat en una frase |
|---|---|---|---|---|---|
| Correu (enviar) | SMTP 25, *submission* 587 | Zentyal 8 (Ubuntu) · Orange | Thunderbird a Windows i a Linux, altres grups | Enviament de missatges | Envia els correus del grup i en rep dels altres |
| Correu (llegir) | IMAPS 993 | Zentyal · Orange | Thunderbird (Windows, Linux) | Les bústies d'1 GB | Cada usuari llegeix la seva bústia des de qualsevol equip |
| Webmail | HTTPS 443 (SOGo, darrere de l'nginx) | Zentyal · Orange, publicat per l'nginx | Navegador de qualsevol sistema | Les mateixes bústies | Llegir el correu sense instal·lar res |
| Missatgeria | XMPP 5222 | Zentyal (Jabber) · Orange | Client XMPP a Windows i a Linux | Converses i presència | Xat entre els membres del grup |
| Còpies de la BBDD | NFS 2049 | TrueNAS del professorat (192.168.1.16) | Servidors Linux i Proxmox del grup | Carpeta `/mnt/NFS/GX` | Guardar les còpies fora de la màquina que les fa |
| Impressió | IPP 631, SMB 445 | CUPS (Ubuntu) i Windows Server | Clients Windows i Linux | Impressores | Imprimir a la impressora de l'aula des de qualsevol sistema (detall a la RA5) |

El que ja vas documentar al PR1 (les carpetes SMB del WS1, l'NFS *BackUps*, VirtualBox) no cal tornar-ho a descriure: n'hi ha prou amb una línia que digui que continua igual.

#### Com trobar-los tots

```bash
# A cada servidor Linux (Zentyal, TrueNAS per SSH)
sudo ss -tlnp            # quins ports escolten i quin programa
```

```powershell
# A cada Windows Server
Get-NetTCPConnection -State Listen | Sort-Object LocalPort | Select-Object LocalPort, OwningProcess -Unique
```

A la sortida del `ss`, mira la columna de l'adreça:

```text
0.0.0.0:993      users:(("dovecot"…      hi pot arribar tothom
127.0.0.1:631    users:(("cupsd"…        només ell mateix: no està compartit
```

Un servei que només escolta a `127.0.0.1` **no va a l'inventari**: cap altre equip no hi pot arribar.

Al Zentyal, el **tauler** (*Dashboard*) i *Mòduls* et diuen quins serveis estan actius. Al TrueNAS, *System → Services*.

### Com es comprova

- La taula completa amb tots els serveis de compartició del PR2, cadascun amb servidor, clients, port i utilitat.
- Per a cada servei, una prova que demostra que existeix (`ss -tlnp`, captura del tauler del Zentyal o del TrueNAS).

### Errors habituals

- Confondre el **servidor** (on corre el servei) amb el **client** (des d'on s'hi accedeix).
- Posar serveis que no comparteixen res (un SSH d'administració, per exemple) o oblidar el correu i la missatgeria perquè «no són carpetes».
- Fer l'inventari de memòria, sense mirar els servidors.
- Copiar la definició de la Viquipèdia en lloc de dir què fa **al vostre projecte**.


---
[← Anterior: c.1](02-c1-connectivitat-zones.md) · [Inici](README.md) · [Següent: f.1 →](04-f1-comprovar-serveis.md)
