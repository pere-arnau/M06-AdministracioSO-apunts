[M06](../../README.md) › **Projecte 2 (PR2)** › [RA3 · Automatització de tasques](README.md)

# Resum · PR2 · RA3 · Automatització de tasques

[Inici](README.md)

Aquest resum recull el que has de saber i fer a la RA3 del PR2. Tens la teoria a la pàgina de [teoria](01-teoria-automatitzacio-pr2.md) i el detall de cada apartat a la [wiki](README.md).

## La idea en un paràgraf

Automatitzar estalvia feina i errors, però una tasca que s'executa sola és un risc si no es controla. Per això, al PR2: **només qui cal** pot programar tasques (`cron.allow`, `at.allow`) i cada tasca s'executa amb un **compte de servei** amb els permisos justos. La **còpia de la base de dades** va cada nit al TrueNAS, amb **rotació** i una **prova de restauració**. Els **comptes** de Linux es creen i es bloquegen a partir d'un fitxer. Les tasques també es poden gestionar amb **eines gràfiques** (Webmin, Programador de tasques). I totes queden **documentades**: què fan, quan, amb quin compte i on deixen el registre.

## Apartats, què fer i com comprovar-ho

| Apartat | Què has de fer | Comprovació principal |
|---|---|---|
| c.1 | `cron.allow`, `at.allow` i un compte de servei | Prova negativa amb un usuari normal |
| d.1 | `mysqldump` diari al TrueNAS, rotació i restauració | Fitxers al TrueNAS, registre i recomptes iguals |
| e.1 | Alta i baixa de comptes a Linux a partir d'un fitxer | `getent passwd` · `chage -l` · `passwd -S` |
| f.1 | Webmin (o Zeit) i una tasca creada amb l'eina | La mateixa línia a `crontab -l` |
| g.1 | Guió de la MAC al Programador de tasques | Historial i `LastTaskResult` 0 |
| h.1 | Taula de totes les tasques | Coherent amb les altres files |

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
