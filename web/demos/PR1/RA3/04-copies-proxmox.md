# Demo 4 · Còpies periòdiques de les VM del CPD amb la interfície de Proxmox, i restauració

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** g.1 · h.1  
    :lucide-clock-3: **Durada aproximada:** 60–75 min  
    :lucide-calendar: **Sessió 3 · CPD**


!!! warning "Avís"
    Les ordres d'aquesta demo s'han contrastat amb la documentació oficial, però **no s'han provat al laboratori**. Fes-la sencera una vegada abans de la classe, amb el teu portàtil, i apunta qualsevol diferència.

## Valors d'aquesta demo

| Element | Valor de la demo | Comentari |
|---|---|---|
| Node Proxmox | `pve-g0` · `https://<IP_PROXMOX>:8006` | El node del grup o el del professor |
| Usuari | `root@pam` | Les tasques programades del sistema les crea root |
| VM petita per a les proves | ID `<ID_PETIT>` (p. ex. 102, USP1) | Una VM Linux de pocs GB |
| TrueNAS (VM del CPD) | ID `<ID_TRUENAS>` · IP `<IP_TRUENAS>` | Destí de les còpies: **no** entra a la còpia |
| Recurs NFS de còpies | `/mnt/<pool>/BackUps` | Creat a la RA6, amb permís d'escriptura per al node |
| Hora de l'apagada (simulada) | `21:00` de dilluns a divendres | A la demo es prova amb hores properes |
| Convidats que es copien (g.1) | USP1 (`<ID_USP1>`) i el contenidor del Redmine (`<ID_REDMINE>`) | Disc de còpies del TrueNAS: 10 GB per grup |

<span class="etq etq-seguretat">Seguretat</span> Cap pas d'aquesta demo apaga el node de veritat, i aquest curs l'apagada programada també és **simulada** (el Proxmox és compartit). Les proves d'apagada fan servir `shutdown -k` (només avisa) i `shutdown -c` (cancel·la). Si algú del grup treballa al CPD, avisa'l abans: veurà els missatges d'avís.

## Objectiu

Programar amb l'**eina gràfica** de Proxmox una **tasca de còpia periòdica** cap a l'NFS del TrueNAS (g.1), **triar què es copia** perquè hi càpiga als 10 GB del grup, **comprovar que hi cap**, provar-la i fer la **restauració** que ha de sortir al manual (h.1).

**Com fer-la servir.** La fas tu davant de la classe, amb el node i el TrueNAS d'un grup. Després, cada grup la repeteix amb el seu. Al final, a la pissarra, deixa escrit el compte de l'espai del pas 6: és el que hauran de fer ells.

## Què necessites

- El node Proxmox amb **USP1** i el **contenidor del Redmine**, i el TrueNAS en marxa (disc de còpies de 10 GB).
- Al TrueNAS (RA6), el recurs NFS de còpies (`BackUps`) exportat amb permís d'escriptura per a la IP del node (*Maproot User* `root`).
- El navegador projectat.

## Com obrir les eines

- **Interfície web de Proxmox:** navegador → `https://<IP_PROXMOX>:8006` → usuari `root`, reialme *Linux PAM*. Si la interfície està en anglès, a dalt a la dreta: el teu usuari → *Language* → *Català* (o segueix els noms en anglès entre parèntesis).
- **Shell del node:** selecciona el node → **>_ Shell**.

### Pas 1 · Calcular si hi cap

<span class="etq etq-maquina">Màquina</span> Node Proxmox. **Eina:** shell del node.

```bash
qm list
pct list
```

<span class="etq etq-fa">Què fa</span> Llista les VM (`qm`) i els contenidors (`pct`) amb l'ID. A `qm list`, la columna `BOOTDISK(GB)` és la mida del disc.

<span class="etq etq-veure">Què has de veure / decidir amb la classe</span> Apunta l'**ID d'USP1** i l'**ID del contenidor del Redmine**. Fes aquest raonament a la pissarra:

| Convidat | Es copia? | Per què |
|---|---|---|
| USP1 | **Sí** | Té els serveis i la configuració del grup |
| Contenidor del Redmine | **Sí** | Té les dades del Redmine (no es tornen a crear soles) |
| WS1P (Windows Server) | No | Una còpia ocupa 8 GB o més: no hi cap als 10 GB |
| TrueNAS | **Mai** | És el destí: es copiaria a si mateix |

Una còpia comprimida d'un Linux petit ocupa normalment entre 0,5 i 3 GB. Amb **2 còpies** de cada (`keep-last=2`), han de cabre als 10 GB. Ho comprovarem de veritat al pas 6 amb la mida real.

### Pas 2 · Afegir l'NFS del TrueNAS com a emmagatzematge

<span class="etq etq-maquina">Màquina</span> Node Proxmox. **Eina:** interfície web.

*Centre de dades* (*Datacenter*) → **Emmagatzematge** (*Storage*) → **Afegeix** (*Add*) → **NFS**:

| Camp | Valor |
|---|---|
| ID | `truenas-copies` |
| Servidor (*Server*) | `<IP_TRUENAS>` |
| Exportació (*Export*) | tria `/mnt/<pool>/BackUps` de la llista |
| Contingut (*Content*) | **Fitxer de còpia VZDump** (*VZDump backup file*) — desmarca la resta |
| Nodes | el vostre node |

→ **Afegeix**.

Comprova-ho a la shell:

```bash
pvesm status
ls /mnt/pve/truenas-copies/
```

<span class="etq etq-fa">Què fa</span> `pvesm status` llista els emmagatzematges amb l'estat i l'espai; el segon, el contingut del recurs muntat (Proxmox crea la carpeta `dump`).

<span class="etq etq-veure">Què has de veure</span> `truenas-copies  nfs  active` amb l'espai total del disc del TrueNAS, i la carpeta `dump`.

<span class="etq etq-falla">Si no surt</span> La llista d'exportacions surt buida → el TrueNAS no exporta a la IP del node (llista d'equips permesos de l'NFS); estat *inactive* → `showmount -e <IP_TRUENAS>` des del node; *Permission denied* en escriure → *Maproot User* = `root` a l'exportació del TrueNAS.

### Pas 3 · Crear la tasca de còpia

<span class="etq etq-maquina">Màquina</span> Node Proxmox. **Eina:** interfície web.

*Centre de dades* → **Còpia de seguretat** (*Backup*) → **Afegeix** (*Add*).

Pestanya **General**:

| Camp | Valor | Explica-ho |
|---|---|---|
| Node | el vostre node | |
| Emmagatzematge | `truenas-copies` | Les còpies, fora del servidor |
| Planificació (*Schedule*) | escriu `mon..fri 20:00` | Una hora abans de l'apagada (simulada) de les 21:00 (demo 3) |
| Mode de selecció | **Inclou els seleccionats** (*Include selected VMs*) | Només el que hem triat al pas 1 |
| Llista | marca **USP1** i el **contenidor del Redmine** | Els dos convidats que caben i tenen dades |
| Mode | **Instantània** (*Snapshot*) | No atura les VM |
| Compressió | **ZSTD** | |

Pestanya **Retenció** (*Retention*): **Mantén les últimes** (*Keep Last*) = `2`. Explica-ho: quan es fa la tercera còpia, Proxmox esborra sola la més antiga, i així l'espai no creix.

Pestanya **Plantilla de nota** (*Note Template*): `{{guestname}} - còpia programada RA3`.

→ **Crea** (*Create*).

<span class="etq etq-veure">Què has de veure</span> La tasca a la llista amb *Propera execució* (*Next Run*) el proper dia feiner a les 20:00 i *Activat* marcat.

### Pas 4 · Executar-la ara per provar-la

<span class="etq etq-maquina">Màquina</span> Node Proxmox. **Eina:** interfície web.

Selecciona la tasca → **Executa ara** (*Run now*) → Sí. A baix, a **Tasques** (*Tasks*), fes doble clic a la tasca *Backup Job*.

<span class="etq etq-fa">Què fa</span> Llança la mateixa còpia que es farà cada dia, sense esperar l'hora.

<span class="etq etq-veure">Què has de veure</span> Al registre de la tasca, **dos** convidats (USP1 i el Redmine), cadascun amb `Starting Backup of ...`, la mida, el temps i `Finished Backup of ...`; al final, **`TASK OK`**. Apunta quant ha trigat en total (ha d'acabar abans de les 21:00).

<span class="etq etq-falla">Si no surt</span> *no space left on device* → ves directament al pas 6 i fes el compte; una VM sense agent en mode instantània mostra un avís però acaba bé; un contenidor en mode instantània sobre un emmagatzematge que no en fa (per exemple, directori) passa sol a mode *suspend*: és normal.

### Pas 5 · On són les còpies i com està desada la tasca

<span class="etq etq-maquina">Màquina</span> Node Proxmox. **Eina:** interfície web i shell del node.

Interfície: selecciona l'emmagatzematge **`truenas-copies`** (sota el node) → **Còpies de seguretat** (*Backups*).

<span class="etq etq-veure">Què has de veure</span> Una còpia per convidat, amb la data i la nota *còpia programada RA3*.

Shell:

```bash
cat /etc/pve/jobs.cfg
```

<span class="etq etq-fa">Què fa</span> Mostra com ha desat la tasca la interfície (`schedule mon..fri 20:00`, `mode snapshot`, `prune-backups keep-last=2`, `vmid <ID_USP1>,<ID_REDMINE>`).

<span class="etq etq-veure">Què has de veure</span> El bloc `vzdump: backup-...` amb els dos ID. Fes notar que la interfície gràfica i les ordres fan el mateix: la interfície escriu `jobs.cfg` i el dimoni `pvescheduler` l'executa a l'hora.

### Pas 6 · Comprovar que hi cap (el compte de l'espai)

<span class="etq etq-maquina">Màquina</span> Node Proxmox. **Eina:** shell del node.

```bash
ls -lh /mnt/pve/truenas-copies/dump/
du -ch /mnt/pve/truenas-copies/dump/*.zst | tail -1
pvesm status
```

<span class="etq etq-fa">Què fa</span> La primera llista els fitxers de còpia amb la mida (`vzdump-qemu-<ID>-...` per a USP1 i `vzdump-lxc-<ID>-...` per al Redmine, més els `.log`). La segona suma el que ocupen. La tercera mostra l'espai total, usat i lliure (*Available*) de `truenas-copies`.

<span class="etq etq-veure">Què has de veure / fer a la pissarra</span> El compte, amb els números reals. Per exemple:

```text
USP1      1,4 GB
Redmine   0,6 GB
---------------------------
1 còpia de tot          2,0 GB
x 2 (keep-last=2)       4,0 GB
+ 20 % de marge         4,8 GB   <  10 GB   -> hi cap
```

Pregunta a la classe: *i si afegíssim el WS1P (8 GB)? hi cabria?* (No: 2 × 8 GB ja són 16 GB.)

<span class="etq etq-falla">Si no surt (no hi cap)</span> Treu el Redmine de la tasca o posa `keep-last=1`, i explica-ho a la memòria. Els 10 GB no es poden ampliar.

**Aquest compte, amb les mides reals del seu grup, és el que l'alumnat ha de posar a la memòria (g.1).**

### Pas 7 · Convidats sense còpia

<span class="etq etq-maquina">Màquina</span> Node Proxmox. **Eina:** interfície web.

*Centre de dades → Còpia de seguretat* → botó **Convidats sense tasca de còpia** (*Guests without backup job*; si la vostra versió no el té, revisa la llista de la tasca a mà).

<span class="etq etq-veure">Què has de veure</span> Els convidats que **heu decidit** no copiar (WS1P, TrueNAS i la resta). Repassa'ls amb la classe: cadascun ha de tenir un motiu escrit a la memòria. Cap convidat amb dades s'ha de quedar sense còpia sense saber-ho.

### Pas 8 · Restaurar una VM a un ID nou (h.1)

<span class="etq etq-maquina">Màquina</span> Node Proxmox. **Eina:** interfície web.

1. `truenas-copies` → **Còpies de seguretat** → selecciona la còpia d'**USP1** → **Restaura** (*Restore*).
2. **VM**: `9<ID_USP1>` (per exemple, 9102). **Mai** l'ID original.
3. Marca **Únic** (*Unique*) i **desmarca** *Inicia després de restaurar* (*Start after restore*).
4. → **Restaura**. Espera *TASK OK*.
5. Selecciona la VM 9102 → **Maquinari** → **Dispositiu de xarxa** → **Edita** → marca **Desconnecta** (*Disconnect*) → D'acord.
6. **Inicia** la VM 9102 → **Consola**: inicia la sessió i comprova que hi ha el sistema (`hostname`, `systemctl is-active apache2`).

<span class="etq etq-fa">Què fa</span> Recupera la VM sencera des del TrueNAS sense tocar l'original. *Únic* genera MAC noves; desconnectar la xarxa evita que tinguis dues màquines amb la mateixa IP.

<span class="etq etq-veure">Què has de veure</span> La VM 9102 arrenca i té els serveis de l'original. Això és el que es documenta a la secció *Proves de restauració* del manual (h.1).

Amb ordres (per al manual):

```bash
qmrestore /mnt/pve/truenas-copies/dump/vzdump-qemu-<ID_USP1>-<data>.vma.zst 9<ID_USP1> --unique 1
```

### Pas 9 · Netejar

<span class="etq etq-maquina">Màquina</span> Node Proxmox. **Eina:** interfície web.

Atura la VM 9102 → **Més** (*More*) → **Elimina** (*Remove*) → escriu l'ID per confirmar. **No** esborris la tasca de còpia: és l'evidència de g.1.

<span class="etq etq-veure">Què has de veure</span> La VM 9102 ja no hi és; l'original continua funcionant.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. `pvesm status` mostra `truenas-copies` *active* → si no, pas 2.
2. La tasca surt a *Centre de dades → Còpia de seguretat* amb la propera execució → si no, pas 3.
3. Hi ha una tasca *Backup Job* amb *TASK OK* → si no, pas 4.
4. Hi ha fitxers d'USP1 i del Redmine a `/mnt/pve/truenas-copies/dump/` → si no, pas 4.
5. El compte de l'espai (mida real x 2 + 20 %) és més petit que l'espai lliure → si no, pas 6.
6. La VM restaurada (ID nou) ha arrencat amb la xarxa desconnectada → si no, pas 8.
7. La VM restaurada s'ha esborrat i la tasca de còpia continua → pas 9.
