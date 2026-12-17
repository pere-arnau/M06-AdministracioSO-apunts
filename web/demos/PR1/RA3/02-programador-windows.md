# Demo 2 · El Programador de tasques de Windows (eina gràfica) i les seves ordres

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** Eines gràfiques per planificar (lletra G; criteris f i g del currículum)  
    :lucide-clock-3: **Durada aproximada:** 40–50 min  
    :lucide-calendar: **Sessió 1 · Teoria**


!!! warning "Avís"
    Les ordres d'aquesta demo s'han contrastat amb la documentació oficial, però **no s'han provat al laboratori**. Fes-la sencera una vegada abans de la classe, amb el teu portàtil, i apunta qualsevol diferència.

## Valors d'aquesta demo

| Element | Valor de la demo | Comentari |
|---|---|---|
| Màquina Windows | WS1-DEMO (Windows Server 2025) o WC1 (Windows 11) | Sessió d'administrador |
| Carpeta de guions | `C:\Scripts` | Es crea al pas 1 |
| Carpeta de sortida | `C:\Copies` | Hi van els fitxers que genera la tasca |
| Carpeta de tasques | `\PR1\` | Les tasques de la demo queden agrupades i no es barregen amb les del sistema |

## Objectiu

Ensenyar l'**eina gràfica** de planificació de Windows (Programador de tasques), com es fa el mateix amb **ordres** (`schtasks` i PowerShell) i com es comprova que una tasca s'ha executat. Serveix per explicar la lletra G de la rúbrica abans de veure l'eina gràfica de Proxmox (demo 4) i, si l'alumnat ho vol, per programar còpies de WS1.

## Com obrir les eines

- **Programador de tasques:** Inici → escriu *Programador de tasques* (o Win + R → `taskschd.msc`).
- **PowerShell com a administrador:** botó dret a Inici → *Terminal (administrador)*.

### Pas 1 · Preparar el guió que farà la tasca

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell (administrador).

```powershell
New-Item -ItemType Directory -Force C:\Scripts, C:\Copies | Out-Null
Set-Content C:\Scripts\copia-config.ps1 @'
$d = Get-Date -Format "yyyy-MM-dd_HHmm"
Get-Service | Where-Object Status -eq Running | Select-Object Name, StartType | Export-Csv "C:\Copies\serveis_$d.csv" -NoTypeInformation
ipconfig /all > "C:\Copies\xarxa_$d.txt"
'@
Get-Content C:\Scripts\copia-config.ps1
```

<span class="etq etq-fa">Què fa</span> Crea les carpetes `C:\Scripts` i `C:\Copies`, i un guió que desa la llista de serveis en marxa i la configuració de xarxa en dos fitxers amb la data al nom. És un exemple petit de «còpia de configuració».

<span class="etq etq-veure">Què has de veure</span> Les tres línies del guió.

### Pas 2 · Crear la tasca amb l'eina gràfica

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** Programador de tasques.

1. Panell esquerre: botó dret a *Biblioteca del Programador de tasques* → **Carpeta nova…** → `PR1`. Selecciona-la.
2. Panell dret: **Crea una tasca…** (no *Crea una tasca bàsica*: té menys opcions).
3. Pestanya **General**: Nom `CopiaConfig`. Botó **Canvia l'usuari o el grup…** → escriu `SYSTEM` → D'acord. Marca **Executa amb els privilegis més alts**.
4. Pestanya **Desencadenadors** → **Nou…** → *Diàriament*, hora: **d'aquí a 3 minuts**, repeteix cada 1 dia → D'acord.
5. Pestanya **Accions** → **Nova…** → *Inicia un programa*. Programa: `powershell.exe`. Arguments: `-NoProfile -ExecutionPolicy Bypass -File C:\Scripts\copia-config.ps1` → D'acord.
6. Pestanya **Condicions**: desmarca *Inicia la tasca només si l'ordinador està connectat a l'alimentació de CA* (a un portàtil, si no, no s'executaria amb bateria).
7. Pestanya **Configuració**: marca **Executa la tasca tan aviat com sigui possible després que es perdi un inici programat** (és l'equivalent del `Persistent=true` de Linux).
8. **D'acord**.

<span class="etq etq-veure">Què has de veure</span> La tasca `CopiaConfig` a la carpeta `PR1`, estat *Preparat*, i a *Propera hora d'execució*, d'aquí a 3 minuts.

### Pas 3 · Activar l'historial i esperar l'execució

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** Programador de tasques.

Panell dret: **Habilita l'historial de totes les tasques** (si diu *Inhabilita*, ja està activat). Espera els 3 minuts i prem **Actualitza** (F5).

<span class="etq etq-veure">Què has de veure</span> A la tasca, *Hora de l'última execució* = ara i *Resultat de l'última execució* = **L'operació s'ha completat correctament. (0x0)**. A la pestanya **Historial** de sota, els esdeveniments *Tasca iniciada* (100), *Acció iniciada* (200) i *Tasca completada* (102). A `C:\Copies`, els dos fitxers.

<span class="etq etq-falla">Si no surt</span> Resultat `0x1`: error del guió (obre'l i prova'l a mà a PowerShell); la tasca no s'executa: revisa l'hora del desencadenador i la pestanya *Condicions*.

### Pas 4 · La mateixa tasca amb schtasks

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell (administrador).

```powershell
schtasks /Create /TN "PR1\CopiaConfig2" /SC WEEKLY /D FRI /ST 20:00 /RU SYSTEM /RL HIGHEST /TR "powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\Scripts\copia-config.ps1"
schtasks /Query /TN "PR1\CopiaConfig2" /V /FO LIST | Select-String "Nom de la tasca|Propera|Estat|Executa com"
schtasks /Run /TN "PR1\CopiaConfig2"
```

<span class="etq etq-fa">Què fa</span> Crea una tasca setmanal (divendres a les 20:00) com a SYSTEM; en mostra els detalls; i l'executa **ara**, sense esperar, per provar-la. (Si el Windows és en anglès, els camps es diuen *TaskName*, *Next Run Time*, *Status*, *Run As User*.)

<span class="etq etq-veure">Què has de veure</span> `CORRECTE: s'ha creat correctament la tasca programada` (o *SUCCESS*), la propera execució divendres a les 20:00, i dos fitxers nous a `C:\Copies`.

### Pas 5 · La mateixa tasca amb PowerShell

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell (administrador).

```powershell
$accio = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -File C:\Scripts\copia-config.ps1"
$quan  = New-ScheduledTaskTrigger -Daily -At 19:30
Register-ScheduledTask -TaskName "CopiaConfig3" -TaskPath "\PR1\" -Action $accio -Trigger $quan -User "SYSTEM" -RunLevel Highest
Get-ScheduledTask -TaskPath "\PR1\" | Get-ScheduledTaskInfo | Select-Object TaskName, LastRunTime, LastTaskResult, NextRunTime
```

<span class="etq etq-fa">Què fa</span> Defineix l'**acció** (què) i el **desencadenador** (quan), registra la tasca i llista les tres tasques de la carpeta amb l'última execució, el resultat (0 = correcte) i la propera.

<span class="etq etq-veure">Què has de veure</span> Les tres tasques; `CopiaConfig` amb `LastTaskResult` = 0.

Fes notar el paral·lelisme amb Linux: **acció = `.service`**, **desencadenador = `.timer`**.

### Pas 6 · Seguretat i neteja

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell (administrador).

```powershell
(Get-Acl C:\Scripts).Access | Select-Object IdentityReference, FileSystemRights
Get-ScheduledTask -TaskPath "\PR1\" | Unregister-ScheduledTask -Confirm:$false
Remove-Item -Recurse -Force C:\Scripts, C:\Copies
```

<span class="etq etq-fa">Què fa</span> Mostra qui pot escriure a la carpeta del guió (una tasca que s'executa com a SYSTEM amb un guió que qualsevol usuari pot modificar és un forat de seguretat: els *Usuaris* no hi haurien de tenir *Modify*); després esborra les tasques i les carpetes de la demo.

<span class="etq etq-veure">Què has de veure</span> A la llista de permisos, *Usuaris* (BUILTIN\Users) només amb lectura i execució; després, la carpeta `PR1` buida.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. Existeixen `C:\Scripts\copia-config.ps1` i `C:\Copies` → si no, pas 1.
2. `CopiaConfig` amb resultat 0x0 i fitxers a `C:\Copies` → si no, passos 2 i 3.
3. `schtasks /Query` mostra `CopiaConfig2` → si no, pas 4.
4. `Get-ScheduledTaskInfo` llista les tres tasques → si no, pas 5.
5. Carpeta `PR1` buida al final → pas 6.
