# Demo 3 · Apagada automàtica del Proxmox: programar-la i comprovar-la sense apagar

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** b.1 · b.2  
    :lucide-clock-3: **Durada aproximada:** 60–75 min  
    :lucide-calendar: **Sessió 2 · CPD**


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

Programar amb ordres l'**apagada automàtica** del node Proxmox de dilluns a divendres a les 21:00 (b.1) i fer **totes les comprovacions prèvies** (b.2): calendari, execució a mà, prova amb cron a una hora propera, condicions (còpia en curs i excepció manual) i cancel·lació.

**L'apagada és simulada.** El Proxmox és compartit i no es pot apagar de veritat. El guió fa tot el procés, però en lloc d'apagar crida `shutdown -k` (només avisa) i ho escriu al registre. **L'evidència és el registre.** Explica-ho a la classe a l'inici: amb el paràmetre `real` apagaria, però aquest curs **no s'ha de fer servir mai**.

## Què necessites

- Accés com a root a la shell del node Proxmox.
- Una VM petita al node (per provar la condició de còpia al pas 8).
- Haver configurat a la RA2 (demo 9) l'ordre i els temps d'aturada dels convidats. Si no ho tens, el pas 9 t'ho recorda.

## Com obrir les eines

- **Shell del node:** navegador → `https://<IP_PROXMOX>:8006` → usuari `root`, reialme *Linux PAM* → selecciona el node (columna esquerra) → botó **>_ Shell**. També `ssh root@<IP_PROXMOX>`.
- **Editor al node:** `nano <fitxer>` (al node ja ets root: no cal `sudo`).

### Pas 1 · Zona horària del node

<span class="etq etq-maquina">Màquina</span> Node Proxmox. **Eina:** shell del node.

```bash
timedatectl
timedatectl set-timezone Europe/Madrid
```

<span class="etq etq-fa">Què fa</span> Comprova (i corregeix) la zona horària del node.

<span class="etq etq-veure">Què has de veure</span> `Time zone: Europe/Madrid`. **Alternativa gràfica:** node → *Sistema → Hora → Edita*.

### Pas 2 · El guió d'apagada

<span class="etq etq-maquina">Màquina</span> Node Proxmox. **Eina:** shell del node i nano.

```bash
nano /usr/local/sbin/apagada-jornada.sh
```

Escriu-hi aquest guió (és el mateix de la guia de l'alumnat, pàgina b.1):

```bash
#!/usr/bin/env bash
# Apagada programada del node Proxmox en acabar la jornada (RA3 b.1)
# Ús: apagada-jornada.sh          -> apagada SIMULADA: avisa i ho registra, NO apaga (curs 2026-27)
#     apagada-jornada.sh real     -> apagada real i ordenada (només en un servidor propi)
set -u
MODE="${1:-simulada}"
AVIS=10                     # minuts d'avís
ESPERA_MAX=12               # vegades que esperem 5 minuts si hi ha una còpia (12 x 5 = 1 hora)

# 1) Excepció manual: si algú ha de treballar fins tard, crea /root/NO_APAGAR
if [ -e /root/NO_APAGAR ]; then
    logger -t apagada-jornada "Existeix /root/NO_APAGAR: avui no s'apaga"
    rm -f /root/NO_APAGAR
    exit 0
fi

# 2) No apaguem enmig d'una còpia de seguretat (g.1)
n=0
while pgrep -f vzdump >/dev/null && [ "$n" -lt "$ESPERA_MAX" ]; do
    logger -t apagada-jornada "Còpia (vzdump) en curs: espero 5 minuts"
    sleep 300; n=$((n+1))
done
if pgrep -f vzdump >/dev/null; then
    logger -t apagada-jornada "La còpia continua després d'una hora: avui no s'apaga"
    exit 0
fi

# 3) Apagada simulada (per defecte): només l'avís (shutdown -k no apaga)
if [ "$MODE" != "real" ]; then
    logger -t apagada-jornada "SIMULADA: s'apagaria d'aquí a $AVIS minuts"
    /sbin/shutdown -k +"$AVIS" "Apagada SIMULADA del CPD: el node NO s'apagarà"
    exit 0
fi

# 4) Apagada real i ordenada (només amb el paràmetre real)
logger -t apagada-jornada "Apagada programada d'aquí a $AVIS minuts"
/sbin/shutdown -h +"$AVIS" "Apagada programada del CPD d'aquí a $AVIS minuts. Deseu la feina."
```

Desa i surt. Després:

```bash
chown root:root /usr/local/sbin/apagada-jornada.sh
chmod 750 /usr/local/sbin/apagada-jornada.sh
bash -n /usr/local/sbin/apagada-jornada.sh && echo "sintaxi correcta"
ls -l /usr/local/sbin/apagada-jornada.sh
```

<span class="etq etq-fa">Què fa</span> Fa el guió propietat de root, executable només per root i el seu grup; `bash -n` comprova la sintaxi **sense executar-lo**.

<span class="etq etq-veure">Què has de veure</span> `sintaxi correcta` i `-rwxr-x--- 1 root root`.

<span class="etq etq-falla">Si no surt</span> `bash -n` indica la línia de l'error: sovint una cometa que no tanca. Si l'has copiat d'un PDF, revisa que les cometes siguin `'` i `"` normals.

### Pas 3 · Executar-lo a mà (apagada simulada, no apaga)

<span class="etq etq-maquina">Màquina</span> Node Proxmox. **Eina:** shell del node.

```bash
/usr/local/sbin/apagada-jornada.sh
journalctl -t apagada-jornada -n 3 --no-pager
```

<span class="etq etq-fa">Què fa</span> Sense paràmetre, el guió fa l'**apagada simulada**: crida `shutdown -k`, que **només envia el missatge d'avís** a les sessions obertes, sense apagar. Després es llegeix el registre del guió.

<span class="etq etq-veure">Què has de veure</span> A la pantalla, el missatge de difusió (*Broadcast message*) *«Apagada SIMULADA del CPD: el node NO s'apagarà»* i, al registre, `SIMULADA: s'apagaria d'aquí a 10 minuts`.

Després, treu l'avís pendent (perquè no torni a sortir d'aquí a 10 minuts):

```bash
shutdown -c
```

<span class="etq etq-falla">Si no surt</span> Si veus *Shutdown scheduled* sense la paraula SIMULADA, **cancel·la immediatament** amb `shutdown -c`: al guió hi ha `-h` on hauria de dir `-k` (bloc 3), o has escrit `real`.

### Pas 4 · Validar el calendari abans de programar-lo (b.2)

<span class="etq etq-maquina">Màquina</span> Node Proxmox. **Eina:** shell del node.

```bash
systemd-analyze calendar "Mon..Fri 21:00" --iterations=5
```

<span class="etq etq-fa">Què fa</span> Mostra les cinc properes vegades que toca «dilluns a divendres a les 21:00», en hora local. És el mateix calendari que la línia de cron `0 21 * * 1-5` del pas següent.

<span class="etq etq-veure">Què has de veure</span> Cinc dies feiners a les 21:00 (cap dissabte ni diumenge), en hora d'aquí (CET).

<span class="etq etq-falla">Si no surt</span> Si l'hora surt en UTC o una hora diferent, torna al pas 1.

### Pas 5 · Programar-lo amb cron

<span class="etq etq-maquina">Màquina</span> Node Proxmox. **Eina:** shell del node i nano.

```bash
systemctl status cron --no-pager
nano /etc/cron.d/apagada-jornada
```

Escriu-hi:

```text
# Apagada SIMULADA del node Proxmox de dilluns a divendres a les 21:00 (RA3 b.1)
# minut hora dia_mes mes dia_setmana usuari ordre
0 21 * * 1-5 root /usr/local/sbin/apagada-jornada.sh
```

Desa i surt. Després:

```bash
chmod 644 /etc/cron.d/apagada-jornada
ls -l /etc/cron.d/apagada-jornada
cat /etc/cron.d/apagada-jornada
```

<span class="etq etq-fa">Què fa</span> La primera ordre comprova que el servei cron funciona. El fitxer diu a cron: el minut 0 de les 21 h, qualsevol dia del mes, qualsevol mes, de dilluns (1) a divendres (5), com a `root`, executa el guió **sense paràmetre** (apagada simulada).

<span class="etq etq-veure">Què has de veure</span> `active (running)` a cron; el fitxer amb permisos `-rw-r--r-- 1 root root` i la línia sense errors.

Explica a la classe: als fitxers de `/etc/cron.d/` hi ha un camp més que al `crontab` d'un usuari, l'**usuari** (`root`). cron llegeix el fitxer sol, no cal reiniciar res.

<span class="etq etq-falla">Si no surt</span> Si `systemctl status cron` diu *not found*, instal·la'l amb `apt install cron`. Si el nom del fitxer té un punt (per exemple `apagada.cron`), cron l'ignora: posa-li un nom sense punt.

<span class="etq etq-grafic">Sense alternativa gràfica</span> La interfície web de Proxmox no gestiona les tasques del sistema. Tampoc cal: la lletra B de la rúbrica demana **ordres**.

### Pas 6 · Provar cron a una hora propera (b.2)

<span class="etq etq-maquina">Màquina</span> Node Proxmox. **Eina:** shell del node.

```bash
date '+%H:%M'
```

<span class="etq etq-fa">Què fa</span> Mostra l'hora d'ara. Suma-hi **dos minuts**. Per exemple, si diu `18:40`, l'hora de prova és `18:42` (minut `42`, hora `18`).

```bash
echo "42 18 * * * root /usr/local/sbin/apagada-jornada.sh" > /etc/cron.d/prova-apagada
cat /etc/cron.d/prova-apagada
```

<span class="etq etq-fa">Què fa</span> Crea una línia **temporal** de cron que executarà el guió a l'hora de prova. Canvia `42 18` per la teva hora (**el minut va primer**).

Espera que passi l'hora de prova i un minut més. Després:

```bash
journalctl -t apagada-jornada -n 3 --no-pager
journalctl -u cron -n 5 --no-pager
rm /etc/cron.d/prova-apagada
shutdown -c
```

<span class="etq etq-veure">Què has de veure</span> `SIMULADA: s'apagaria d'aquí a 10 minuts` amb l'hora de prova, i a cron una línia `(root) CMD (/usr/local/sbin/apagada-jornada.sh)`. Això prova que **cron executa el guió sol**. Després s'esborra la línia temporal i es treu l'avís.

<span class="etq etq-falla">Si no surt</span> Si no hi ha res al registre, revisa que el minut i l'hora no estiguin girats i que l'hora no hagi passat ja. Torna-ho a provar amb dos minuts més.

### Pas 7 · Provar les condicions (b.2)

<span class="etq etq-maquina">Màquina</span> Node Proxmox. **Eina:** shell del node (dues pestanyes o dues finestres).

**a) Excepció manual:**

```bash
touch /root/NO_APAGAR
/usr/local/sbin/apagada-jornada.sh
journalctl -t apagada-jornada -n 1 --no-pager
ls /root/NO_APAGAR
```

<span class="etq etq-veure">Què has de veure</span> `Existeix /root/NO_APAGAR: avui no s'apaga` i `ls: cannot access '/root/NO_APAGAR'` (el guió l'ha esborrat: l'endemà torna a funcionar).

**b) Còpia en curs.** A la **primera** finestra:

```bash
vzdump <ID_PETIT> --storage local --mode snapshot --compress zstd
```

Mentre corre, a la **segona** finestra:

```bash
/usr/local/sbin/apagada-jornada.sh
```

<span class="etq etq-veure">Què has de veure</span> A la segona finestra, el guió es queda esperant; al registre (`journalctl -t apagada-jornada -f` en una tercera, o després), `Còpia (vzdump) en curs: espero 5 minuts`. Quan la còpia acaba i passen els 5 minuts, fa l'avís simulat. Treu-lo amb `shutdown -c`.

Després, esborra la còpia de prova: *local → Còpies de seguretat* → selecciona-la → **Elimina**.

<span class="etq etq-falla">Si no surt</span> Si la VM és tan petita que la còpia acaba abans d'executar el guió, fes-ho amb una VM més gran o executa el guió primer i la còpia just després (la detectarà a la següent comprovació).

### Pas 8 · Si fos real: seria ordenada? Es pot cancel·lar?

<span class="etq etq-maquina">Màquina</span> Node Proxmox. **Eina:** shell del node.

```bash
for id in $(qm list | awk 'NR>1 {print $1}'); do echo "VM $id: $(qm config $id | grep -E '^(onboot|startup|agent)' | paste -sd' ')"; done
shutdown -h +30 "Prova de cancel·lació: NO s'apagarà"
shutdown -c "Apagada cancel·lada"
```

<span class="etq etq-fa">Què fa</span> Llista per a cada VM l'arrencada automàtica, l'ordre i els temps (`startup`) i l'agent; després programa una apagada real d'aquí a 30 minuts i **la cancel·la** de seguida.

**Compte:** executa la segona i la tercera ordre **seguides**. Si tens dubtes, salta-te-les i explica-les a la pissarra.

<span class="etq etq-veure">Què has de veure</span> Cada VM important amb `startup: order=...,down=...` (de la RA2, demo 9); els missatges d'apagada programada i de cancel·lació.

Pregunta a la classe: *quines VM es tallarien si l'apagada fos real i no tinguessin agent ni un temps `down` prou llarg?*

### Pas 9 · Què es demostrarà l'endemà (b.1)

<span class="etq etq-maquina">Màquina</span> Node Proxmox. **Eina:** shell del node.

Explica (i, si ja ha passat una nit, executa):

```bash
journalctl -t apagada-jornada --since yesterday --no-pager
journalctl -u cron --since yesterday --no-pager | grep apagada
```

<span class="etq etq-veure">Què has de veure (després de la primera nit)</span> La línia *SIMULADA: s'apagaria d'aquí a 10 minuts* a les 21:00 i la línia de cron que va llançar el guió a les 21:00. **Aquesta és l'evidència de b.1**: la tasca s'ha executat sola a l'hora prevista.

**Alternativa amb un systemd timer:** a la guia de l'alumnat (pàgina b.1, apartat 3) hi ha el `.service` i el `.timer` equivalents. Si algun alumne ho fa amb timer, l'evidència és la mateixa més `systemctl list-timers apagada-jornada.timer` (columna LAST).

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. `timedatectl` → Europe/Madrid → si no, pas 1.
2. `bash -n` del guió diu *sintaxi correcta* i els permisos són `rwxr-x---` → si no, pas 2.
3. Executat a mà, el guió escriu *SIMULADA* al registre i no apaga → si no, pas 3.
4. `/etc/cron.d/apagada-jornada` amb `0 21 * * 1-5 root ...` i permisos 644 → si no, passos 4–5.
5. La línia temporal de cron ha deixat *SIMULADA* al registre a l'hora de prova i ja està esborrada → si no, pas 6.
6. Les dues condicions apareixen al registre → si no, pas 7.
7. Abans de marxar, cap apagada pendent: si en dubtes, executa `shutdown -c` (cancel·la qualsevol apagada programada).
