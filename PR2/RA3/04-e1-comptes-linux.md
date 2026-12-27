[M06](../../README.md) › **Projecte 2 (PR2)** › [RA3 · Automatització de tasques](README.md)

[← Anterior: d.1](03-d1-copia-bbdd.md) · [Inici](README.md) · [Següent: f.1 →](05-f1-eina-grafica-linux.md)

# e.1 · Automatitzar l'alta i la baixa de comptes a Linux a partir d'un fitxer

> **Què has de saber:** Donar d'alta molts usuaris alhora en un Linux del PR2 a partir d'un fitxer (newusers, chpasswd o un guió), i donar-los de baixa de la mateixa manera, de forma repetible i segura.

**Què demana la rúbrica:** *Proposta PR2 (fila nova, criteri e del currículum): automatitza l'alta i la baixa de comptes a Linux a partir d'un fitxer (`newusers` / `chpasswd` o un guió).*

### Què és

Donar d'alta 30 usuaris a mà amb `adduser` és lent i fàcil d'equivocar-se. Linux té eines per fer-ho **a partir d'un fitxer**:

| Eina | Què fa | Format de cada línia |
|---|---|---|
| `newusers` | Crea (o actualitza) usuaris | El de `/etc/passwd`: `nom:contrasenya:UID:GID:comentari:home:shell` |
| `chpasswd` | Canvia contrasenyes | `nom:contrasenya` |
| Un guió (bash) | El que vulguis: crear, afegir a grups, forçar canvi de contrasenya, esborrar | El que triïs (per exemple, CSV) |

A Windows, l'alta d'usuaris a l'Active Directory amb un formulari és de la RA7 (e.3). Aquí es fa **a Linux**.

### Com es fa al PR2

En un Linux del PR2 (per exemple, UDG) *[FICTÍCIA]*:

#### 1. Amb newusers

Fitxer `alta.txt` (deixant buits UID i GID, el sistema els tria):

```text
anna.puig:Canvia-1234:::Anna Puig:/home/anna.puig:/bin/bash
bernat.soler:Canvia-5678:::Bernat Soler:/home/bernat.soler:/bin/bash
```

Entre la contrasenya i el nom hi ha **tres** dos punts seguits (UID i GID buits). Amb un de més, `newusers` respon `invalid line` i no crea cap usuari.

```bash
sudo chmod 600 alta.txt
sudo newusers alta.txt
sudo chage -d 0 anna.puig ; sudo chage -d 0 bernat.soler    # han de canviar la contrasenya en entrar
getent passwd anna.puig bernat.soler
shred -u alta.txt                                             # el fitxer tenia contrasenyes
```

#### 2. Amb un guió (alta i baixa)

Fitxer `usuaris.csv`:

```text
accio,usuari,nom,grup
alta,carla.vidal,Carla Vidal,comercial
alta,dani.roca,Dani Roca,comercial
baixa,bernat.soler,,
```

`/usr/local/sbin/comptes.sh`:

```bash
#!/bin/bash
set -u
LOG=/var/log/comptes.log
tail -n +2 "$1" | while IFS=, read -r accio usuari nom grup; do
  case "$accio" in
    alta)
      getent group "$grup" >/dev/null || groupadd "$grup"
      if id "$usuari" &>/dev/null; then echo "$(date +%F\ %T) JA EXISTEIX $usuari" >> "$LOG"; continue; fi
      useradd -m -s /bin/bash -c "$nom" -G "$grup" "$usuari"
      pass=$(openssl rand -base64 12)
      echo "$usuari:$pass" | chpasswd
      chage -d 0 "$usuari"
      echo "$usuari:$pass" >> /root/contrasenyes-inicials.txt
      echo "$(date +%F\ %T) ALTA $usuari ($grup)" >> "$LOG" ;;
    baixa)
      usermod -L -e 1 "$usuari" && echo "$(date +%F\ %T) BAIXA $usuari (bloquejat)" >> "$LOG" ;;
  esac
done
chmod 600 /root/contrasenyes-inicials.txt
```

```bash
sudo bash /usr/local/sbin/comptes.sh usuaris.csv
sudo tail /var/log/comptes.log
```

**Per què la baixa bloqueja i no esborra.** En una empresa, quan algú marxa primer es **bloqueja** el compte (`usermod -L -e 1`): així no pot entrar, però es conserven els fitxers per si cal recuperar-ne res. Esborrar-lo (`userdel -r`) és un pas posterior.

### Com es comprova

- El fitxer d'entrada i l'ordre o el guió.
- `getent passwd`, `id usuari` i `chage -l usuari` dels comptes nous.
- Una prova d'inici de sessió (`su - carla.vidal`): demana canviar la contrasenya.
- La baixa: `passwd -S bernat.soler` (`L`, bloquejat) i el registre.
- Tornar a executar el guió no crea duplicats (`JA EXISTEIX` al registre).

### Errors habituals

- Deixar fitxers amb contrasenyes llegibles per tothom.
- Contrasenyes iguals per a tothom i sense obligar a canviar-les.
- Un guió que falla a la segona execució perquè l'usuari ja existeix.


---
[← Anterior: d.1](03-d1-copia-bbdd.md) · [Inici](README.md) · [Següent: f.1 →](05-f1-eina-grafica-linux.md)
