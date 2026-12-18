[M06](../../README.md) › **Projecte 2 (PR2)** › [RA5 · Servidors d'impressió](README.md)

← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)

# Teoria · La impressió en xarxa explicada de manera senzilla

> **Què has de saber:** Què fa un servidor d'impressió, què és una cua, un controlador i una impressora lògica, quins sistemes d'impressió fan servir Windows i Linux, per quins protocols i ports viatja un treball i amb quines eines es gestiona.

Aquesta pàgina és la **teoria general** de la RA5. Encara no parla del projecte: explica els conceptes que després faràs servir a cada apartat.

### 1. Per què un servidor d'impressió

En una oficina petita, cada ordinador pot enviar directament a la impressora. Quan hi ha moltes persones, això dona problemes: cal instal·lar el controlador a cada equip, ningú no sap qui imprimeix què i, si la impressora canvia d'adreça, s'han de tornar a configurar tots els equips.

Un **servidor d'impressió** fa d'intermediari: els clients envien els treballs al servidor, i el servidor els guarda en una **cua** i els passa a la impressora un per un. Així s'aconsegueix:

- **Un sol lloc per administrar:** el controlador, els permisos i la configuració es canvien al servidor.
- **Control:** se sap qui imprimeix, es poden aturar, reordenar o cancel·lar treballs, i es pot limitar qui hi té accés.
- **Desplegament fàcil:** els clients troben la impressora al directori (AD) o la reben per GPO.

### 2. Impressora física i impressora lògica

Són dues coses diferents, i convé no barrejar-les:

| | Impressora **física** | Impressora **lògica** (cua) |
|---|---|---|
| Què és | L'aparell que posa tinta al paper | El nom que veuen els usuaris i la cua de treballs |
| On és | A l'aula, amb una IP | Al servidor (WS1, US1) |
| Exemple | La làser de l'aula, `10.20.0.100` | `Aula-BN`, `Aula-Color`, `PDF-Compartida` |

Una sola impressora física pot tenir **diverses impressores lògiques**, cadascuna amb una configuració diferent (blanc i negre i color, a doble cara, amb prioritat més alta per als professors…). També hi ha impressores lògiques que **no tenen cap aparell al darrere**: la impressora PDF genera un fitxer en lloc d'un paper. Això és el que vol dir el criteri *«crea i classifica impressores lògiques»*.

Hi ha un cas especial: el **grup d'impressió**. És una sola impressora lògica que té **diverses impressores físiques** al darrere. El treball va a la primera impressora que estigui lliure. A CUPS s'anomena **classe** (`lpadmin -p Aula-1 -c Aula-Grup`) i a Windows, **grup d'impressores** (*Ports → Habilita l'agrupació d'impressores*). Al PR2 només hi ha una impressora a l'aula, així que no se n'avalua cap, però és bo que el reconeguis.

### 3. Les peces d'un sistema d'impressió

| Peça | Què fa | A Windows | A Linux (CUPS) |
|---|---|---|---|
| **Cua** | Guarda els treballs pendents | Cua d'impressió | Cua (*queue*) |
| **Gestor de cues** (*spooler*) | Rep els treballs i els envia en ordre | Servei *Print Spooler* (`spoolsv.exe`) | Servei `cups` (`cupsd`) |
| **Controlador** (*driver*) | Converteix el document al llenguatge de la impressora (PCL, PostScript…) | Controlador de tipus 3 o 4 | PPD o IPP Everywhere (sense controlador) |
| **Port** | Diu a on s'envia el treball | Port TCP/IP estàndard, port local (fitxer)… | URI del dispositiu: `ipp://`, `socket://`, `smb://` |

Al llarg de la RA5 veuràs sempre aquestes quatre peces.

### 4. Els dos sistemes d'impressió del projecte

**Windows Server: Serveis d'impressió i documents.** És un rol de Windows Server. La consola gràfica és **Administració d'impressió** (`printmanagement.msc`). Les impressores es poden **compartir** per la xarxa (SMB) i **publicar** a l'Active Directory, perquè els clients del domini les trobin fent una cerca.

**Linux: CUPS** (*Common UNIX Printing System*). És el sistema d'impressió estàndard de Linux i macOS. Té tres maneres de treballar:

- Una **interfície web** al port 631 (`https://servidor:631`).
- Les **ordres** `lp`, `lpstat`, `lpadmin`, `cancel`…
- Eines **gràfiques** de l'escriptori, com *Configuració → Impressores* a Ubuntu o `system-config-printer`.

CUPS parla **IPP** de manera nativa. També pot compartir les seves impressores amb Windows, i fer servir impressores compartides per Windows a través del protocol **SMB** de Samba.

### 5. Protocols i ports

Un treball d'impressió fa dos trams: del **client al servidor** i del **servidor a la impressora**. Cada tram pot anar per un protocol diferent.

| Protocol | Port | Per a què serveix al projecte |
|---|---|---|
| **IPP** (Internet Printing Protocol) | 631/TCP | Clients → CUPS, i la interfície web de CUPS. Amb TLS es diu **IPPS** i fa servir el mateix port |
| **SMB** | 445/TCP | Clients Windows → impressora compartida del WS1, i CUPS → impressora del WS1 |
| **RPC** | 135/TCP + ports dinàmics (49152–65535) | Windows 11 parla amb el servidor d'impressió per RPC sobre TCP (des de la versió 22H2) |
| **RAW / JetDirect** | 9100/TCP | Servidor → impressora física («port TCP/IP estàndard») |
| **LPD/LPR** | 515/TCP | Protocol antic que encara accepten moltes impressores |
| **mDNS / DNS-SD** | 5353/UDP | Descobriment automàtic d'impressores a la xarxa local |
| **SNMP** | 161/UDP | El servidor pregunta a la impressora l'estat, el tòner i el paper |
| **WSD** | 3702/UDP, 5357/TCP | Descobriment d'impressores de Windows (*Web Services for Devices*) |

### 6. Seguretat bàsica

- **Permisos:** a Windows, la pestanya *Seguretat* de la impressora diu qui pot *imprimir*, *gestionar documents* o *gestionar la impressora*. A CUPS, les seccions `<Location>` de `cupsd.conf` diuen des d'on es pot entrar a la web i a l'administració.
- **Controladors:** des de les vulnerabilitats *PrintNightmare* (2021), Windows només deixa instal·lar controladors d'un servidor als **administradors**. Per això, abans que un usuari normal es connecti a una impressora compartida, cal que el controlador ja sigui al client.
- **Ports oberts:** obre només els ports que facis servir, i només cap a la xarxa del grup.

### 7. Ordres i eines que faràs servir

| Tasca | Windows (PowerShell) | Linux (CUPS) |
|---|---|---|
| Llistar impressores | `Get-Printer` | `lpstat -p -d` |
| Afegir una impressora | `Add-PrinterPort` + `Add-Printer` | `lpadmin -p NOM -E -v URI -m MODEL` |
| Compartir / publicar | `Set-Printer -Shared $true -Published $true` | `lpadmin -p NOM -o printer-is-shared=true` |
| Imprimir | `Out-Printer -Name NOM` | `lp -d NOM fitxer` |
| Veure la cua | `Get-PrintJob -PrinterName NOM` | `lpstat -o` · `lpq -P NOM` |
| Cancel·lar un treball | `Remove-PrintJob` | `cancel ID` |
| Eina gràfica | *Administració d'impressió*, *Configuració → Impressores* | *Configuració → Impressores*, `system-config-printer` |

### Per saber-ne més

- Microsoft Learn: *Print and Document Services overview*, mòdul `PrintManagement` de PowerShell.
- OpenPrinting: *CUPS Documentation* (`lpadmin`, `cupsd.conf`, *Printer Sharing*).
- Ubuntu Server: *Install and configure a CUPS print server*.
