# Demo 3 · Estructura del domini: UO, AGDLP, GPO i cerques

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** a.1 · b.1 · f.1  
    :lucide-clock-3: **Durada aproximada:** 35–45 min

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

Dissenyar en directe una estructura petita d'empresa, crear-la amb PowerShell i comprovar-la amb cerques, perquè l'alumnat vegi la diferència entre UO i grup i el sentit d'AGDLP.

## Què necessites

- WS1-DEMO promogut, sessió com a DEMO\Administrador.
- Pissarra per dibuixar el disseny abans de crear res.

## Passos

### Pas 1 · Dissenyar a la pissarra

<span class="etq etq-maquina">Màquina</span> Pissarra. Dibuixa amb la classe:

- UO: `Equips`, `Personal`, `Grups`.
- Grups: `GG_Tecnics` (global) i `DL_Dades_RW` (domain local).
- Usuaris: `Anna Puig` (apuig) i `Biel Soler` (bsoler) *[FICTÍCIA]*.
- Recurs: carpeta `C:\Dades` amb permís de modificació per a DL_Dades_RW.

<span class="etq etq-veure">Què has de veure</span> L'alumnat proposa noms i decideix on va cada objecte abans de tocar el servidor.

### Pas 2 · Crear les UO

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
New-ADOrganizationalUnit -Name Equips   -Path "DC=demo,DC=xxx,DC=yyy"
New-ADOrganizationalUnit -Name Personal -Path "DC=demo,DC=xxx,DC=yyy"
New-ADOrganizationalUnit -Name Grups    -Path "DC=demo,DC=xxx,DC=yyy"
dsa.msc
```

<span class="etq etq-fa">Què fa</span> Crea les tres UO a l'arrel del domini (el `-Path` és el DN del domini) i obre la consola *Usuaris i equips de l'Active Directory*.

<span class="etq etq-grafic">Alternativa gràfica</span> A `dsa.msc`, botó dret a `demo.xxx.yyy` → *Nou → Unitat organitzativa*.

<span class="etq etq-veure">Què has de veure</span> Les tres UO a la consola. A *Visualitza → Característiques avançades*, propietats d'una UO → pestanya *Objecte*: «Protegeix l'objecte contra supressió accidental» marcat.

### Pas 3 · Crear els usuaris sense escriure la contrasenya

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
$pw = Read-Host -AsSecureString "Contrasenya inicial"
New-ADUser -Name "Anna Puig" -SamAccountName apuig -UserPrincipalName apuig@demo.xxx.yyy -Path "OU=Personal,DC=demo,DC=xxx,DC=yyy" -AccountPassword $pw -Enabled $true
New-ADUser -Name "Biel Soler" -SamAccountName bsoler -UserPrincipalName bsoler@demo.xxx.yyy -Path "OU=Personal,DC=demo,DC=xxx,DC=yyy" -AccountPassword $pw -Enabled $true
Get-ADUser -Filter * -SearchBase "OU=Personal,DC=demo,DC=xxx,DC=yyy" | Select-Object Name, SamAccountName, Enabled
```

<span class="etq etq-fa">Què fa</span> `Read-Host -AsSecureString` demana la contrasenya amb asteriscs i la desa xifrada a la variable `$pw`; no queda a la pantalla ni a l'historial. `New-ADUser` crea cada usuari a la UO Personal i l'habilita.

<span class="etq etq-grafic">Alternativa gràfica</span> A `dsa.msc`, botó dret a *Personal → Nou → Usuari*.

<span class="etq etq-veure">Què has de veure</span> Els dos usuaris amb `Enabled : True`.

### Pas 4 · Crear els grups i aplicar AGDLP

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
New-ADGroup -Name GG_Tecnics  -GroupScope Global      -GroupCategory Security -Path "OU=Grups,DC=demo,DC=xxx,DC=yyy"
New-ADGroup -Name DL_Dades_RW -GroupScope DomainLocal -GroupCategory Security -Path "OU=Grups,DC=demo,DC=xxx,DC=yyy"
Add-ADGroupMember -Identity GG_Tecnics  -Members apuig, bsoler
Add-ADGroupMember -Identity DL_Dades_RW -Members GG_Tecnics
Get-ADGroupMember DL_Dades_RW
```

<span class="etq etq-fa">Què fa</span> Crea un grup global (agrupa persones) i un de domain local (representa un permís); posa els usuaris al global i el global dins del domain local: **A → G → DL**.

<span class="etq etq-veure">Què has de veure</span> `Get-ADGroupMember DL_Dades_RW` mostra **GG_Tecnics**, no els usuaris.

### Pas 5 · Donar el permís (la P d'AGDLP)

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
New-Item -Path C:\Dades -ItemType Directory
icacls C:\Dades /grant "DEMO\DL_Dades_RW:(OI)(CI)M"
icacls C:\Dades
```

<span class="etq etq-fa">Què fa</span> Crea la carpeta i dona **Modificar** (`M`) al grup domain local, heretable a fitxers (`OI`) i subcarpetes (`CI`).

<span class="etq etq-grafic">Alternativa gràfica</span> Explorador → botó dret a `C:\Dades` → *Propietats → Seguretat → Edita → Afegeix → DL_Dades_RW → Modificar*.

<span class="etq etq-veure">Què has de veure</span> A la llista de permisos hi ha **grups**, cap usuari. Pregunta: «arriba una tècnica nova, què has de tocar?» (només GG_Tecnics).

### Pas 6 · Crear i vincular una GPO

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** consola *Administració de directives de grup* (Windows + R → `gpmc.msc`).

1. Desplega *Bosc → Dominis → demo.xxx.yyy*.
2. Botó dret a la UO **Personal** → *Crea un GPO en aquest domini i vincula'l aquí* → nom `GPO_Personal`.
3. Botó dret a `GPO_Personal` → *Edita* → *Configuració d'usuari → Directives → Plantilles administratives → Tauler de control → Personalització* → *Força un estalvi de pantalla específic* / *Temps d'espera de l'estalvi de pantalla* → *Habilitat*, 300 segons.
4. Tanca l'editor i selecciona la GPO: pestanya *Abast*.

Equivalent en PowerShell per crear i vincular:

```powershell
New-GPO -Name GPO_Personal | New-GPLink -Target "OU=Personal,DC=demo,DC=xxx,DC=yyy"
```

<span class="etq etq-veure">Què has de veure</span> La GPO penjant de la UO Personal i, a *Abast → Filtratge de seguretat*, *Usuaris autenticats*. S'aplicarà quan apuig o bsoler iniciïn sessió en un equip del domini (demo 5).

### Pas 7 · Les tres cerques de f.1

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell.

```powershell
# i) Administradors del domini (SID acabat en -512, funciona en qualsevol idioma)
Get-ADGroupMember -Identity ((Get-ADDomain).DomainSID.Value + "-512") | Select-Object Name, SamAccountName
# ii) Grups creats per a l'empresa
Get-ADGroup -Filter * -SearchBase "OU=Grups,DC=demo,DC=xxx,DC=yyy" | Select-Object Name, GroupScope
# iii) Equips membres del domini
Get-ADComputer -Filter * -Properties OperatingSystem | Select-Object Name, OperatingSystem
```

<span class="etq etq-fa">Què fa</span> I) agafa el SID del domini i hi afegeix -512 (Domain Admins); ii) llista els grups només dins de la UO Grups (`-SearchBase`); iii) llista tots els equips amb el sistema operatiu.

<span class="etq etq-grafic">Alternativa gràfica</span> `dsa.msc` → botó dret al domini → *Cerca* → *Cerca: Grups / Equips*.

<span class="etq etq-veure">Què has de veure</span> I) Administrator; ii) GG_Tecnics i DL_Dades_RW; iii) WS1-DEMO (i WC1-DEMO si ja està unit).

### Pas 8 · Canviar el filtre en directe

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell.

```powershell
Get-ADComputer -Filter 'OperatingSystem -like "*Server*"' -Properties OperatingSystem | Select-Object Name, OperatingSystem
```

<span class="etq etq-fa">Què fa</span> El filtre només deixa passar els equips amb «Server» al sistema operatiu.

<span class="etq etq-veure">Què has de veure</span> Només WS1-DEMO. Demana a un alumne que el modifiqui perquè surtin només els Windows 11.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. UO creades (pas 2): `Get-ADOrganizationalUnit -Filter * | Select Name`.
2. Usuaris creats (pas 3): `Get-ADUser apuig`.
3. AGDLP fet (passos 4–5): `Get-ADGroupMember DL_Dades_RW` mostra GG_Tecnics i `icacls C:\Dades` el grup DL.
4. GPO vinculada (pas 6): a `gpmc.msc`, GPO_Personal sota Personal.

## Què han d'entendre els alumnes

- UO = organitzar, delegar i vincular GPO. Grup = donar permisos.
- AGDLP: un usuari nou només s'ha d'afegir al seu grup global.
- Les cerques amb SID funcionen en qualsevol idioma.
- L'inventari d'a.1 ha de sortir de l'AD real, no d'una taula copiada.

## Riscos i mitigació

- Permisos sempre a grups, mai a usuaris.
- Comptes nominals; el grup Domain Admins amb el mínim de membres (cerca i del pas 7).
- Contrasenyes amb `Read-Host -AsSecureString`, mai escrites en guions.

## Si alguna cosa falla

| Símptoma | Què fer |
|---|---|
| `New-ADUser` diu que la contrasenya no compleix els requisits | Mínim 7 caràcters amb majúscula, minúscula i número; torna a executar la línia de `$pw` |
| `icacls` no troba el grup | Escriu-lo amb el prefix NetBIOS: `DEMO\DL_Dades_RW` |
| La GPO no s'aplica | Comprova que està vinculada a la UO on hi ha l'usuari i que és una directiva d'usuari |
