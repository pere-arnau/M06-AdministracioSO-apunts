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

## Ordres imprescindibles

| Windows (PowerShell) | Linux (CUPS) |
|---|---|
| `Install-WindowsFeature Print-Server -IncludeManagementTools` | `sudo apt install cups printer-driver-cups-pdf smbclient` |
| `Add-PrinterPort` · `Add-Printer` | `lpadmin -p NOM -E -v URI -m MODEL` |
| `Set-Printer -Shared $true -Published $true` | `cupsctl --remote-admin --remote-any --share-printers` |
| `Add-Printer -ConnectionName \\ws1\Aula-BN` | `lp -d NOM fitxer` |
| `Get-PrintJob` · `Remove-PrintJob` | `lpstat -o` · `cancel` · `lpmove` |
| `Out-Printer -Name NOM` | `cupsenable` · `cupsdisable` · `cupsaccept` · `cupsreject` |

## Errors que costen punts

- Compartir sense **publicar** (no surt a la cerca de l'AD) o publicar sense **protegir** (*Tothom* pot imprimir).
- Fer les proves des del **mateix servidor**: no demostra que la impressora estigui compartida.
- Posar la **web de CUPS** a l'apartat d'eines gràfiques (c.1 demana eines **no web**).
- Imprimir des de Linux però no **gestionar la cua** (g.1).
- Deixar **contrasenyes** visibles a les captures (`printers.conf`, URI `smb://`).
