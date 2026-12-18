[M06](../../README.md) › **Projecte 2 (PR2)** › [RA3 · Automatització de tasques](README.md)

[← Anterior: f.1](05-f1-eina-grafica-linux.md) · [Inici](README.md) · [Següent: h.1 →](07-h1-documentacio-tasques.md)

# g.1 · Programar amb el Programador de tasques el guió de detecció de canvi de MAC

> **Què has de saber:** Programar amb el Programador de tasques de Windows (eina gràfica) l'execució periòdica de la versió no interactiva del guió que detecta si ha canviat la MAC de la porta d'enllaç, i comprovar-ne l'historial.

**Què demana la rúbrica:** *Proposta PR2 (nova redacció de la g.2): programa amb el Programador de tasques (eina gràfica) l'execució periòdica del guió de canvi de MAC i en comprova l'historial.*

### Què és

A la RA7 fas un guió de PowerShell que comprova si la **MAC de la porta d'enllaç** ha canviat (un canvi pot voler dir que algú està fent un atac d'enverinament ARP, *ARP spoofing*) i en fa una versió **no interactiva**: sense finestres, amb paràmetres i escrivint a un fitxer de registre. Aquí el programes perquè s'executi sol cada cert temps.

El **Programador de tasques** de Windows té quatre parts:

| Part | Què és | Per al guió de la MAC |
|---|---|---|
| **General** | Nom, compte, privilegis | Compte amb els permisos justos; *Executa tant si l'usuari ha iniciat la sessió com si no* |
| **Desencadenadors** | Quan s'executa | Cada 15 minuts, indefinidament; i en iniciar la sessió |
| **Accions** | Què fa | `powershell.exe` amb el guió com a paràmetre |
| **Condicions i configuració** | Quan no | No iniciar si ja s'està executant; aturar si dura més de 5 minuts |

### Com es fa al PR2

#### 1. El guió al seu lloc

Copia el guió no interactiu de la RA7 a una carpeta que **només els administradors** poden modificar:

```powershell
New-Item -ItemType Directory C:\Scripts -Force
Copy-Item .\Comprova-MacPortaEnllac.ps1 C:\Scripts\
icacls C:\Scripts /inheritance:r /grant "*S-1-5-32-544:(OI)(CI)F" "*S-1-5-18:(OI)(CI)F" "*S-1-5-32-545:(OI)(CI)RX"
```

Els noms dels grups canvien amb l'idioma de Windows (*Administradors* o *Administrators*); per això s'escriuen amb el seu **identificador** (SID), que és el mateix a tots els idiomes: `S-1-5-32-544` és Administradors, `S-1-5-18` és SYSTEM i `S-1-5-32-545` és Usuaris.

Si qualsevol usuari pogués modificar el guió, podria fer que la tasca executés el que volgués.

#### 2. Crear la tasca (eina gràfica)

`taskschd.msc` → *Crea una tasca…* (no la *tasca bàsica*: té menys opcions):

- **General:** nom `Comprova MAC porta d'enllaç`; compte `SYSTEM` (o un compte de servei); *Executa tant si l'usuari ha iniciat la sessió com si no*.
- **Desencadenadors → Nou:** *Segons una programació*, *Diàriament*, *Repeteix la tasca cada 15 minuts* durant *Indefinidament*.
- **Accions → Nova:** *Inicia un programa* `powershell.exe`, arguments `-NoProfile -ExecutionPolicy Bypass -File C:\Scripts\Comprova-MacPortaEnllac.ps1 -Registre C:\Scripts\mac.log`.
- **Configuració:** *Si la tasca ja s'està executant: No iniciïs una instància nova*; *Atura la tasca si s'executa més de 5 minuts*.

A *Biblioteca del Programador de tasques*, botó dret → **Habilita l'historial de totes les tasques** (per defecte està desactivat).

#### 3. Provar-la i veure l'historial

Botó dret → *Executa*. Pestanya **Historial**: *Tasca iniciada*, *Acció iniciada*, *Acció completada* amb el **codi de retorn** (0 = correcte). I el fitxer de registre:

```powershell
Get-ScheduledTaskInfo -TaskName "Comprova MAC porta d'enllaç" | Select-Object LastRunTime, LastTaskResult, NextRunTime
Get-Content C:\Scripts\mac.log -Tail 5
```

### Com es comprova

- Les captures de cada pestanya de la tasca (General, Desencadenadors, Accions, Configuració).
- La pestanya Historial amb diverses execucions i el codi de retorn.
- `Get-ScheduledTaskInfo` i les últimes línies del registre (interfície, MAC, data i hora).
- Els permisos de `C:\Scripts`.

### Errors habituals

- Fer servir la *tasca bàsica* i no trobar la repetició cada 15 minuts.
- Executar el guió interactiu (amb finestres): com a `SYSTEM` es queda esperant i no fa res.
- No activar l'historial i no tenir cap evidència de les execucions.
- Guió en una carpeta on tothom pot escriure.


---
[← Anterior: f.1](05-f1-eina-grafica-linux.md) · [Inici](README.md) · [Següent: h.1 →](07-h1-documentacio-tasques.md)
