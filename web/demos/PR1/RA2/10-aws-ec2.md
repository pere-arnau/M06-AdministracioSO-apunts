# Demo 10 · AWS: el servidor web US1 a EC2

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** d.4 · g.4  
    :lucide-clock-3: **Durada aproximada:** 45–60 min  
    :lucide-calendar: **Sessió 6 · Núvol**


!!! warning "Avís"
    Les ordres d'aquesta demo s'han contrastat amb la documentació oficial, però **no s'han provat al laboratori**. Fes-la sencera una vegada abans de la classe, amb el teu portàtil, i apunta qualsevol diferència.

## Valors d'aquesta demo

| Element | Valor de la demo | Comentari |
|---|---|---|
| Regió | La que us indiqui el professorat (p. ex. `us-east-1` a AWS Academy) | |
| AMI | Ubuntu Server (p. ex. 22.04 o 24.04 LTS) | |
| Tipus d'instància | `t2.micro` o `t3.micro` | Els més econòmics |
| Nom de la instància | `US1-AWS-G0` | |
| Parell de claus | `pr1-g0` → fitxer `pr1-g0.pem` | No es comparteix mai |
| IP del portàtil del professor | `<LA_MEVA_IP>` | Per a la regla SSH (la veus a *My IP* de la consola) |
| Domini | `amazon.<domini_del_grup>` *[FICTÍCIA]* | Registre A cap a l'Elastic IP |

**Costos:** atura la instància en acabar (*Stop*). Les adreces IPv4 públiques, també les Elastic IP, tenen cost. *Terminate* esborra la instància per sempre.

## Com obrir les eines

- **Consola d'AWS:** navegador → la consola (o el *Learner Lab* d'AWS Academy → *Start Lab* → *AWS*). A dalt, el cercador de serveis: escriu **EC2**.
- **Terminal del portàtil:** a Windows, PowerShell (té `ssh` i `curl.exe`); a Linux o macOS, *Terminal*.

## Objectiu

Crear una instància **EC2** Ubuntu amb **Elastic IP**, un **grup de seguretat** amb només els ports necessaris i **Apache2** habilitat (d.4), i comprovar-ho **des de fora d'AWS** i després d'un reinici (g.4).

## Què necessites

- Un compte d'AWS (o AWS Academy) amb permís per crear instàncies.
- El portàtil projectat, amb `ssh` i `curl`.

## Passos

### Pas 1 · Crear la instància

<span class="etq etq-maquina">Màquina</span> Consola d'AWS. **Eina:** EC2 → **Instàncies** → **Llança instàncies** (*Launch instances*).

1. **Nom:** `US1-AWS-G0`.
2. **AMI:** Ubuntu Server (LTS).
3. **Tipus:** `t2.micro` o `t3.micro`.
4. **Parell de claus:** *Crea un parell de claus* → `pr1-g0`, tipus RSA o ED25519, format `.pem` → es descarrega `pr1-g0.pem`.
5. **Configuració de xarxa → Edita:** crea un **grup de seguretat** nou `sg-us1-g0` amb aquestes regles d'entrada:

| Tipus | Port | Origen |
|---|---|---|
| SSH | 22 | **My IP** (només la teva adreça) |
| HTTP | 80 | Anywhere (0.0.0.0/0) |
| HTTPS | 443 | Anywhere (0.0.0.0/0) |

6. **Llança la instància.**

<span class="etq etq-veure">Què has de veure</span> La instància en estat *Running* i les comprovacions d'estat en *2/2 checks passed* al cap d'un parell de minuts. Explica que el grup de seguretat és un **tallafoc amb estat**: les respostes surten soles.

### Pas 2 · L'Elastic IP

<span class="etq etq-maquina">Màquina</span> Consola d'AWS. **Eina:** EC2 → **Elastic IPs**.

1. **Assigna una adreça IP elàstica** (*Allocate Elastic IP address*) → *Assigna*.
2. Selecciona-la → **Accions → Associa l'adreça IP elàstica** → instància `US1-AWS-G0` → *Associa*.

<span class="etq etq-veure">Què has de veure</span> A la fitxa de la instància, *Adreça IPv4 pública* = l'Elastic IP. Apunta-la = `<ELASTIC_IP>`. Explica per què: sense Elastic IP, cada *Stop* + *Start* canvia la IP pública i el DNS deixaria d'apuntar-hi.

### Pas 3 · Entrar per SSH

<span class="etq etq-maquina">Màquina</span> Portàtil. **Eina:** terminal, a la carpeta on hi ha `pr1-g0.pem`.

A Linux o macOS:

```bash
chmod 600 pr1-g0.pem
ssh -i pr1-g0.pem ubuntu@<ELASTIC_IP>
```

A Windows (PowerShell), si `ssh` es queixa dels permisos de la clau:

```powershell
icacls .\pr1-g0.pem /inheritance:r /grant:r "$($env:USERNAME):(R)"
ssh -i .\pr1-g0.pem ubuntu@<ELASTIC_IP>
```

<span class="etq etq-fa">Què fa</span> `chmod 600` (o `icacls`) deixa la clau llegible només pel teu usuari; si no, SSH la rebutja. `ssh -i` entra amb la clau com a l'usuari `ubuntu`. La primera vegada, respon `yes` a la pregunta de l'empremta.

<span class="etq etq-veure">Què has de veure</span> El prompt `ubuntu@ip-172-31-...`. Fixa't que la IP **privada** de la instància (172.31.x.x) no és l'Elastic IP: AWS fa la traducció.

### Pas 4 · Instal·lar i habilitar Apache

<span class="etq etq-maquina">Màquina</span> Instància EC2. **Eina:** la sessió SSH.

```bash
sudo apt-get update
sudo apt-get install -y apache2
echo "<h1>US1 a AWS · grup 0</h1>" | sudo tee /var/www/html/index.html
sudo systemctl enable --now apache2
systemctl status apache2 --no-pager
ps -o pid,ppid,user,cmd -C apache2
sudo ss -tlpn | grep ':80'
sudo ufw status
```

<span class="etq etq-fa">Què fa</span> Instal·la Apache, canvia la pàgina d'inici, l'habilita i l'engega; mostra l'estat, els processos (pare root, fills www-data), el port 80 escoltant i l'estat del tallafoc de la VM.

<span class="etq etq-veure">Què has de veure</span> `active (running)`, `enabled`, el port 80 i `Status: inactive` a `ufw` (a les AMI d'Ubuntu ve desactivat). Si estigués actiu, caldria `sudo ufw allow 22,80,443/tcp`.

### Pas 5 · Provar des de fora (g.4)

<span class="etq etq-maquina">Màquina</span> Portàtil (no la instància). **Eina:** terminal i navegador.

```bash
curl -I http://<ELASTIC_IP>/
curl http://<ELASTIC_IP>/
```

A Windows, fes servir `curl.exe` en lloc de `curl`.

<span class="etq etq-fa">Què fa</span> Demana la capçalera i la pàgina des d'Internet: travessa el grup de seguretat, la traducció d'adreces i el tallafoc de la VM.

<span class="etq etq-veure">Què has de veure</span> `HTTP/1.1 200 OK` i *US1 a AWS · grup 0*. Obre-ho també al **mòbil**, amb les dades mòbils.

<span class="etq etq-falla">Si no surt</span> Si triga i dona *timeout*, falta la regla d'HTTP al grup de seguretat. Si dona *connection refused*, Apache no escolta. Ensenya com es diagnostica: el primer és un problema de tallafoc; el segon, del servei.

### Pas 6 · Demostrar el tallafoc

<span class="etq etq-maquina">Màquina</span> Consola d'AWS. **Eina:** EC2 → **Grups de seguretat** → `sg-us1-g0` → **Edita les regles d'entrada**.

Esborra la regla HTTP → *Desa*. Al portàtil, `curl -I -m 5 http://<ELASTIC_IP>/` (falla per *timeout*). Torna a afegir la regla HTTP (port 80, 0.0.0.0/0, i ::/0 si la instància té IPv6) → *Desa*. Torna a provar (funciona).

<span class="etq etq-veure">Què has de veure</span> El servei no ha canviat, però sense la regla no s'hi arriba. Pregunta: *quants tallafocs hi ha entre el mòbil i Apache?* (Dos: el grup de seguretat i `ufw`.)

### Pas 7 · Reinici i persistència

<span class="etq etq-maquina">Màquina</span> Instància i portàtil. **Eina:** SSH i terminal.

```bash
sudo reboot
```

Espera un minut i torna a entrar:

```bash
ssh -i pr1-g0.pem ubuntu@<ELASTIC_IP>
systemctl is-active apache2
systemd-analyze critical-chain apache2.service
exit
```

Al portàtil: `curl -I http://<ELASTIC_IP>/`.

<span class="etq etq-veure">Què has de veure</span> La **mateixa IP**, Apache `active` sense haver-lo engegat, la cadena d'arrencada i `200 OK` des de fora.

### Pas 8 · DNS, HTTPS i IPv6 (resum)

<span class="etq etq-maquina">Màquina</span> —. **Eina:** —.

Explica sense fer-ho (és feina del grup i d'altres RA): registre **A** de `amazon.<domini>` cap a l'Elastic IP; certificat **Let's Encrypt** amb `certbot --apache` (cal que el nom ja resolgui); **IPv6** a la VPC i la subxarxa, adreça a la instància, regles `::/0` i prova amb el mòbil. Mòduls `info`/`status`, autenticació bàsica i *digest* com a US1.

### Pas 9 · Aturar (costos)

<span class="etq etq-maquina">Màquina</span> Consola d'AWS. **Eina:** EC2 → Instàncies.

Selecciona la instància → **Estat de la instància → Atura** (*Stop*). **No** *Termina*.

<span class="etq etq-veure">Què has de veure</span> *Stopped*. L'Elastic IP continua associada. Recorda a l'alumnat que l'Elastic IP té cost encara que la instància estigui aturada; si no la necessiten més, *Desassocia* i *Allibera*.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. Instància *Running* amb Elastic IP (passos 1–2).
2. Apache habilitat (pas 4): `systemctl is-enabled apache2` per SSH.
3. Regla HTTP present al grup de seguretat (pas 6).
4. Instància aturada en acabar (pas 9).

## Què han d'entendre els alumnes

- A AWS hi ha dos tallafocs: el grup de seguretat i el de la VM.
- L'Elastic IP fa que l'adreça pública no canviï: imprescindible per al DNS.
- Les proves del g.4 es fan des de fora d'AWS.
- *Stop* atura; *Terminate* esborra.

## Riscos i mitigació

- SSH només des de la vostra IP; mai 0.0.0.0/0 al port 22.
- La clau `.pem` no es puja a cap repositori ni surt a la memòria.
- Costos: instàncies i adreces públiques.

## Si alguna cosa falla

| Símptoma | Què fer |
|---|---|
| `Permission denied (publickey)` | Usuari incorrecte (és `ubuntu`) o clau equivocada |
| `UNPROTECTED PRIVATE KEY FILE` | Permisos de la clau: `chmod 600` o `icacls` (pas 3) |
| `curl` fa *timeout* | Grup de seguretat sense la regla, o la teva IP ha canviat (regla SSH) |
| La IP ha canviat després d'aturar | No hi havia Elastic IP associada |
