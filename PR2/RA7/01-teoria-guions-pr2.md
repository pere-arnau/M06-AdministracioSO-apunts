[M06](../../README.md) › **Projecte 2 (PR2)** › [RA7 · Guions](README.md)

← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)

# Teoria · Guions de PowerShell: llenguatge, finestres, errors i portabilitat

> **Què has de saber:** Per què es fan guions, com funciona PowerShell (cmdlets, objectes i canonada), les estructures del llenguatge, com s'executa un guió amb seguretat, com es fa una finestra amb Windows Forms, com es gestionen els errors, què canvia entre un guió interactiu i un de no interactiu, i què vol dir que un guió sigui portable.

Al PR1 no hi havia RA7: aquesta és la primera vegada que treballes els guions com a resultat d'aprenentatge. La teoria comença pel principi.

### 1. Per què fer guions

Un **guió** (*script*) és un fitxer de text amb ordres que s'executen una darrere l'altra. Si una tasca d'administració es fa més d'una vegada, un guió la fa **sempre igual**, **més de pressa** i **deixa constància** de com es fa. Al PR2 en faràs de dos tipus:

- **Amb finestra** (Windows Forms): per a una persona que no vol escriure ordres (un tècnic que dona d'alta usuaris).
- **Sense finestra** (no interactius): per executar-los sols, des d'una tasca programada.

### 2. PowerShell: ordres que treballen amb objectes

Les ordres de PowerShell es diuen **cmdlets** i tenen la forma **Verb-Nom**: `Get-Process`, `Set-NetConnectionProfile`, `New-ADUser`.

La gran diferència amb `bash` o `cmd` és que els cmdlets no retornen text: retornen **objectes**, amb **propietats**. Per això es poden encadenar amb la **canonada** (`|`) sense haver de retallar text:

```powershell
Get-Process | Where-Object CPU -gt 10 | Sort-Object CPU -Descending | Select-Object Name, Id, CPU
```

Per saber quines propietats té un objecte: `Get-Member`. Per trobar un cmdlet: `Get-Command`. Per llegir-ne l'ajuda: `Get-Help` (fila [h.1](13-h1-ajuda-cmdlets.md)).

### 3. Les estructures del llenguatge

| Estructura | Per a què | Exemple |
|---|---|---|
| Variable | Desar un valor o un objecte | `$ruta = Get-NetRoute -DestinationPrefix '0.0.0.0/0'` |
| Llista (*array*) | Diversos valors | `$xarxes = @('Public', 'Private')` |
| Taula de dades (*hashtable*) | Parelles nom = valor | `@{ Nom = 'Anna'; Grup = 'G_Suport' }` |
| `if` / `else` | Decidir | `if ($actual -eq 'Public') { 'Private' } else { 'Public' }` |
| `foreach` | Repetir per a cada element | `foreach ($p in Get-NetConnectionProfile) { … }` |
| `function` | Agrupar ordres amb un nom | `function Get-MacPortaEnllac { … }` |
| `param( … )` | Rebre dades en executar el guió | `param([string]$Registre = 'C:\Scripts\mac.log')` |
| `try` / `catch` | Capturar errors | `try { … } catch { … }` |

Els operadors de comparació són paraules: `-eq` (igual), `-ne` (diferent), `-gt` (més gran), `-like` (amb comodins), `-match` (expressió regular).

### 4. Executar guions amb seguretat

- **Política d'execució.** Windows no deixa executar guions per defecte en els equips clients (`Restricted`). `RemoteSigned` deixa executar els guions propis, però els baixats d'Internet han d'estar **signats**. Es consulta amb `Get-ExecutionPolicy -List`. No és una barrera de seguretat forta: evita executar guions per error.
- **Fitxers baixats.** Windows marca els fitxers baixats d'Internet. `Unblock-File` treu la marca, però només després d'haver **llegit** el guió (fila [c.1](04-c1-interpretar-guio.md)).
- **Signatura digital.** Un guió signat (`Get-AuthenticodeSignature`) garanteix qui l'ha fet i que no s'ha modificat.
- **Privilegis.** Si un guió necessita ser administrador, ho ha de dir: `#Requires -RunAsAdministrator`.

### 5. Finestres amb Windows Forms

**Windows Forms** és la biblioteca de .NET per fer finestres. Des de PowerShell s'hi treballa així:

1. **Carregar-la:** `Add-Type -AssemblyName System.Windows.Forms, System.Drawing`.
2. **Crear la finestra i els controls:** `Form`, `Label` (text), `TextBox` (casella), `Button`, `ComboBox` (llista desplegable), `ListView` (taula), `TabControl` (pestanyes).
3. **Posar-los al seu lloc:** propietats `Location` (posició) i `Size` (mida), i `Controls.Add`.
4. **Dir què passa** quan l'usuari fa alguna cosa: els **esdeveniments**, per exemple `$boto.Add_Click({ … })`.
5. **Mostrar-la:** `$form.ShowDialog()`. El guió s'atura aquí fins que es tanca la finestra.

Un guió amb finestra no s'executa de dalt a baix com un de consola: prepara la finestra i després **espera esdeveniments**. Windows Forms **només funciona a Windows**.

### 6. Errors i depuració

Hi ha errors que aturen el guió i errors que només avisen. Per capturar-los tots amb `try` / `catch`, als cmdlets s'hi afegeix `-ErrorAction Stop`. Per trobar errors hi ha el seguiment (`Set-PSDebug -Trace 1`), el mode estricte (`Set-StrictMode`) i els punts d'interrupció de VS Code (fila [b.1](03-b1-depuracio.md)).

### 7. Interactiu o no interactiu

| Interactiu | No interactiu |
|---|---|
| Finestres, preguntes (`Read-Host`), avisos | Cap finestra ni pregunta |
| Les dades les escriu l'usuari | Les dades arriben com a **paràmetres** |
| El resultat es veu a la pantalla | El resultat va a un **registre** |
| — | Acaba amb un **codi de sortida** (0 = bé) |

Una tasca programada s'executa en una sessió que ningú no veu: el guió ha de ser **no interactiu** (fila [f.1](11-f1-mac-no-interactiu.md)).

### 8. Portabilitat: Windows PowerShell i PowerShell 7

Windows porta **Windows PowerShell 5.1** (`powershell.exe`). **PowerShell 7** (`pwsh`) és la versió nova, de codi obert, que funciona a **Windows, Linux i macOS**. Un guió és **portable** si funciona igual als dos sistemes; per a les parts que no ho són, PowerShell 7 té `$IsWindows` i `$IsLinux` (fila [g.1](12-g1-pwsh-windows-linux.md)).

### Per saber-ne més

- Microsoft Learn: *PowerShell documentation*, *about_Execution_Policies*, *about_Comment_Based_Help*, *about_Try_Catch_Finally*, *about_Debuggers*.
- Microsoft Learn (.NET): espai de noms `System.Windows.Forms`.
- PowerShell Gallery (`powershellgallery.com`) i el repositori `github.com/PowerShell/PowerShell`.

---
← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)
