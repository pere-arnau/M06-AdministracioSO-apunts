[M06](../../README.md) › **Projecte 1 (PR1)** › [RA3 · Automatització de tasques](README.md)

← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)

# Teoria · L'automatització de tasques explicada de manera senzilla

> **Què has de saber:** On és la informació del sistema, com es programen tasques, la seguretat, les còpies de seguretat i la infraestructura com a codi.


Aquesta pàgina és la **teoria general** de la RA3. No parla encara del projecte: explica els conceptes que després faràs servir a cada apartat. És el mateix que la presentació de classe.

### 1. La informació del sistema

Cada sistema guarda la informació en **llocs fixos**:

| Què hi trobem | Linux | Windows |
|---|---|---|
| Configuració | `/etc` | Registre (`C:\Windows\System32\config`) |
| Programes | `/usr/bin`, `/bin` | `C:\Program Files` |
| Carpetes dels usuaris | `/home/usuari` (i `/root`) | `C:\Users\usuari` |
| Registres (logs) | `/var/log` | Visor d'esdeveniments |
| Fitxers temporals | `/tmp` | `C:\Windows\Temp` |

Per buscar informació, les **ordres** són la millor opció, perquè es poden automatitzar:

| Per a… | Linux | Windows (PowerShell) |
|---|---|---|
| Buscar fitxers | `find / -name "*.conf"` | `Get-ChildItem -Recurse -Filter *.conf` |
| Buscar text | `grep -r "error" /var/log` | `Select-String -Path *.log -Pattern error` |
| Veure l'ús del disc | `df -h`, `du -sh carpeta` | `Get-PSDrive` |

A Linux, **/proc**, **/sys** i **/dev** no són al disc: els crea el nucli per mostrar l'estat del sistema (**sistema de fitxers virtual**).

### 2. Per què automatitzar

Un administrador fa moltes tasques **cada dia**: còpies, actualitzacions, neteja, apagar servidors… Si es fan a mà, és fàcil **oblidar-se'n** o fer-les **malament**, i cal que algú hi sigui, també de nit.

La solució: escriure la tasca **una vegada** (un script) i dir al sistema **quan** l'ha d'executar.

| Tipus | Exemple | Linux | Windows |
|---|---|---|---|
| Una sola vegada | Reiniciar aquesta nit a les 23:00 | `at 23:00` | Programador de tasques |
| Repetitiva | Fer una còpia cada dia a les 2:00 | `cron` o temporitzador de **systemd** | Programador de tasques |

### 3. El planificador cron

Cada línia de cron té **5 camps de temps** i l'ordre que s'executa:

```text
# minut  hora  dia-del-mes  mes  dia-de-la-setmana   ordre
  0      21    *            *    1-5                 /usr/sbin/shutdown -h now
```

Aquesta línia vol dir: **apagar a les 21:00, de dilluns a divendres**. L'asterisc (`*`) vol dir «qualsevol valor». Les tasques s'editen amb `crontab -e` i es llisten amb `crontab -l`.

### 4. Temporitzadors de systemd

Una alternativa moderna a cron. Calen **dos fitxers**: el `.service` diu **què** s'executa i el `.timer` diu **quan**.

```ini
# copia.service                  # copia.timer
[Service]                        [Timer]
Type=oneshot                     OnCalendar=*-*-* 02:00:00
ExecStart=/usr/local/bin/copia.sh Persistent=true
                                 [Install]
                                 WantedBy=timers.target
```

S'activa amb `systemctl enable --now copia.timer` i es comprova amb `systemctl list-timers`.

### 5. El Programador de tasques de Windows

Es fa amb el **Programador de tasques** (`taskschd.msc`). Cada tasca té un **desencadenador** (quan s'executa), una **acció** (què fa) i unes **condicions**. També es pot fer per ordres: `schtasks /create` o `Register-ScheduledTask`.

### 6. Seguretat de les tasques automàtiques

Una tasca automàtica s'executa **sense que ningú la vigili**:

- S'ha d'executar amb un usuari que tingui **els permisos justos** (mínim privilegi).
- Els scripts **no han de contenir contrasenyes** i només els ha de poder modificar l'administrador.
- Ha de deixar un **registre** del que ha fet.

### 7. Les còpies de seguretat

| Tipus | Què copia | Avantatge | Inconvenient |
|---|---|---|---|
| Completa | **Tot** | Restaurar és fàcil | Ocupa molt i és lenta |
| Incremental | El que ha canviat **des de l'última còpia** | Ràpida i ocupa poc | Per restaurar calen totes les còpies |
| Diferencial | El que ha canviat **des de l'última completa** | Per restaurar calen dues còpies | Cada dia ocupa més |

Regla **3-2-1**: **3** còpies, en **2** suports diferents i **1** fora de l'edifici. I recorda: **una còpia que no s'ha provat de restaurar no és fiable**.

### 8. Infraestructura com a codi

També es poden automatitzar **les màquines senceres**, descrivint-les en fitxers de text:

| Eina | Per a què serveix | Fitxer |
|---|---|---|
| **Vagrant** | **Crear** màquines virtuals: memòria, discos, xarxes | `Vagrantfile` |
| **Ansible** | **Configurar** màquines: instal·lar paquets, copiar fitxers, engegar serveis | **playbook** (`.yml`) i **inventari** |

Una tasca és **idempotent** quan es pot executar moltes vegades i el resultat és sempre el mateix. La primera vegada Ansible instal·la Apache (*changed*); la segona veu que ja hi és i no fa res (*ok*). Per això, executar un playbook per segona vegada ha d'acabar amb `changed=0`.

La pàgina següent explica com es fa tot això a la **xarxa del PR1**.



---
← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)
