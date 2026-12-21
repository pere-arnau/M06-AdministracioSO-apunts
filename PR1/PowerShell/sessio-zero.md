[M06](../../README.md) › **Projecte 1 (PR1)** › **PowerShell** › **Sessió zero**

# Sessió zero de PowerShell · Fitxa de l'alumnat

> **Per a què serveix:** a les demos del PR1 (RA1, RA2, RA3, RA4 i RA6) farem servir moltes ordres de PowerShell. Aquesta fitxa t'ensenya **només el que hi surt**: llegir una ordre, trobar-la, demanar ajuda, triar i filtrar el que mostra i executar un script ja fet. No cal memoritzar res: tindràs la **xuleta de PowerShell** de cada RA.

**On ho faràs:** al teu portàtil amb Windows o a la màquina WC1. Tot el que hi ha fins a l'apartat 9 funciona **sense** ser administrador i **no canvia res** del sistema, excepte la carpeta de pràctiques que crearàs tu.

## 1. Obrir PowerShell i la primera ordre

Botó dret al botó Inici → *Terminal* (o *Windows PowerShell*). Veuràs una cosa com:

```powershell
PS C:\Users\anna>
```

És el **prompt**: et diu que estàs a PowerShell (`PS`) i a quina carpeta. Escriu i prem Enter:

```powershell
hostname
Get-Date
Get-Location
```

**Tres trucs que faràs servir sempre:**

- **Tab** completa el que estàs escrivint. Escriu `Get-Da` i prem Tab. Torna-hi a prémer: et proposa altres opcions.
- **Fletxa amunt** recupera les ordres anteriors.
- **Ctrl + C** atura una ordre que no acaba. `cls` neteja la pantalla.

**E1.** Escriu `Get-NetIPConfiguration` fent servir Tab (escriu només `Get-NetIP` i prem Tab). Quina és la teva adreça IPv4?

## 2. Com es llegeix una ordre: Verb-Nom

Gairebé totes les ordres de PowerShell (es diuen **cmdlets**) tenen la forma **Verb-Nom**:

| Verb | Què vol dir | Exemple del PR1 |
|---|---|---|
| `Get` | consulta, **no canvia res** | `Get-Service` (llista els serveis) |
| `Set` | canvia una cosa que ja existeix | `Set-Service DNS -StartupType Automatic` |
| `New` | crea una cosa nova | `New-ADUser` (crea un usuari) |
| `Add` | afegeix a una cosa que ja existeix | `Add-ADGroupMember` (fica algú en un grup) |
| `Remove` | esborra | `Remove-Item` (esborra un fitxer) |
| `Test` | comprova i respon | `Test-NetConnection` (arriba?) |
| `Install` · `Enable` · `Start` · `Stop` | instal·la · activa · engega · atura | `Start-Service sshd` |

**Regla d'or:** un `Get-` el pots executar sempre sense por. Abans d'un `Set-`, `New-`, `Add-` o `Remove-`, mira com està la cosa amb un `Get-`, i després torna-ho a mirar.

Les ordres **clàssiques** de Windows (`ipconfig`, `hostname`, `ping`, `whoami`, `gpupdate`, `dcdiag`...) també funcionen dins de PowerShell. No tenen forma Verb-Nom i les seves opcions comencen amb `/`.

**E2.** Sense executar-les, digues quines d'aquestes ordres poden canviar alguna cosa: `Get-ADUser`, `New-ADGroup`, `Test-Path`, `Set-DnsClientServerAddress`, `Remove-ADUser`, `Get-SmbShare`.

## 3. Trobar ordres i demanar ajuda

No cal saber el nom exacte d'una ordre: la pots buscar.

```powershell
Get-Command *Service*
Get-Command -Verb Get -Noun Net*
Get-Help Get-Service -Examples
```

- `Get-Command *paraula*` busca ordres que continguin aquella paraula (`*` vol dir «qualsevol text»).
- `Get-Help <ordre> -Examples` mostra exemples d'ús. Si l'ajuda és curta, `Get-Help <ordre> -Online` l'obre al navegador.

**E3.** Troba l'ordre que **llista els processos** (pista: el nom en anglès és *Process*). Executa-la.

**E4.** Amb `Get-Help`, troba un exemple de `Test-NetConnection` que comprovi un **port**.

## 4. Paràmetres i valors

Després de l'ordre van els **paràmetres**, que comencen per `-`, cada un amb el seu valor:

```powershell
Get-Service -Name W32Time
Get-ChildItem -Path C:\Windows -Filter *.exe
Test-NetConnection -ComputerName 8.8.8.8 -Port 53
```

Coses que et trobaràs a les demos:

- **Valor amb espais → entre cometes:** `-InterfaceAlias "Ethernet 2"`. Sense cometes, PowerShell creu que `2` és un altre paràmetre.
- **Paràmetres sense valor** (interruptors): `-Recurse`, `-Force`, `-Restart`. Només per posar-los, ja s'activen.
- **Valor sense paràmetre** (posicional): `Get-Service W32Time` és el mateix que `Get-Service -Name W32Time`.
- **Diversos valors → separats per comes:** `Get-Service W32Time, Dnscache`.
- **`< >` i `X`** a les demos volen dir «posa-hi el teu valor»: `192.168.6X.10` per al grup 3 és `192.168.63.10`.

**E5.** Mostra només els serveis `W32Time` i `Dnscache` amb una sola ordre.

**E6.** Llista els fitxers `.log` de `C:\Windows` (sense subcarpetes).

## 5. Objectes: les columnes que no veus

PowerShell no torna text, torna **objectes** amb **propietats**. A la pantalla només en veus unes quantes. Per veure-les totes:

```powershell
Get-Service W32Time | Get-Member
Get-Service W32Time | Format-List *
```

I per triar les que vols:

```powershell
Get-Service | Select-Object Name, Status, StartType
Get-NetAdapter | Format-Table Name, Status, MacAddress
Get-NetIPConfiguration | Format-List InterfaceAlias, IPv4Address, DNSServer
```

- `Select-Object` es queda amb les propietats que dius.
- `Format-Table` les mostra en taula; `Format-List` les mostra una sota l'altra (millor quan són llargues).

**E7.** Mostra el nom, l'estat i la MAC dels teus adaptadors de xarxa en forma de taula.

## 6. La canonada `|`: de tros en tros

El símbol `|` passa el resultat d'una ordre a la següent. Les ordres llargues de les demos són sempre **trossos curts enganxats**:

```powershell
Get-Service | Where-Object Status -eq Running | Sort-Object Name | Select-Object -First 5 Name, Status
```

Es llegeix d'esquerra a dreta: *agafa tots els serveis* → *deixa només els que estan en marxa* → *ordena'ls pel nom* → *mostra'n els 5 primers, amb el nom i l'estat*.

**Truc per entendre una ordre llarga:** executa només el primer tros, després els dos primers, després els tres... i mira què canvia.

Els filtres de `Where-Object` que surten al PR1:

| Operador | Vol dir | Exemple |
|---|---|---|
| `-eq` | és igual a | `Where-Object Status -eq Running` |
| `-ne` | és diferent de | `Where-Object Status -ne Running` |
| `-like` | s'assembla (amb `*`) | `Where-Object Name -like "*Net*"` |
| `-match` | conté (`\|` = «o») | `Where-Object Message -match "DNS\|Netlogon"` |

**E8.** Llista els serveis **aturats** ordenats pel nom.

**E9.** Llista els processos que comencen per `s`, amb el nom i l'Id.

**E10.** Explica en una frase què fa, tros a tros: `Get-Process | Sort-Object WS -Descending | Select-Object -First 3 Name, WS`.

## 7. Variables i parèntesis

Una **variable** guarda un resultat per fer-lo servir després. Comença per `$`:

```powershell
$xarxa = Get-NetIPConfiguration
$xarxa
$xarxa.IPv4Address
$env:COMPUTERNAME
$env:USERPROFILE
```

- `$variable.Propietat` llegeix una sola propietat.
- `$env:...` són variables de Windows: `$env:USERPROFILE` és la teva carpeta d'usuari.
- El que va **entre parèntesis s'executa primer**: `(Get-Date).Year` dona només l'any.

**E11.** Guarda a `$s` el servei `W32Time` i mostra només el seu estat (`$s.Status`).

**E12.** Què mostra `(Get-CimInstance Win32_ComputerSystem).Domain`? I a WC1, quan estigui al domini?

## 8. Ordres de xarxa del PR1

Aquestes les faràs servir a totes les RA. Prova-les al teu portàtil:

```powershell
Get-NetAdapter
Get-NetIPConfiguration
Test-NetConnection 8.8.8.8
Test-NetConnection www.xtec.cat -Port 443
Resolve-DnsName www.xtec.cat
ipconfig /all
```

| Ordre | Equivalent clàssic | Què mira |
|---|---|---|
| `Get-NetIPConfiguration` | `ipconfig` | IP, porta d'enllaç i DNS |
| `Test-NetConnection <equip>` | `ping` | si hi arriba |
| `Test-NetConnection <equip> -Port 445` | `telnet` | si el port està obert (`TcpTestSucceeded : True`) |
| `Resolve-DnsName <nom>` | `nslookup` | què respon el DNS |

**E13.** Comprova si arribes al port 443 de `www.xtec.cat` i digues a quina IP correspon.

## 9. Canviar coses amb seguretat

Ara sí que canviarem coses, però **només a la teva carpeta de pràctiques**:

```powershell
New-Item -ItemType Directory -Path "$env:USERPROFILE\practica-ps"
Set-Location "$env:USERPROFILE\practica-ps"
New-Item -ItemType File -Name notes.txt
Set-Content notes.txt "Primera línia"
Get-Content notes.txt
Get-ChildItem
Remove-Item notes.txt -WhatIf
Remove-Item notes.txt
Get-ChildItem
```

- **`-WhatIf`** diu què faria l'ordre **sense fer-ho**. Fes-lo servir sempre que dubtis.
- Fixa't en el patró: `Get-ChildItem` (com està) → canvi → `Get-ChildItem` (què ha canviat). És el que farem a totes les demos.

**E14.** Crea a la carpeta de pràctiques una subcarpeta `copies` i, a dins, un fitxer `serveis.csv` amb la llista de serveis en marxa: `Get-Service | Where-Object Status -eq Running | Export-Csv copies\serveis.csv -NoTypeInformation`. Obre'l amb el full de càlcul.

## 10. PowerShell com a administrador

Moltes ordres de les demos (crear usuaris, canviar la IP, instal·lar rols) necessiten **administrador**. Botó dret a Inici → *Terminal (administrador)*. El títol de la finestra diu *Administrador*.

Si no ho ets, l'error diu `Access is denied` o *Accés denegat*, o `requires elevation`. No és que l'ordre estigui malament: obre la consola com a administrador.

## 11. Executar un script ja fet

Un **script** és un fitxer `.ps1` amb ordres, una per línia. A les demos tens **scripts ja fets** per a les ordres llargues (en tens la llista a la [portada de PowerShell](README.md#scripts-ja-fets)). La manera de fer-los servir és sempre la mateixa:

1. **Obre'l amb el Bloc de notes** (o VS Code) i llegeix la capçalera: diu què fa, on s'executa i un exemple.
2. **Mira el bloc `param( ... )` del principi:** són els valors que pots canviar (número de grup, domini, usuaris...). No toquis res més.
3. **Executa'l** des de la carpeta on el tens:

```powershell
cd $env:USERPROFILE\Downloads\scripts
powershell -ExecutionPolicy Bypass -File .\PR1-RA1-Comprova-Domini.ps1
powershell -ExecutionPolicy Bypass -File .\PR1-RA1-01-Prepara-Servidor.ps1 -Grup 3 -NomEquip WS1 -WhatIf
```

- `-ExecutionPolicy Bypass` permet executar-lo només aquesta vegada (per defecte Windows bloqueja els scripts baixats).
- Els paràmetres del script s'escriuen igual que els de qualsevol ordre: `-Grup 3`.
- Si el script admet `-WhatIf`, prova'l primer així.

**E15.** Crea amb el Bloc de notes el fitxer `hola.ps1` a la carpeta de pràctiques, amb aquest contingut, i executa'l amb `-Nom` i el teu nom:

```powershell
param([string] $Nom = 'món')
Write-Host "Hola, $Nom! Ets a l'equip $env:COMPUTERNAME"
Get-Date
```

## 12. Llegir els errors

Els errors surten en vermell. No els tanquis: llegeix-ne la **primera línia**.

| Missatge (en anglès o català) | Què vol dir | Què fas |
|---|---|---|
| `is not recognized as the name of a cmdlet` | l'ordre està mal escrita o no és instal·lada | Tab per completar; `Get-Command *paraula*` |
| `A parameter cannot be found that matches` | el paràmetre està mal escrit | `Get-Help <ordre> -Examples` |
| `Access is denied` · `requires elevation` | no ets administrador | consola com a administrador |
| `Cannot find ... / ObjectNotFound` | el nom (usuari, servei, adaptador) no existeix | fes un `Get-` i copia el nom exacte |
| `cannot be loaded because running scripts is disabled` | Windows bloqueja els scripts | `powershell -ExecutionPolicy Bypass -File ...` |

## 13. Repte final: llegir abans d'executar

Aquestes ordres són de la **demo 1 de la RA1**. **No les executis.** Per a cada una, digues el verb, sobre què actua, què fa cada paràmetre i si canvia alguna cosa:

1. `Get-NetAdapter | Format-Table Name, InterfaceDescription, Status, MacAddress`
2. `New-NetIPAddress -InterfaceAlias "Ethernet 2" -IPAddress 192.168.63.10 -PrefixLength 24`
3. `Set-DnsClientServerAddress -InterfaceAlias "Ethernet 2" -ServerAddresses 192.168.63.10`
4. `Rename-Computer -NewName WS1 -Restart`
5. `Install-WindowsFeature AD-Domain-Services, DNS -IncludeManagementTools`
6. `Get-ADDomain | Format-List DNSRoot, NetBIOSName, DomainMode`

## Autoavaluació

Marca el que ja saps fer:

- [ ] Obro PowerShell normal i com a administrador, i sé quin és quin.
- [ ] Faig servir Tab, la fletxa amunt i Ctrl + C.
- [ ] Sé què vol dir Get, Set, New, Add, Remove i Test, i quins canvien coses.
- [ ] Trobo una ordre amb `Get-Command` i n'obtinc exemples amb `Get-Help`.
- [ ] Poso valors amb espais entre cometes.
- [ ] Trio columnes amb `Select-Object` i filtro amb `Where-Object`.
- [ ] Llegeixo una canonada tros a tros.
- [ ] Executo un script ja fet canviant-ne només els paràmetres, i primer amb `-WhatIf`.
- [ ] Llegeixo la primera línia d'un error i sé què he de mirar.

---

[Inici](README.md)
