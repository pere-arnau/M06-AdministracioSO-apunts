# Demo 4 · Distribuir programari amb una GPO

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** d.2  
    :lucide-clock-3: **Durada aproximada:** 25–30 min

!!! warning "Material de suport per a les classes"
    Aquestes demos són el guió pas a pas que segueix el professorat a l'aula. Les ordres s'han contrastat
    amb la documentació oficial, però **no totes s'han provat encara al laboratori**. Fes servir sempre
    els valors del teu grup i fes una instantània de les màquines abans de les accions de risc.

## Valors d'aquesta demo

Substitueix-los pels del teu laboratori abans de començar. Al text, el que has de canviar va entre `< >` o porta una **X**.

| Element | Valor de la demo | Comentari |
|---|---|---|
| Número de grup (X) | `0` per al laboratori del professor | La Host-Only és **192.168.6X.0** segons l'esquema (X = grup); aquí, 192.168.60.0 |
| Màscara | `/24` (255.255.255.0) | L'esquema admet de /22 a /25: fes servir la que hagis configurat a VirtualBox |
| WS1-DEMO | `192.168.6X.10` | Windows Server 2025, controlador de domini |
| Portàtil (adaptador Host-Only) | `192.168.6X.1` | VirtualBox se la posa quan crea la xarxa Host-Only: **no la facis servir per a cap VM** |
| US1-DEMO | `192.168.6X.11` | Ubuntu Server amb BIND9, gateway i DNS del domini pare. És la mateixa adreça que a les demos de la RA2 (Vagrant) |
| WC1-DEMO | `192.168.6X.20` | Windows 11 Pro/Enterprise |
| UD1-DEMO | `192.168.6X.30` | Ubuntu Desktop |
| Domini | `demo.xxx.yyy` · NetBIOS `DEMO` | *[FICTÍCIA]*: als alumnes, `grupX.xxx.yyy` |
| Administrador del domini | `DEMO\Administrador` | Hereta el nom de l'administrador local de WS1: si el Windows és en anglès, `DEMO\Administrator` |

<span class="etq etq-seguretat">Seguretat del laboratori</span> Tot es fa contra màquines de laboratori en una xarxa Host-Only aïllada, mai contra sistemes aliens ni contra la xarxa del centre. **Fes una instantània de totes les VM abans de començar** (VirtualBox → selecciona la VM → *Instantànies* → *Pren*).

## Com obrir les eines

- **PowerShell com a administrador (Windows):** botó dret al botó Inici → *Terminal (administrador)* o *Windows PowerShell (administrador)*. Si surt el control de comptes d'usuari, *Sí*. El títol de la finestra ha de dir *Administrador*.
- **Consola de Windows (MMC):** tecla Windows + R, escriu el nom de la consola (per exemple `dsa.msc`) i Enter. També des del *Server Manager → Eines*.
- **Terminal d'Ubuntu Desktop:** Ctrl + Alt + T. Les ordres amb `sudo` et demanen la contrasenya del teu usuari.
- **Terminal d'Ubuntu Server (US1):** inicia sessió a la consola de la VM o, des del portàtil amfitrió, `vagrant ssh us1` dins de la carpeta del Vagrantfile.

## Objectiu

Assignar un programari MSI (a l'exemple, el 7-Zip) a un equip del domini, veure com s'instal·la sol en arrencar i explicar la diferència entre assignar i publicar. L'alumnat pot fer servir qualsevol programari, assignat o publicat.

## Què necessites

- WS1-DEMO i WC1-DEMO ja unit al domini (si no, fes primer els passos 1–4 de la demo 5).
- WC1-DEMO dins de la UO `Equips` (pas 3).
- L'instal·lador **MSI x64** del 7-Zip descarregat del web oficial (7-zip.org → *Download* → fila «.msi» de 64 bits).

## Passos

### Pas 1 · Crear la carpeta compartida

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
New-Item -Path C:\Software -ItemType Directory
Copy-Item "$env:USERPROFILE\Downloads\7z*-x64.msi" C:\Software\7z-x64.msi
New-SmbShare -Name 'Software$' -Path C:\Software -ReadAccess "Authenticated Users"
Get-SmbShare
```

<span class="etq etq-fa">Què fa</span> Crea la carpeta, hi copia el MSI amb un nom curt i la comparteix com a `Software$` (el `$` l'amaga de l'explorador de xarxa) **només amb lectura**. Si el Windows és en català o castellà, el grup es diu *Usuaris autenticats*.

<span class="etq etq-grafic">Alternativa gràfica</span> Explorador → botó dret a `C:\Software` → *Propietats → Compartició → Uso compartit avançat*.

<span class="etq etq-veure">Què has de veure</span> `Software$` a la llista amb el camí `C:\Software`.

### Pas 2 · Comprovar que el client hi arriba

<span class="etq etq-maquina">Màquina</span> WC1-DEMO, sessió amb un usuari del domini. **Eina:** Explorador de fitxers.

A la barra d'adreces escriu `\\WS1-DEMO\Software$` i Enter.

<span class="etq etq-veure">Què has de veure</span> El fitxer `7z-x64.msi`. Si l'equip el pot llegir, el podrà instal·lar.

### Pas 3 · Moure WC1-DEMO a la UO Equips

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
Get-ADComputer WC1-DEMO | Move-ADObject -TargetPath "OU=Equips,DC=demo,DC=xxx,DC=yyy"
```

<span class="etq etq-fa">Què fa</span> Mou el compte d'equip del contenidor per defecte *Computers* a la UO on vincularem la GPO (al contenidor *Computers* no s'hi poden vincular GPO).

<span class="etq etq-grafic">Alternativa gràfica</span> `dsa.msc` → *Computers* → arrossega WC1-DEMO a *Equips*.

### Pas 4 · Crear la GPO i afegir-hi el paquet

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** `gpmc.msc`.

1. Botó dret a la UO **Equips** → *Crea un GPO en aquest domini i vincula'l aquí* → `GPO_Software`.
2. Botó dret a `GPO_Software` → *Edita*.
3. *Configuració de l'equip → Directives → Configuració de programari → Instal·lació de programari*.
4. Botó dret → *Nou → Paquet*.
5. Al quadre del nom de fitxer escriu la ruta **UNC** `\\WS1-DEMO\Software$\7z-x64.msi` (no facis servir *Examinar* per anar a `C:\`).
6. Tria **Assignat** → *D'acord*.

<span class="etq etq-veure">Què has de veure</span> El paquet «7-Zip … (x64 edition)» amb estat *Assignat* i l'origen amb la ruta UNC. Explica què passaria amb `C:\Software\...`: el client buscaria el fitxer al seu propi disc.

### Pas 5 · Veure que a l'equip no es pot publicar

<span class="etq etq-maquina">Màquina</span> WS1-DEMO, al mateix editor. Repeteix *Nou → Paquet* amb el mateix fitxer.

<span class="etq etq-veure">Què has de veure</span> Només surten *Assignat* i *Avançat*: **Publicat** no hi és, perquè publicar només és possible a *Configuració d'usuari*. Cancel·la.

### Pas 6 · Aplicar la GPO al client

<span class="etq etq-maquina">Màquina</span> WC1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
gpupdate /force
```

<span class="etq etq-fa">Què fa</span> Demana les directives al DC ara mateix. Les directives d'instal·lació de programari d'equip s'apliquen **en arrencar**, per això respon que cal reiniciar: escriu `S`.

<span class="etq etq-veure">Què has de veure</span> En arrencar, el missatge *Instal·lant programari gestionat 7-Zip…*; després, el 7-Zip al menú Inici.

<span class="etq etq-falla">Si no surt</span> Si després del reinici no s'ha instal·lat, a WC1 executa `gpresult /r /scope computer`: si `GPO_Software` no surt, WC1 no és a la UO Equips (pas 3); si surt, mira l'error al Visor d'esdeveniments (pas 7).

### Pas 7 · Demostrar-ho

<span class="etq etq-maquina">Màquina</span> WC1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
gpresult /r /scope computer
Get-Package | Where-Object Name -like "*7-Zip*"
Get-WinEvent -LogName Application -MaxEvents 50 | Where-Object ProviderName -eq MsiInstaller | Select-Object -First 3 TimeCreated, Message
```

<span class="etq etq-fa">Què fa</span> `gpresult` llista les GPO aplicades a l'equip; `Get-Package` confirma el programa instal·lat; `Get-WinEvent` busca al registre d'aplicacions l'esdeveniment de l'instal·lador.

<span class="etq etq-grafic">Alternativa gràfica</span> *Visor d'esdeveniments → Registres de Windows → Aplicació*, filtra per l'origen *MsiInstaller*.

<span class="etq etq-veure">Què has de veure</span> `GPO_Software` a *Objectes de directiva de grup aplicats*, el 7-Zip a la llista de paquets i un esdeveniment «Installation completed successfully».

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. Carpeta compartida (passos 1–2): `Get-SmbShare` mostra Software$.
2. WC1-DEMO a la UO Equips (pas 3): `Get-ADComputer WC1-DEMO` (DistinguishedName amb OU=Equips).
3. GPO amb el paquet (passos 4–5): a `gpmc.msc`, GPO_Software sota Equips.
4. Programari instal·lat (passos 6–7): `Get-Package *7-Zip*` a WC1.

## Què han d'entendre els alumnes

- Assignar a l'equip = s'instal·la en arrencar. Publicar = només usuaris, instal·lació voluntària.
- Cal un MSI i una ruta UNC que els comptes d'equip puguin llegir.
- La prova és al client, no a la consola de GPO.

## Riscos i mitigació

- La carpeta compartida, només de lectura per als equips: si algú hi pot escriure, pot canviar el MSI per un de maliciós que s'executaria com a SYSTEM a tots els equips.
- Descarregar el MSI només del web oficial i comprovar-ne el hash (`Get-FileHash`).

## Si alguna cosa falla

| Símptoma | Què fer |
|---|---|
| No s'instal·la després del reinici | `gpresult /h C:\gpresult.html` i obre-ho: mira si la GPO s'aplica i l'error |
| Error de ruta a l'esdeveniment | La ruta no és UNC o el client no la pot llegir: torna al pas 2 |
| La GPO no surt a `gpresult` | WC1-DEMO no és dins de la UO Equips: torna al pas 3 |
