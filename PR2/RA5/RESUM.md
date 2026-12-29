[M06](../../README.md) › **Projecte 2 (PR2)** › [RA5 · Servidors d'impressió](README.md)

# Resum · PR2 · RA5 · Administració de servidors d'impressió

[Inici](README.md)

Aquest resum recull en poques pàgines el que has de saber i fer a la RA5. Tens la teoria completa a la pàgina de [teoria](01-teoria-impressio.md) i el detall de cada apartat a la [wiki](README.md).

## La idea en un paràgraf

Un **servidor d'impressió** rep els treballs dels clients, els guarda en una **cua** i els envia a la impressora. Al PR2 en munteu dos: el **WS1** (Windows Server, rol *Servidor d'impressió*) i **US1** (Linux, **CUPS**). Al WS1 crees **impressores lògiques** (`Aula-BN`, `Aula-Color`, `PDF-Compartida`), les **comparteixes**, les **publiques a l'AD** i les protegeixes amb el grup `G_Impressio`. A US1 configures les impressores amb la **web de CUPS** (port 631). Després **creues**: el WS1 fa servir una impressora de CUPS (IPP) i CUPS fa servir una impressora del WS1 (SMB). Recorda: una impressora **creada** encara no és una impressora **compartida**, **trobada pel client**, **amb permisos** i **documentada**.

## Apartats, què fer i com comprovar-ho

| Apartat | Què has de fer | Comprovació principal |
|---|---|---|
| a.1 | Des de WC1, trobar la impressora a l'AD i imprimir-hi amb un usuari del domini | Cerca al directori · `Get-PrintJob` al WS1 · prova negativa amb un usuari fora del grup |
| a.2 | Des d'UD1, imprimir a una impressora de CUPS | `lp -d` · `lpstat -W completed` a US1 · PDF a `/var/spool/cups-pdf/ANONYMOUS` |
| b.1 | Taula de protocols i ports de **cada tram** del projecte | `ss -tlnp` · `Test-NetConnection -Port` · `tcpdump port 631` |
| c.1 | Eines gràfiques **no web** de cada SO: veure, afegir, configurar i gestionar cues | Captures d'*Administració d'impressió* i de *Configuració → Impressores* |
| d.1 | CUPS a US1, web oberta a la xarxa del grup, `Aula-CUPS` i `PDF` compartides | Captures de la web · `lpstat -t` · pàgina de prova |
| e.1 | Rol al WS1, `Aula-BN` i `Aula-Color` diferenciades, compartides, publicades i protegides | `Get-Printer` · objecte `printQueue` a l'AD · pestanya *Seguretat* |
| e.2 | `PDF-Compartida` amb port de fitxer, compartida | PDF a `C:\Impressions` enviat des de WC1 |
| g.1 | Imprimir des de Linux a la impressora del WS1 i **gestionar la cua** | `lp -H hold`, `cancel`, `lpmove`, `cupsdisable` + eina gràfica |
| g.2 | Assignar `Aula-BN` per GPO als equips d'una UO | El client la té sense haver-la afegit · `gpresult /r` |
| h.1 | Al WS1, afegir la `PDF` de US1 per IPP (`US1-PDF`) | El PDF apareix a US1 |
| h.2 | A US1, afegir la `PDF-Compartida` del WS1 per SMB (`WS1-PDF`) | `lpstat -v` amb `smb://` · el PDF apareix al WS1 |
| i.1 | Fitxa d'una impressora de CUPS | Un company la podria refer amb la fitxa |
| i.2 | Tres configuracions de Windows per a la impressora de l'aula | A l'AD (WS1) · a CUPS (US1) · directa des del client |

## Conceptes clau

| Concepte | En una frase |
|---|---|
| Cua | Llista de treballs que esperen per imprimir-se |
| Gestor de cues (*spooler*) | `spoolsv.exe` a Windows, `cupsd` a Linux |
| Controlador | Tradueix el document al llenguatge de la impressora (PCL, PostScript) |
| Impressora lògica | El nom i la configuració que veuen els usuaris. Pot n'hi haver diverses per a un sol aparell, o cap aparell (PDF) |
| Publicar a l'AD | Crear un objecte `printQueue` perquè els clients la cerquin |
| IPP | Protocol de CUPS, port **631** |
| SMB | Compartició de Windows, port **445** |
| RAW / JetDirect | Del servidor a la impressora, port **9100** |
| Impressora física | L'aparell que imprimeix, amb una IP. No és el mateix que la impressora lògica |
| Port | Diu a on va el treball: TCP/IP, un fitxer o un URI (`ipp://`, `socket://`, `smb://`) |
| Compartir | Fer que un altre equip hi pugui imprimir amb el nom (`\\ws1\Aula-BN`) |
| Grup d'impressió (classe) | Una impressora lògica amb diverses de físiques al darrere: imprimeix la primera que estigui lliure |

## Protocols i ports de cada tram (b.1)

Un treball fa dos trams: del **client al servidor** i del **servidor a la impressora**.

| Tram | Protocol | Port |
|---|---|---|
| WC1 → WS1 | SMB + RPC | 445 · 135 i ports dinàmics |
| UD1 → US1 | IPP | 631 |
| Navegador → web de CUPS | HTTPS | 631 |
| WS1 → US1 (`US1-PDF`) | IPP | 631 |
| US1 → WS1 (`WS1-PDF`) | SMB | 445 |
| Servidor → impressora de l'aula | RAW · IPP | 9100 · 631 |
| Descobrir impressores soles | mDNS | 5353 (UDP) |
| Estat i tòner | SNMP | 161 (UDP) |
| Protocol antic | LPD | 515 |

Es demostra amb `ss -tlnp`, `Test-NetConnection -Port` i una captura amb `tcpdump` mentre imprimeixes.

## Com es fa, pas a pas

**Al WS1 (e.1 i e.2).** (1) Instal·la el rol. (2) Crea el port TCP/IP de la impressora de l'aula. (3) Crea `Aula-BN` i `Aula-Color` amb configuració o permisos **diferents**. (4) Comparteix-les i publica-les. (5) A *Seguretat*, dona **Imprimeix** a `G_Impressio` i treu-lo a *Tothom*. (6) Crea `PDF-Compartida` amb el controlador *Microsoft Print To PDF* i un **port que és un fitxer**, perquè un servidor no pot preguntar on s'ha de desar.

**A US1 (d.1).** (1) Instal·la CUPS i CUPS-PDF i posa el teu usuari al grup `lpadmin`. (2) Obre la web a la xarxa del grup amb `cupsctl`. (3) Afegeix `Aula-CUPS` des de `https://us1…:631`. (4) Marca **Share This Printer** a totes dues: la `PDF` es crea sense compartir.

**Creuar els dos sistemes (h.1, h.2).**

| | Windows fa servir Linux (US1-PDF) | Linux fa servir Windows (WS1-PDF) |
|---|---|---|
| Adreça | `http://us1…:631/printers/PDF` | `smb://usuari:…@GRUPX/ws1…/PDF-Compartida` |
| Cal | *Internet Printing Client* i un controlador **PostScript** | El paquet `smbclient` i un usuari que **només** pot imprimir |
| Compte amb | `PDF` i `pdf` no són el mateix a l'adreça | La cua és *raw*: envia-hi fitxers **PDF**, no `.txt` |

**Repartir-la per GPO (g.2).** WC1 ha de ser a la UO `Equips-Aula`. Crea la GPO i, al WS1, a *Administració d'impressió*: clic dret a `Aula-BN` → *Desplega amb la directiva de grup* → tria la GPO → marca *per equip* → **Afegeix**. Després, `gpupdate /force`, reinicia i comprova-ho amb un usuari normal.

**Les tres configuracions de Windows (i.2).**

| Configuració | Qui gestiona la cua | On es veu el treball |
|---|---|---|
| A l'AD (`Aula-BN`) | WS1 | `Get-PrintJob` al WS1 |
| A CUPS (`Aula-CUPS`) | US1 | `lpstat -W completed` a US1 |
| Directa (port 9100) | El mateix client | A cap servidor |

## Ordres imprescindibles

| Windows (PowerShell) | Linux (CUPS) |
|---|---|
| `Install-WindowsFeature Print-Server -IncludeManagementTools` | `sudo apt install cups printer-driver-cups-pdf smbclient` |
| `Add-PrinterPort` · `Add-Printer` | `lpadmin -p NOM -E -v URI -m MODEL` |
| `Set-Printer -Shared $true -Published $true` | `cupsctl --remote-admin --remote-any --share-printers` |
| `Add-Printer -ConnectionName \\ws1\Aula-BN` | `lp -d NOM fitxer` |
| `Get-PrintJob` · `Remove-PrintJob` | `lpstat -o` · `cancel` · `lpmove` |
| `Out-Printer -Name NOM` | `cupsenable` · `cupsdisable` · `cupsaccept` · `cupsreject` |

## Gestionar la cua des de Linux (g.1)

| Per a… | Ordre |
|---|---|
| Enviar un treball retingut · alliberar-lo | `lp -d WS1-PDF -H hold fitxer.pdf` · `lp -i WS1-PDF-7 -H resume` |
| Cancel·lar · moure a una altra impressora | `cancel WS1-PDF-8` · `lpmove WS1-PDF-9 PDF` |
| Aturar la **sortida** (la cua encara accepta treballs) | `sudo cupsdisable WS1-PDF` |
| Tancar l'**entrada** (no accepta treballs nous) | `sudo cupsreject WS1-PDF` |

A la g.1 també cal fer-ho amb una **eina gràfica**: *Configuració → Impressores* o `system-config-printer`. Al Windows Server, l'eina és `printmanagement.msc` (c.1).

## Errors que costen punts

- Compartir sense **publicar** (no surt a la cerca de l'AD) o publicar sense **protegir** (*Tothom* pot imprimir).
- Fer les proves des del **mateix servidor**: no demostra que la impressora estigui compartida.
- Posar la **web de CUPS** a l'apartat d'eines gràfiques (c.1 demana eines **no web**).
- Imprimir des de Linux però no **gestionar la cua** (g.1).
- Deixar **contrasenyes** visibles a les captures (`printers.conf`, URI `smb://`).

## Si no funciona

| Què veus | Què has de mirar |
|---|---|
| La cerca de l'AD no troba la impressora | Que estigui **publicada** i que WC1 faci servir el DNS del domini |
| *Windows no es pot connectar a la impressora* | Falta el controlador al client: des de *PrintNightmare*, només el pot instal·lar un administrador |
| La web de CUPS no s'obre des d'un altre equip | `cupsctl --remote-any` i el port 631 al tallafoc |
| *Forbidden* a *Administration* | L'usuari no és del grup `lpadmin`, o falta `--remote-admin` |
| El PDF de US1 no és a la teva carpeta | És a `/var/spool/cups-pdf/ANONYMOUS/`, o a la carpeta `PDF` de l'usuari de US1 que es digui igual que tu |
| *The printer or class is not shared* | Falta **Share This Printer** a aquella cua |
| *Filter failed* en imprimir des d'UD1 | Has enviat un `.txt`: envia un PDF |
| `lpinfo -v` no mostra `smb` | Falta el paquet `smbclient` |
| *NT_STATUS_LOGON_FAILURE* · *ACCESS_DENIED* | Usuari o contrasenya incorrectes · falta el permís **Imprimeix** |
| La impressora de la GPO no apareix | WC1 no és a la UO, o no l'has reiniciat |

## Abans de lliurar

- Cada prova té **data i hora** i es veu als **dos costats**: el client que envia i el servidor que rep.
- **a.1 i e.1:** la prova positiva i la **negativa** (un usuari de fora de `G_Impressio` rep *Accés denegat*).
- **b.1:** la taula només amb els trams del **teu** projecte, proves de port i una captura.
- **c.1:** veure, afegir, configurar i gestionar cues, a Windows **i** a Linux.
- **g.2:** WC1 abans i després, i `gpresult`.
- **i.1:** la fitxa amb l'**ordre per tornar a crear** la impressora. **i.2:** un avantatge i un inconvenient de cada configuració.
