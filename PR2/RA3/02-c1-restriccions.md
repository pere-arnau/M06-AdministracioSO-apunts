[M06](../../README.md) › **Projecte 2 (PR2)** › [RA3 · Automatització de tasques](README.md)

[← Anterior: Context](00-infraestructura.md) · [Inici](README.md) · [Següent: d.1 →](03-d1-copia-bbdd.md)

# c.1 · Restriccions de seguretat a les tasques programades

> **Què has de saber:** Decidir qui pot programar tasques en un servidor del PR2 (cron.allow, cron.deny, at.allow, at.deny), fer que cada tasca s'executi amb un compte amb els permisos justos, i demostrar-ho amb una prova positiva i una de negativa.

**Què demana la rúbrica:** *Proposta PR2 (fila nova, criteri c del currículum): aplica restriccions de seguretat a les tasques programades: compte amb el mínim de privilegis i `cron.allow` / `at.deny`.*

### Què és

Al PR1 vas aprendre que una tasca automàtica s'ha d'executar amb **els permisos justos**. Ara ho apliques de veritat, amb dues mesures:

1. **Qui pot programar.** Per defecte, a Ubuntu i AlmaLinux, **qualsevol usuari** pot fer `crontab -e` i `at`. En un servidor, això és un risc: un compte compromès pot deixar-hi una tasca que es repeteix cada minut (és la *persistència* de la RA2, h.1). Els fitxers `/etc/cron.allow` i `/etc/cron.deny` (i `at.allow`, `at.deny`) ho limiten.
2. **Amb quin compte s'executa.** Una tasca no ha de córrer com a `root` si no ho necessita. Es crea un **compte de servei** amb només els permisos que la tasca demana.

**Com decideix el sistema** (cron i at funcionen igual):

| Existeix… | Qui pot programar |
|---|---|
| `cron.allow` | **Només** els usuaris que hi surten (i `root`) |
| Només `cron.deny` | Tothom **menys** els que hi surten |
| Cap dels dos | Depèn de la distribució: a Ubuntu i AlmaLinux, tothom |

`cron.allow` és més segur: el que no hi és, no pot. És la mateixa idea del tallafocs: **denegar per defecte**.

### Com es fa al PR2

Al servidor de la base de dades del PR2.1 (per exemple, `ha1`) *[FICTÍCIA]*:

#### 1. Un compte per a les còpies

```bash
sudo useradd -r -m -d /var/lib/copies -s /usr/sbin/nologin copies    # compte de sistema, sense inici de sessió
sudo install -d -o copies -g copies -m 700 /var/lib/copies/registre
```

Aquest és el compte que farà la còpia de la [d.1](03-d1-copia-bbdd.md): no és `root` i no pot iniciar sessió.

#### 2. Qui pot programar

```bash
echo -e "root\ncopies" | sudo tee /etc/cron.allow
sudo chmod 644 /etc/cron.allow
sudo install -m 644 /dev/null /etc/at.allow    # at.allow buit: només root pot fer servir at
```

> **Per què `at.allow` buit i no `at.deny`.** `at` mira primer `at.allow`: si existeix, només hi poden els usuaris que hi surten (aquí, cap) i `root`. Si no existeix, mira `at.deny` i deixa tothom menys els que hi surten. Per tancar `at` a tothom, `at.allow` buit és el més segur; `at.deny` serveix per treure'n usuaris concrets.

> **Per què 644 i no 600.** A Ubuntu, `crontab` i `at` no llegeixen aquests fitxers com a `root`. Amb permisos 600 no els poden obrir: `crontab` barra també l'usuari `copies`, i `at` fa el contrari i **deixa passar tothom**. Amb 644 només `root` els pot canviar, i les eines els poden llegir.

> A AlmaLinux, `at` és el paquet `at` i el servei `atd`. A Ubuntu, `at` ja hi és o s'instal·la amb `apt install at`.

#### 3. Mirar les tasques que ja hi havia

`cron.allow` diu qui pot programar **a partir d'ara**. Una tasca que un usuari ja tenia es continua executant, encara que ell no surti a la llista. A Ubuntu, a més, l'ordre `crontab` es nega a tocar-la, també amb `sudo crontab -r -u`. Per això es miren els fitxers directament:

```bash
sudo ls -l /var/spool/cron/crontabs/          # Ubuntu; a AlmaLinux, /var/spool/cron/
sudo cat /var/spool/cron/crontabs/alumne      # què feia la tasca que sobra
sudo rm /var/spool/cron/crontabs/alumne       # i només llavors, esborrar-la
```

#### 4. La prova positiva i la negativa

```bash
sudo crontab -u copies -l                 # root pot gestionar el crontab de copies
sudo -u alumne crontab -e                 # alumne NO és a cron.allow
# You (alumne) are not allowed to use this program (crontab)
echo "date" | sudo -u alumne at now + 1 minute
# You do not have permission to use at.
```

### Com es comprova

- El contingut de `cron.allow` i `at.allow`, amb els permisos.
- El compte de servei (`id copies`, `getent passwd copies`) i per què no pot iniciar sessió.
- La prova negativa amb un usuari normal (crontab i at).
- La prova positiva: la tasca de `copies` funciona (es veu a la d.1).

### Errors habituals

- Crear `cron.allow` buit: ningú (llevat de `root`) podrà programar res.
- Posar permisos 600 a `at.allow` en un Ubuntu: `at` queda obert a tothom. Per això cal fer sempre la prova negativa.
- Executar la còpia com a `root` «perquè funciona».
- Creure que `cron.allow` atura les tasques que ja hi havia.
- Oblidar `at`: restringir cron però deixar `at` obert a tothom.


---
[← Anterior: Context](00-infraestructura.md) · [Inici](README.md) · [Següent: d.1 →](03-d1-copia-bbdd.md)
