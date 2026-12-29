[M06](../../README.md) › **Projecte 2 (PR2)** › [RA3 · Automatització de tasques](README.md)

[← Anterior: c.1](02-c1-restriccions.md) · [Inici](README.md) · [Següent: e.1 →](04-e1-comptes-linux.md)

# d.1 · Còpia periòdica de la base de dades cap al TrueNAS, amb rotació i prova de restauració

> **Què has de saber:** Programar amb cron una còpia diària de la base de dades del PR2.1 (mysqldump) cap a l'NFS del TrueNAS, que guardi només les còpies dels últims dies (rotació), que deixi registre, i demostrar que una còpia es pot restaurar.

**Què demana la rúbrica:** *Proposta PR2 (nova redacció; és el punt 10 de l'enunciat PR2.1): planifica la còpia periòdica de la BBDD (`mysqldump`) cap al TrueNAS amb cron, amb rotació i una prova de restauració.*

### Què és

Al PR1 ja vas fer còpies del programari de cada servidor. La novetat del PR2 és fer-ho **com en una empresa**:

- **Un usuari de base de dades només per a la còpia**, que pot llegir però no modificar.
- **Rotació**: guardar, per exemple, les còpies dels últims 7 dies i esborrar les més velles, perquè el disc no s'ompli.
- **Prova de restauració**: una còpia que no s'ha restaurat mai no se sap si serveix.

### Com es fa al PR2

Valors *[FICTÍCIA]*: servidor `ha1`, NFS del TrueNAS del professorat `192.168.1.16:/mnt/NFS/GX` muntat a `/mnt/copies`, compte de sistema `copies` ([c.1](02-c1-restriccions.md)).

#### 1. Un usuari de MariaDB amb els permisos justos

```sql
CREATE USER 'copies'@'localhost' IDENTIFIED BY '<contrasenya>';
GRANT SELECT, LOCK TABLES, SHOW VIEW, EVENT, TRIGGER, PROCESS ON *.* TO 'copies'@'localhost';
```

La contrasenya no va al guió: va en un fitxer que només pot llegir el compte `copies`:

```bash
sudo -u copies tee /var/lib/copies/.my.cnf >/dev/null <<'EOF'
[client]
user=copies
password=<contrasenya>
EOF
sudo chmod 600 /var/lib/copies/.my.cnf
```

#### 2. El guió

`/usr/local/bin/copia-bd.sh` (propietari `root`, permisos `755`: el compte `copies` l'executa però no el pot modificar):

```bash
#!/bin/bash
# Còpia de totes les bases de dades al servidor de còpies
set -euo pipefail
umask 077
CNF=/var/lib/copies/.my.cnf
DESTI=/mnt/copies/bd
DIES=7
DATA=$(date +%F_%H%M)
error() { echo "$(date '+%F %T') ERROR: $1"; exit 1; }

mountpoint -q /mnt/copies || error "l'NFS no està muntat"
mkdir -p "$DESTI"

BASES=$(mysql --defaults-file=$CNF -N -e "SHOW DATABASES" | grep -Ev '^(information_schema|performance_schema|sys)$') || error "no puc llegir la llista de bases de dades"

for BD in $BASES; do
  mysqldump --defaults-file=$CNF --single-transaction --routines --events "$BD" | gzip > "$DESTI/bd_${BD}_$DATA.sql.gz" || error "ha fallat la còpia de $BD"
done

find "$DESTI" -name 'bd_*.sql.gz' -mtime +$DIES -delete
echo "$(date '+%F %T') OK: $(echo $BASES | wc -w) bases de dades copiades"
```

- `--single-transaction` fa la còpia **sense bloquejar** les taules (InnoDB).
- Fa **un fitxer per base de dades**: així es pot restaurar només la que cal.
- `find … -mtime +7 -delete` és la **rotació**.
- Si l'NFS no està muntat, **no** escriu al disc local per error.
- `error` escriu què ha passat i **atura** el guió. Si no pot llegir la llista de bases de dades o falla una còpia, no arriba a la línia que esborra les còpies velles.
- `umask 077` fa que les còpies només les pugui llegir el compte `copies`: a dins hi ha totes les dades.

#### 3. Programar-lo

```bash
sudo crontab -u copies -e
# m  h  dom mes dow   ordre
 30  2  *   *   *     /usr/local/bin/copia-bd.sh >> /var/lib/copies/registre/copia-bd.log 2>&1
```

Cada dia a les 2:30, com a `copies`, amb registre. El compte `copies` ha de poder escriure a `/mnt/copies/bd` (permisos al TrueNAS o *maproot*).

#### 4. Provar la restauració

En una base de dades **de prova**, mai sobre la bona:

```bash
f=$(ls -t /mnt/copies/bd/bd_botiga_*.sql.gz | head -1)
zcat "$f" | grep -c 'CREATE TABLE'                     # la còpia té taules
mysql -u root -p -e "CREATE DATABASE prova_restaura;"
zcat "$f" | mysql -u root -p prova_restaura
mysql -u root -p -e "SELECT COUNT(*) FROM prova_restaura.clients; SELECT COUNT(*) FROM botiga.clients;"
mysql -u root -p -e "DROP DATABASE prova_restaura;"
```

Els dos números han de coincidir (o gairebé, si hi ha hagut canvis des de la còpia). Canvia `botiga` i `clients` pel nom de la vostra base de dades i d'una taula.

### Com es comprova

- El guió, la línia de cron i el compte amb què s'executa.
- `ls -l /mnt/copies/bd` amb diverses còpies (després de diversos dies, o canviant l'hora per provar-ho).
- El registre (`copia-bd.log`) amb les línies `OK`.
- La prova de restauració amb els recomptes.

### Errors habituals

- Contrasenya dins del guió o a la línia de cron.
- Còpia sense rotació: el TrueNAS s'omple.
- Restaurar sobre la base de dades bona per provar-ho.
- Un guió que escriu `OK` encara que no hagi copiat res. Prova-ho: canvia un moment la contrasenya de `.my.cnf` i mira què diu el registre.
- No comprovar que l'NFS està muntat: la còpia s'escriu al disc local i ningú se n'adona.


---
[← Anterior: c.1](02-c1-restriccions.md) · [Inici](README.md) · [Següent: e.1 →](04-e1-comptes-linux.md)
