[M06](../../README.md) › **Projecte 1 (PR1)** › [RA4 · Administració remota](README.md)

← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)

# Teoria · L'administració remota explicada de manera senzilla

> **Què has de saber:** Per què s'administra a distància, SSH i les claus, l'escriptori remot, les eines de Windows, els ports, el xifratge i els comptes.


Aquesta pàgina és la **teoria general** de la RA4. No parla encara del projecte: explica els conceptes que després faràs servir a cada apartat. És el mateix que la presentació de classe.

### 1. Per què administrar a distància

Els servidors d'una empresa solen ser en un **CPD**, en un armari tancat o al **núvol**, i sovint **no tenen pantalla ni teclat**. L'administrador hi accedeix **des del seu ordinador**, a través de la xarxa:

- Per **no haver-se de desplaçar** fins al servidor.
- Per administrar **molts equips** des d'un sol lloc.
- Per poder resoldre problemes **des de casa** o fora d'horari.

El risc: si l'accés no és **segur**, un atacant també hi pot entrar.

Hi ha dues maneres de treballar a distància:

| | Mode text (terminal) | Mode gràfic (escriptori) |
|---|---|---|
| Què veiem | Una **línia d'ordres** | L'**escriptori** sencer de l'equip remot |
| Eines típiques | **SSH** (Linux, i també Windows) | **RDP** (Windows), **VNC** |
| Consum de xarxa | **Molt poc** | **Més alt** (s'envien imatges) |
| Ideal per a… | Servidors Linux, scripts, automatització | Programes gràfics i usuaris poc tècnics |

### 2. Telnet i SSH

**Telnet** (port 23) va ser el primer protocol per obrir un terminal a distància. El problema és que ho envia tot **en clar**, també la **contrasenya**: qualsevol que escolti la xarxa la pot llegir.

**SSH** (*Secure Shell*, port **22**) fa el mateix però **xifra** tota la comunicació. Avui **només s'ha de fer servir SSH**. A Linux el servidor és **OpenSSH** (`sshd`), i Windows també l'incorpora.

```bash
ssh usuari@192.168.1.10
```

Com es connecta SSH, pas a pas:

1. **Connexió:** el client es connecta al **port 22** del servidor.
2. **Identitat del servidor:** el servidor envia la seva **clau d'equip**. La primera vegada, el client pregunta si hi confiem i la guarda a `~/.ssh/known_hosts`. Si un altre dia canvia, SSH avisa: pot ser un atac.
3. **Xifratge:** client i servidor acorden una **clau secreta** per xifrar la sessió.
4. **Autenticació:** l'usuari demostra qui és amb **contrasenya** o amb una **clau**.
5. **Sessió:** ja tenim el **terminal** del servidor, tot xifrat.

### 3. Les claus SSH

En lloc de la contrasenya, es pot entrar amb un **parell de claus**:

- La **clau privada** es queda al nostre ordinador i **no es dona mai**.
- La **clau pública** es copia al servidor, al fitxer `~/.ssh/authorized_keys`.

```bash
ssh-keygen -t ed25519            # crea el parell de claus
ssh-copy-id usuari@servidor      # copia la clau pública al servidor
```

És **més segur** (no hi ha contrasenya per endevinar) i **més còmode** (no cal escriure-la).

### 4. Assegurar el servidor SSH

La configuració del servidor és al fitxer `/etc/ssh/sshd_config`. Bones pràctiques:

- `PermitRootLogin no`: **root no pot entrar** directament.
- `PasswordAuthentication no`: només s'entra **amb clau** (després d'haver copiat les claus!).
- `AllowUsers`: només poden entrar els usuaris que ho necessiten.

Després de canviar-lo: `sudo systemctl restart ssh`. **Compte:** abans de tancar la sessió, prova l'accés en una **altra finestra**. Si no, et pots quedar fora.

### 5. Copiar fitxers i túnels

SSH no només obre terminals:

| Ordre | Per a què serveix |
|---|---|
| `scp fitxer usuari@servidor:/tmp/` | **Copiar** un fitxer al servidor |
| `sftp usuari@servidor` | **Transferir** fitxers de manera interactiva (també amb FileZilla o WinSCP) |
| `ssh -L 4444:destí:8006 usuari@servidor` | **Túnel**: el port 4444 del nostre PC porta al port 8006 del destí, a través del servidor |

Un **túnel** permet arribar a un servei que no és accessible directament, i el trànsit viatja xifrat.

### 6. Escriptori remot (RDP) i altres eines

L'**Escriptori remot** de Windows fa servir el protocol **RDP** (port **3389**):

- Client a Windows: **Connexió a Escriptori remot** (`mstsc`).
- Client a Linux: **Remmina**.
- Cal **activar-lo** al servidor i decidir **quins usuaris** hi poden entrar.

**NLA** (autenticació a nivell de xarxa): l'usuari s'ha d'identificar **abans** de rebre l'escriptori. És més segur i ha d'estar activada.

A més de les eines del sistema, n'hi ha d'**externes**:

| Eina | Característiques |
|---|---|
| VNC | Protocol obert (port **5900**). Mostra la pantalla de l'equip; funciona a Linux i a Windows |
| Remmina | Client de Linux que es connecta per **RDP**, **VNC** i **SSH** |
| MobaXterm, PuTTY | Clients **SSH** per a Windows |
| AnyDesk, TeamViewer | Accés a través d'Internet sense obrir ports; habituals en suport a usuaris |
| Interfície web | Molts sistemes s'administren amb el navegador (per exemple, **Proxmox** al port **8006**) |

### 7. PowerShell Remoting i RSAT

Per administrar Windows **sense obrir l'escriptori**:

- **PowerShell Remoting** (servei **WinRM**, ports **5985** i **5986**): executa ordres en un altre equip, per exemple `Enter-PSSession -ComputerName WS1`.
- **RSAT** (eines d'administració remota del servidor): instal·la a Windows 11 les **consoles** del servidor (Usuaris i equips de l'AD, DNS, directives de grup…) i les fa servir **a distància**.

Així l'administrador treballa des del seu equip i el servidor no gasta recursos en sessions gràfiques.

### 8. Serveis orientats a sessió

Un servei és **orientat a sessió** si el servidor **recorda** l'usuari entre una petició i la següent: hi ha un inici (autenticació), un estat que dura (directori actual, escriptori obert) i un final. SSH i RDP en són exemples. Un servei **no orientat a sessió** respon cada petició per separat, sense recordar res: per exemple, el DNS.

### 9. Seguretat: ports, xifratge i comptes

Cal saber quin port fa servir cada servei per obrir-lo al tallafoc **només si cal**:

| Protocol | Port | Ús | Xifrat? |
|---|---|---|---|
| Telnet | 23 | Terminal remot | **No** |
| SSH | 22 | Terminal, còpia de fitxers, túnels | **Sí** |
| RDP | 3389 | Escriptori remot de Windows | **Sí** |
| VNC | 5900 | Escriptori remot | Depèn de la configuració |
| WinRM | 5985 / 5986 | PowerShell Remoting | 5986 amb TLS |
| HTTPS (web) | 443, 8006… | Interfícies web d'administració | **Sí** |

**Xifrar** és transformar les dades perquè només les pugui llegir qui té la **clau**:

- **Xifratge simètric:** la mateixa clau xifra i desxifra. És ràpid i s'utilitza per a la sessió.
- **Xifratge asimètric:** una clau **pública** i una **privada**. S'utilitza per identificar-se i per acordar la clau de la sessió.

SSH, RDP i HTTPS **combinen** els dos tipus. Per comprovar si un protocol va xifrat, es pot **capturar el trànsit** amb **Wireshark**.

Qui pot entrar a distància?

- **Comptes nominals:** un usuari per persona, mai un usuari compartit. Així se sap **qui ha fet cada cosa**.
- **Mínim privilegi:** cada usuari té només els permisos que necessita.
- Els administradors entren amb el seu usuari i fan servir `sudo` o l'elevació quan cal.
- Cal **revisar els registres** d'accés: `/var/log/auth.log` (Linux) i el Visor d'esdeveniments (Windows).

### Resum

- L'administració remota permet gestionar servidors **sense ser-hi davant**.
- **SSH** (port 22) és el terminal remot segur; millor amb **claus** i sense accés de root.
- **RDP** (port 3389) dona l'escriptori de Windows; **NLA** n'augmenta la seguretat.
- **PowerShell Remoting** i **RSAT** administren Windows a distància sense escriptori.
- Cal **xifrar**, fer servir **comptes nominals** i obrir **només els ports necessaris**.

La pàgina següent explica com es fa tot això a la **xarxa del PR1**.



---
← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)
