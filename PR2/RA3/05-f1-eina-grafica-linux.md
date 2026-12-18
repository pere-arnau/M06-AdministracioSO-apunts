[M06](../../README.md) › **Projecte 2 (PR2)** › [RA3 · Automatització de tasques](README.md)

[← Anterior: e.1](04-e1-comptes-linux.md) · [Inici](README.md) · [Següent: g.1 →](06-g1-programador-tasques-mac.md)

# f.1 · Instal·lar i configurar una eina gràfica de planificació a Linux

> **Què has de saber:** Instal·lar en un Linux del PR2 una eina gràfica per gestionar les tasques programades (per exemple, el mòdul de tasques de Webmin), programar-hi una tasca, i comprovar que el que es fa a l'eina gràfica és el mateix que hi ha a cron.

**Què demana la rúbrica:** *Proposta PR2 (fila nova, criteri f del currículum): instal·la i configura una eina gràfica de planificació a Linux (per exemple, Zeit o el mòdul de cron de Webmin).*

### Què és

Les tasques programades de Linux són línies de text (`crontab`). Una **eina gràfica** les mostra en un formulari: tries el minut, l'hora i els dies amb caselles, i ella escriu la línia de cron. Va bé per a qui no recorda la sintaxi i per **revisar** d'un cop d'ull totes les tasques d'un servidor.

| Eina | Tipus | On va bé |
|---|---|---|
| **Webmin** (*Scheduled Cron Jobs*) | Web, port 10000 | Servidors sense escriptori; es fa servir des del navegador |
| **Zeit** | Aplicació d'escriptori (KDE) | Un Linux amb escriptori |

L'eina gràfica **no** substitueix cron: és una altra manera d'editar el mateix fitxer. Per això es comprova amb `crontab -l`.

### Com es fa al PR2

En un servidor Linux del PR2 *[FICTÍCIA]*:

#### 1. Instal·lar Webmin (repositori oficial)

```bash
curl -o webmin-setup-repo.sh https://raw.githubusercontent.com/webmin/webmin/master/webmin-setup-repo.sh
sudo sh webmin-setup-repo.sh
sudo apt-get install webmin --install-recommends      # Ubuntu
# sudo dnf install webmin                             # AlmaLinux
sudo ss -tlnp | grep 10000
```

Obre `https://<servidor>:10000` i entra amb un usuari que tingui `sudo`.

#### 2. Restringir-hi l'accés

Webmin dona control total del servidor. Limita qui hi pot arribar: *Webmin → Webmin Configuration → IP Access Control* → només la xarxa d'administració (per exemple, la Green). Al tallafocs, el port 10000 **no** s'obre cap a fora.

#### 3. Programar una tasca

*System → Scheduled Cron Jobs → Create a new scheduled cron job*:

| Camp | Valor *[FICTÍCIA]* |
|---|---|
| *Execute cron job as* | `copies` |
| *Command* | `/usr/local/bin/espai-disc.sh` |
| *Times and dates* | *Times and dates selected below*: minut 0, hores 8 i 14, dies laborables |

Desa. Prova-la amb *Run Now*.

#### 4. Comprovar que és cron

```bash
sudo crontab -l -u copies
# 0 8,14 * * 1-5 /usr/local/bin/espai-disc.sh
```

### Com es comprova

- La instal·lació (`ss -tlnp`, pàgina d'inici de Webmin) i la restricció d'accés per IP.
- La tasca creada al formulari i la mateixa línia a `crontab -l`.
- L'execució (*Run Now* o el registre de la tasca).

### Errors habituals

- Deixar Webmin accessible des de qualsevol xarxa.
- Crear la tasca com a `root` sense necessitat.
- No comprovar que la tasca s'ha escrit a cron.


---
[← Anterior: e.1](04-e1-comptes-linux.md) · [Inici](README.md) · [Següent: g.1 →](06-g1-programador-tasques-mac.md)
