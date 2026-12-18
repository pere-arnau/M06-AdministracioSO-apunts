[M06](../../README.md) › **Projecte 2 (PR2)** › [RA3 · Automatització de tasques](README.md)

← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)

# Teoria · Automatitzar amb seguretat: qui, amb quin compte i com es comprova

> **Què has de saber:** Per què s'automatitzen les tasques, com es limita qui pot programar-ne i amb quin compte s'executen, què cal perquè una còpia de base de dades sigui fiable (rotació i restauració), com s'automatitza la gestió de comptes, quines eines gràfiques hi ha i què ha de tenir una tasca que s'executa sense ningú davant.

Aquesta pàgina és la **teoria nova** de la RA3 al PR2. La teoria bàsica (cron, temporitzadors de systemd, Programador de tasques, tipus de còpies, regla 3-2-1, infraestructura com a codi) és a la [teoria de la RA3 del PR1](../../PR1/RA3/01-teoria-automatitzacio.md). Repassa-la si no la recordes: aquí no es repeteix.

### 1. Per què automatitzar

| Avantatge | Exemple al PR2 |
|---|---|
| **No depèn de la memòria** de ningú | La còpia de la base de dades es fa cada nit, tant si hi ha algú com si no |
| **Sempre igual** | Els 30 comptes nous es creen amb les mateixes opcions |
| **Es fa quan molesta menys** | La còpia a les 2:30, quan no hi ha usuaris |
| **Deixa registre** | Se sap què s'ha fet, quan i si ha anat bé |
| **Detecta problemes aviat** | El guió de la MAC avisa d'un canvi en 15 minuts |

Però una tasca automàtica també és un **risc**: s'executa sola, sovint amb privilegis, i si falla ningú no ho veu. Per això la resta de la pàgina va de fer-ho **amb seguretat** i **amb comprovació**.

### 2. Restriccions de seguretat

**Qui pot programar.** A Linux, `cron.allow` i `cron.deny` (i `at.allow`, `at.deny`) decideixen quins usuaris poden fer servir `crontab` i `at`. Si hi ha `allow`, **només** hi poden els que hi surten. És la regla de **denegar per defecte**. A Windows, crear tasques que s'executen amb un altre compte necessita ser administrador.

**Amb quin compte s'executa.** Cada tasca, amb un **compte de servei** que només té els permisos que la tasca necessita:

- A Linux, un compte de sistema (`useradd -r`) sense intèrpret d'ordres (`/usr/sbin/nologin`): pot executar la tasca, però ningú no hi pot iniciar sessió.
- A Windows, `SYSTEM` (molt poderós: només si cal), `SERVEI DE XARXA`, o un compte de servei del domini.
- A la base de dades, un usuari que només pot **llegir** per fer còpies.

**Qui pot modificar el guió.** Si una tasca s'executa com a administrador i qualsevol usuari pot modificar el guió, aquell usuari pot fer que la tasca faci el que vulgui. Els guions van en carpetes on **només l'administrador** pot escriure.

**On van les contrasenyes.** Mai dins del guió ni a la línia de cron (es veuen amb `ps` i als registres). En un fitxer a part que només pot llegir el compte de la tasca (`~/.my.cnf` amb permisos `600`).

### 3. Còpies de bases de dades que es poden restaurar

**Lògica o física.** Una còpia **lògica** (`mysqldump`) desa les ordres SQL que tornen a crear les dades: és portable i fàcil de restaurar en una altra màquina, però lenta amb bases de dades grans. Una còpia **física** (`mariabackup`) copia els fitxers de dades: és més ràpida, però depèn de la versió. Per a les bases de dades del PR2, la lògica és suficient.

**Còpia coherent.** Si la base de dades canvia mentre es copia, la còpia pot quedar a mitges. Amb taules InnoDB, `--single-transaction` fa la còpia d'una **fotografia** de les dades sense bloquejar-les.

**Rotació.** Si cada nit es fa una còpia i no se n'esborra cap, el disc s'omple. La rotació en guarda un nombre fix (per exemple, les dels últims 7 dies). Una política més completa, la **GFS** (avi, pare, fill), guarda les diàries d'una setmana, les setmanals d'un mes i les mensuals d'un any.

**Restauració.** Una còpia que no s'ha restaurat mai no se sap si serveix. La prova es fa en una base de dades **de prova**, comparant el nombre de files amb l'original.

### 4. Automatitzar la gestió de comptes

Quan s'han de crear molts comptes, es fa **a partir d'un fitxer** (CSV, o el format de `/etc/passwd`). Un bon procés automàtic:

- És **idempotent**: si s'executa dues vegades, no crea duplicats ni dona errors.
- Genera **contrasenyes inicials diferents** i obliga a canviar-les el primer cop (`chage -d 0`).
- Fa la **baixa** bloquejant el compte, no esborrant-lo de seguida.
- Deixa **registre** de cada alta i baixa.
- **Esborra** o protegeix el fitxer amb contrasenyes quan acaba.

### 5. Eines gràfiques de planificació

Les eines gràfiques (Webmin, Zeit al Linux, el Programador de tasques a Windows) **escriuen el mateix** que les ordres: una línia de cron, una tasca de Windows. Tenen dos avantatges: no cal recordar la sintaxi i es veuen totes les tasques d'un cop d'ull. I un risc: una eina web com Webmin dona control total del servidor, i cal limitar qui hi pot arribar.

### 6. Una tasca que s'executa sense ningú davant

Un guió pensat per fer-lo servir una persona (amb finestres, preguntes, missatges) **no** serveix per a una tasca programada: s'executaria en una sessió que ningú veu i es quedaria esperant. La versió per a tasca programada ha de ser **no interactiva**:

- Rep el que necessita com a **paràmetres**, no ho pregunta.
- Escriu el resultat en un **fitxer de registre**, amb data i hora.
- Acaba amb un **codi de sortida** (0 = bé, un altre número = error) que el planificador desa.
- No es pot quedar penjada: la tasca té un **temps màxim**.

### Per saber-ne més

- Pàgines de manual: `crontab(1)`, `crontab(5)`, `at(1)`, `newusers(8)`, `chpasswd(8)`, `chage(1)`, `useradd(8)`.
- MariaDB: `mysqldump`, *Backup and Restore Overview*.
- Webmin: *Scheduled Cron Jobs*.
- Microsoft Learn: *Task Scheduler*, `Register-ScheduledTask`, `Get-ScheduledTaskInfo`.

---
← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)
