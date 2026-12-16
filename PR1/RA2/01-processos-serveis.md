[M06](../../README.md) › **Projecte 1 (PR1)** › [RA2 · Processos i serveis de xarxa](README.md)

← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)

# Teoria · Processos i serveis explicats de manera senzilla

> **Què has de saber:** Què és un procés, els seus estats i prioritats, com es gestionen, com arrenca el sistema i què és un servei.


Aquesta pàgina és la **teoria general** de la RA2. No parla encara del projecte: explica els conceptes que després faràs servir a cada apartat. És el mateix que la presentació de classe.

### 1. Programa, procés i fil

Un **programa** és un fitxer guardat al disc (per exemple, `/usr/bin/firefox`). Mentre no s'executa, no fa res.

Un **procés** és un programa **en execució**: ocupa memòria, fa servir la CPU i té un número que l'identifica, el **PID**. Cada procés té un **pare**, el procés que l'ha creat. A Linux, el primer de tots és **systemd** (PID 1).

Un mateix programa pot generar **diversos processos**: si obres tres terminals, hi ha tres processos del mateix programa.

Un procés pot fer **diverses feines alhora** dividint-se en **fils** (*threads*). Tots els fils comparteixen la memòria del procés. Un navegador, per exemple, fa servir un fil per a cada pestanya.

Tipus de processos:

- **En primer pla**: l'usuari els veu i hi interactua.
- **En segon pla**: s'executen sense ocupar el terminal.
- **Dimonis** (Linux) o **serveis** (Windows): processos en segon pla que **esperen peticions**, com el servidor web o el DNS. **Un servei és un procés.**

### 2. Estats i prioritats

Un procés **no s'executa tota l'estona**: va canviant d'estat.

```mermaid
stateDiagram-v2
    [*] --> Preparat
    Preparat --> Execucio: li toca la CPU
    Execucio --> Preparat: se li acaba el torn
    Execucio --> Bloquejat: espera el disc, el teclat...
    Bloquejat --> Preparat: ja té la dada
    Execucio --> [*]: acaba
```

L'ordinador executa centenars de processos amb pocs nuclis de CPU. El sistema dona a cada procés un **torn molt curt** i va canviant (**canvi de context**). Com que és molt ràpid, sembla que tot passa alhora.

La **prioritat** diu quins processos tenen preferència:

| | Linux | Windows |
|---|---|---|
| Com es diu | Valor **nice** | **Classe de prioritat** |
| Valors | De **-20** (més prioritat) a **19** (menys). Per defecte, **0** | Inactiva, Per sota del normal, **Normal**, Per sobre del normal, Alta, Temps real |
| Com es canvia | `nice -n 10 ordre` o `renice` | Administrador de tasques → Detalls → Establir prioritat |

### 3. Gestionar els processos

| Per a… | Linux | Windows |
|---|---|---|
| Veure'ls | `ps aux`, `top`, `htop`, `pstree` | Administrador de tasques, `tasklist`, `Get-Process` |
| Acabar-ne un | `kill <PID>` | `taskkill /PID <PID>`, `Stop-Process -Id <PID>` |

A Linux, per comunicar-te amb un procés li envies un **senyal**:

| Senyal | Número | Què fa |
|---|---|---|
| SIGTERM | 15 | Demana al procés que **acabi bé** (és el que envia `kill`) |
| SIGKILL | 9 | **Força** el final; fes-lo servir només si no respon |
| SIGINT | 2 | És el que s'envia en prémer **Ctrl+C** |
| SIGHUP | 1 | Molts dimonis **tornen a llegir la configuració** |

A Linux, el directori **/proc** no és al disc: el crea el nucli. Cada procés hi té una carpeta amb el seu PID (`/proc/1234/`). Les ordres com `ps` llegeixen d'aquí.

### 4. L'arrencada i els serveis

**Com arrenca Linux:** BIOS o UEFI → **GRUB** → **nucli** → **systemd** (PID 1) engega els serveis → inici de sessió.

**Com arrenca Windows:** UEFI → **Windows Boot Manager** → nucli (**ntoskrnl.exe**) → **services.exe** engega els serveis → **winlogon.exe** mostra la pantalla per entrar.

A Linux, els serveis es gestionen amb `systemctl`:

```bash
systemctl status apache2      # com està ara
sudo systemctl start apache2  # engegar-lo ara
sudo systemctl stop apache2   # aturar-lo ara
sudo systemctl enable apache2 # que s'engegui sol en arrencar
journalctl -u apache2         # el seu registre
```

**Engegat no és el mateix que habilitat.** `start` l'engega **ara**; `enable` fa que s'engegui **sol** quan arrenca la màquina.

A Windows, es fa amb la consola **Serveis** (`services.msc`) o amb PowerShell (`Get-Service`, `Start-Service`, `Set-Service`). Els tipus d'inici són **Automàtic**, **Automàtic (inici retardat)**, **Manual** i **Deshabilitat**.

### 5. Dependències i registres

Molts serveis **depenen d'altres**: si el de baix falla, el de dalt també. Per exemple: xarxa → DNS → Active Directory → inici de sessió.

- Linux: `systemctl list-dependencies <servei>`.
- Windows: pestanya **Dependències** del servei.

Quan un servei falla, mira els **registres**: `journalctl -u <servei>` a Linux i el **Visor d'esdeveniments** a Windows.

La pàgina següent explica com es fa tot això a la **xarxa del PR1**.



---
← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)
