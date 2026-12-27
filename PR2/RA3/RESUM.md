[M06](../../README.md) › **Projecte 2 (PR2)** › [RA3 · Automatització de tasques](README.md)

# Resum · PR2 · RA3 · Automatització de tasques

[Inici](README.md)

Aquest resum recull el que has de saber i fer a la RA3 del PR2. Tens la teoria a la pàgina de [teoria](01-teoria-automatitzacio-pr2.md) i el detall de cada apartat a la [wiki](README.md).

## La idea en un paràgraf

Automatitzar estalvia feina i errors, però una tasca que s'executa sola és un risc si no es controla. Per això, al PR2: **només qui cal** pot programar tasques (`cron.allow`, `at.allow`) i cada tasca s'executa amb un **compte de servei** amb els permisos justos. La **còpia de la base de dades** va cada nit al TrueNAS, amb **rotació** i una **prova de restauració**. Els **comptes** de Linux es creen i es bloquegen a partir d'un fitxer. Les tasques també es poden gestionar amb **eines gràfiques** (Webmin, Programador de tasques). I totes queden **documentades**: què fan, quan, amb quin compte i on deixen el registre.

## Conceptes clau

| Concepte | En una frase |
|---|---|
| Denegar per defecte | Si existeix `cron.allow`, **només** hi poden els usuaris que hi surten (i `root`) |
| Compte de servei | Un compte només per a la tasca, amb els permisos justos i sense inici de sessió (`nologin`) |
| Còpia lògica · física | `mysqldump` desa ordres SQL (portable) · `mariabackup` copia els fitxers de dades (més ràpida, depèn de la versió) |
| Còpia coherent | Una fotografia de les dades en un moment, sense bloquejar les taules: `--single-transaction` |
| Rotació | Guardar només les còpies dels últims dies perquè el disc no s'ompli |
| Restauració | L'única prova que una còpia serveix. Es fa en una base de dades **de prova** |
| Idempotent | Si s'executa dues vegades, no duplica res ni dona errors |
| No interactiu | Sense finestres ni preguntes: paràmetres, registre i codi de sortida (0 = bé) |

## Qui pot programar tasques

| Existeix… | Qui pot programar |
|---|---|
| `cron.allow` | **Només** els que hi surten (i `root`) |
| Només `cron.deny` | Tothom **menys** els que hi surten |
| Cap dels dos | A Ubuntu i AlmaLinux, tothom |

Amb `at` passa el mateix (`at.allow` i `at.deny`). Un `at.allow` **buit** tanca `at` a tothom menys a `root`. Els fitxers han de ser de `root` i amb permisos **644**: amb 600, a Ubuntu, les eines no els poden llegir i `at` queda **obert a tothom**.

## Apartats, què fer i com comprovar-ho

| Apartat | Què has de fer | Comprovació principal |
|---|---|---|
| c.1 | `cron.allow`, `at.allow` i un compte de servei | Prova negativa amb un usuari normal |
| d.1 | `mysqldump` diari al TrueNAS, rotació i restauració | Fitxers al TrueNAS, registre i recomptes iguals |
| e.1 | Alta i baixa de comptes a Linux a partir d'un fitxer | `getent passwd` · `chage -l` · `passwd -S` |
| f.1 | Webmin (o Zeit) i una tasca creada amb l'eina | La mateixa línia a `crontab -l` |
| g.1 | Guió de la MAC al Programador de tasques | Historial i `LastTaskResult` 0 |
| h.1 | Taula de totes les tasques | Coherent amb les altres files |

## Com es fa, pas a pas

**c.1 · Restriccions.** (1) Crea el compte `copies` (`useradd -r -s /usr/sbin/nologin`). (2) Posa `root` i `copies` a `/etc/cron.allow` i crea `/etc/at.allow` buit. (3) Prova amb un usuari normal: `crontab -e` i `at` li han de dir que no.

**d.1 · Còpia de la base de dades.**

1. Un usuari de MariaDB que només pot **llegir**, amb la contrasenya a `~/.my.cnf` (permisos 600).
2. El guió comprova que l'NFS està muntat (`mountpoint -q`); si no ho està, s'atura amb un error.
3. Una còpia comprimida per base de dades: `mysqldump --single-transaction … | gzip`.
4. Rotació: `find … -mtime +7 -delete`.
5. Cron com a `copies`, cada dia a les 2:30, amb registre: `30 2 * * * /usr/local/bin/copia-bd.sh >> … 2>&1`.
6. Restaura-la en una base de dades de prova i compara el nombre de files.

**e.1 · Comptes.** L'**alta**: `newusers` o un guió que llegeix un CSV, amb contrasenyes diferents i `chage -d 0` perquè les canviïn en entrar. La **baixa**: bloquejar (`usermod -L -e 1`), no esborrar, perquè es conserven els fitxers. Després, `shred -u` del fitxer que tenia contrasenyes.

**f.1 · Webmin** (port 10000). Instal·la'l, limita **quines IP** hi poden entrar, crea la tasca a *Scheduled Cron Jobs* i comprova que surt a `crontab -l`.

**g.1 · Programador de tasques.** *Crea una tasca…* (no la bàsica):

| Pestanya | Què hi va |
|---|---|
| General | Nom, compte i *Executa tant si l'usuari ha iniciat la sessió com si no* |
| Desencadenadors | Diàriament, repetida cada 15 minuts, indefinidament |
| Accions | `powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\Scripts\Comprova-MacPortaEnllac.ps1` |
| Configuració | No iniciar-ne una altra si ja s'executa; aturar-la si dura més de 5 minuts |

El guió va en una carpeta on només poden escriure els administradors. L'**historial** està desactivat per defecte: activa'l.

**h.1 · Inventari.** Per a cada tasca: màquina, què fa, quan, compte, registre, com es comprova i què fer si falla.

## Com es llegeix una línia de cron

| minut | hora | dia del mes | mes | dia de la setmana | Vol dir |
|---|---|---|---|---|---|
| `30` | `2` | `*` | `*` | `*` | Cada dia a les 2:30 |
| `0` | `8,14` | `*` | `*` | `1-5` | A les 8:00 i a les 14:00, de dilluns a divendres |

## Ordres que cal conèixer

| Per a… | Linux | Windows |
|---|---|---|
| Qui pot programar | `/etc/cron.allow` · `/etc/at.allow` | Administradors |
| Compte de servei | `useradd -r -s /usr/sbin/nologin` | `SYSTEM` · compte de servei |
| Còpia de la base de dades | `mysqldump --single-transaction` | — |
| Comptes a partir d'un fitxer | `newusers` · `chpasswd` · `chage -d 0` | (RA7, e.3) |
| Veure les tasques | `crontab -l -u usuari` · `systemctl list-timers` | `Get-ScheduledTask` · `taskschd.msc` |
| Resultat d'una tasca | El registre | Historial · `Get-ScheduledTaskInfo` |

## Els cinc errors més habituals

1. Executar-ho tot com a `root` o `SYSTEM` sense necessitat.
2. Contrasenyes dins del guió o a la línia de cron.
3. Còpies sense **rotació** o que no s'han provat de **restaurar**.
4. Programar un guió **interactiu**: es queda esperant i no fa res.
5. Tasques sense **registre**: si fallen, ningú no ho sap.

## Si no funciona

| Què veus | Què has de mirar |
|---|---|
| *You are not allowed to use this program (crontab)* | L'usuari no és a `cron.allow`. A la prova negativa, és el que ha de passar |
| `at` encara deixa programar a tothom | Els permisos d'`at.allow` (644) i que el fitxer existeixi |
| La còpia no és al TrueNAS | El registre: l'NFS no està muntat o `copies` no hi pot escriure |
| `newusers`: *invalid line* | El nombre de dos punts: entre la contrasenya i el nom n'hi van **tres** |
| La tasca de Windows no acaba mai | El guió és interactiu: té una finestra o un `Read-Host` |
| `LastTaskResult` no és 0 | El registre del guió. 1 = error, 2 = la MAC ha canviat |

## Abans de lliurar

- **c.1:** contingut i permisos de `cron.allow` i `at.allow`, el compte i la prova negativa amb `crontab` i `at`.
- **d.1:** guió, línia de cron, diverses còpies, registre amb `OK` i recomptes de la restauració.
- **e.1:** fitxer d'entrada, comptes creats, un compte bloquejat i una segona execució sense duplicats.
- **f.1:** accés restringit, la tasca al formulari i la mateixa línia a `crontab -l`.
- **g.1:** captures de les pestanyes, historial, `Get-ScheduledTaskInfo` i registre.
- **h.1:** la taula amb **totes** les tasques, de Linux i de Windows, sense contrasenyes.
