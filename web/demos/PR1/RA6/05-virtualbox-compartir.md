# Demo 5 · VirtualBox: Guest Additions, portapapers bidireccional i carpetes compartides a UD1 i WC1

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** g.1  
    :lucide-clock-3: **Durada aproximada:** 45–60 min  
    :lucide-calendar: **Sessió 4 · VirtualBox**


!!! warning "Avís"
    Les ordres d'aquesta demo s'han contrastat amb la documentació oficial, però **no s'han provat al laboratori**. Fes-la sencera una vegada abans de la classe, amb el teu portàtil, i apunta qualsevol diferència. Les demos són perquè les facis davant de la classe i, després, l'alumnat les repeteixi amb les seves màquines.

## Valors d'aquesta demo

Substitueix-los pels del teu laboratori abans de començar. Al text, el que has de canviar va entre `< >` o porta una **X**. Són els mateixos valors que les demos de la RA1, la RA3 i la RA4.

| Element | Valor de la demo | Comentari |
|---|---|---|
| Número de grup (X) | `0` per al laboratori del professor | Host-Only **192.168.6X.0/24** (aquí 192.168.60.0) · interna **192.168.15X.0/24** (aquí 192.168.150.0) |
| WS1-DEMO | `192.168.60.10` | Windows Server 2025, DC del domini `demo.xxx.yyy` (NetBIOS `DEMO`), carpeta `C:\Software` compartida com a `Software$` (RA1) |
| US1-DEMO … US4-DEMO | `192.168.60.11` … `.14` · br0 `192.168.150.11` … `.14` | Projecte Vagrant `pr1-ra3` de la RA3 |
| WC1-DEMO · UD1-DEMO | `192.168.60.20` · `192.168.60.30` | Al domini; UD1 amb `nmap` i SSSD |
| Proxmox del grup | `https://192.168.150.100:8006` *[FICTÍCIA]* | Node del CPD a la vmbr0 |
| TrueNAS | `https://192.168.150.101` *[FICTÍCIA]* · VMID `<VMID_TRUENAS>` | VM del Proxmox |
| Recurs NFS | `192.168.150.101:/mnt/backups/BackUps` | Pool `backups`, dataset `BackUps` |
| Administradors nominals | `apuig` (Anna Puig) i `bsoler` (Bernat Soler) *[FICTÍCIA]* | Els usuaris de les demos de la RA1 |

<span class="etq etq-seguretat">Seguretat del laboratori</span> Treballa sempre a la Host-Only i a la interna del grup, mai contra equips de l'aula ni d'Internet. **Fes una instantània de les VM abans de començar** (`vagrant snapshot save abans-ra6` per a les de Vagrant; VirtualBox → *Instantànies* → *Pren* per a WS1, WC1 i UD1; Proxmox → VM del TrueNAS → *Instantànies* → *Fes instantània*).

## Com obrir les eines

- **Terminal del portàtil:** a Windows, botó dret a Inici → *Terminal* (PowerShell; no cal administrador). A Linux o macOS, l'aplicació *Terminal*. Windows 10/11 ja porten `ssh`, `scp` i `ssh-keygen`.
- **Terminal d'una VM de Vagrant:** al terminal del portàtil, dins de la carpeta del projecte (`cd pr1-ra3`), `vagrant ssh us3`. El prompt canvia a `vagrant@us3:~$`. Per sortir, `exit`.
- **Editor dins d'una VM Linux:** `sudo nano <fitxer>`. Desar: Ctrl + O i Enter. Sortir: Ctrl + X.
- **PowerShell com a administrador (WS1, WC1):** botó dret a Inici → *Terminal (administrador)*. Si surt el control de comptes d'usuari, *Sí*.
- **Consoles de Windows:** Win + R → el nom (`dsa.msc`, `services.msc`, `eventvwr.msc`, `sysdm.cpl`) → Enter.
- **Terminal d'Ubuntu Desktop (UD1):** Ctrl + Alt + T.
- **Web de Proxmox:** navegador → `https://<IP_PROXMOX>:8006` → accepta l'avís del certificat (*Avançat → Continua*).
- **Web del TrueNAS:** navegador → `https://<IP_TRUENAS>` → usuari `truenas_admin` (o el que vau crear en instal·lar-lo). La interfície és en anglès.
- **VBoxManage (portàtil):** a Windows, `& "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe" ...` (o afegeix la carpeta al PATH); a Linux i macOS, `VBoxManage` directament.

## Objectiu

Deixar UD1-DEMO (Linux) i WC1-DEMO (Windows) amb les **Guest Additions** i demostrar, a totes dues, el **portapapers bidireccional** i una **carpeta compartida** amb fitxers que passen **en tots dos sentits**. Es fa primer amb la interfície gràfica i després amb `VBoxManage`.

## Què necessites

- El portàtil amb VirtualBox 7.x i les VM UD1-DEMO i WC1-DEMO.
- Una carpeta **nova i buida** al portàtil: `C:\VM\compartida` (Windows) o `~/VM/compartida` (Linux, macOS).

### Pas 1 · Quina versió tinc

<span class="etq etq-maquina">Màquina</span> Terminal del portàtil.

```bash
VBoxManage --version            # p. ex. 7.2.x
VBoxManage list vms             # noms exactes de les VM
```

<span class="etq etq-veure">Què has de veure / decidir amb la classe</span> La versió de VirtualBox. Les Guest Additions han de ser **de la mateixa versió**.

### Pas 2 · Guest Additions a UD1

<span class="etq etq-maquina">Màquina</span> Finestra d'UD1-DEMO. **Eina:** menú *Dispositius → Insereix la imatge de CD de les Guest Additions*; després, terminal d'UD1.

```bash
sudo apt install -y build-essential dkms linux-headers-$(uname -r) bzip2
sudo sh /media/$USER/VBox_GAs_*/VBoxLinuxAdditions.run
sudo reboot
```

Després del reinici:

```bash
lsmod | grep -E 'vboxguest|vboxsf'
VBoxClient --version 2>/dev/null || modinfo vboxguest | grep ^version
```

<span class="etq etq-veure">Què has de veure</span> Els mòduls `vboxguest` i `vboxsf` carregats, i la versió igual que la del pas 1. La finestra de la VM s'adapta sola quan en canvies la mida.

<span class="etq etq-falla">Si no surt</span> Si l'instal·lador diu que falten les capçaleres, torna a fer l'`apt install`; si el CD no es munta sol, obre'l des del gestor de fitxers.

### Pas 3 · Guest Additions a WC1

<span class="etq etq-maquina">Màquina</span> Finestra de WC1-DEMO. **Eina:** el mateix menú; a WC1, *Explorador* → unitat de CD → `VBoxWindowsAdditions.exe` → *Següent* fins al final (accepta el controlador) → **Reinicia**.

<span class="etq etq-veure">Què has de veure</span> A *Configuració → Aplicacions*, *Oracle VirtualBox Guest Additions 7.x*.

### Pas 4 · Portapapers bidireccional (gràfic i ordres)

<span class="etq etq-maquina">Màquina</span> VirtualBox (portàtil).

Gràfic: VM engegada → menú *Dispositius → Porta-retalls compartit →* **Bidireccional** (i *Arrossega i deixa anar →* Bidireccional). Persistent: *Configuració → General → Avançat*.

Ordres (equivalent):

```bash
VBoxManage controlvm "UD1-DEMO" clipboard mode bidirectional       # VM engegada
VBoxManage controlvm "WC1-DEMO" clipboard mode bidirectional
VBoxManage showvminfo "UD1-DEMO" | grep -i clipboard
```

**La prova (a totes dues VM):** copia una frase al portàtil → enganxa-la a la VM (terminal d'UD1, Bloc de notes de WC1). Copia'n una altra a la VM → enganxa-la al portàtil.

<span class="etq etq-veure">Què has de veure</span> El text passa **en tots dos sentits** a UD1 i a WC1.

<span class="etq etq-falla">Si no surt</span> Si només va en un sentit, el mode és *Amfitrió a convidat* o *Convidat a amfitrió*. A UD1 amb sessió Wayland, si no funciona, tanca la sessió i entra amb *Ubuntu on Xorg* (roda dentada de la pantalla d'inici).

### Pas 5 · La carpeta compartida

<span class="etq etq-maquina">Màquina</span> VirtualBox. Gràfic: VM → *Configuració → Carpetes compartides → +* → *Camí:* `C:\VM\compartida` · *Nom:* `compartida` · **Muntatge automàtic** · *Fes-la permanent* → D'acord. Fes-ho per a UD1-DEMO i WC1-DEMO.

Ordres (equivalent, amb la VM aturada; amb la VM engegada cal `--transient`):

```bash
VBoxManage sharedfolder add "UD1-DEMO" --name=compartida --hostpath="C:\VM\compartida" --automount
VBoxManage showvminfo "UD1-DEMO" | grep -A3 -i 'shared folders'
```

### Pas 6 · Carpeta a UD1 (Linux)

<span class="etq etq-maquina">Màquina</span> UD1-DEMO, terminal.

```bash
ls /media/sf_compartida                      # Permission denied (encara no som al grup)
sudo usermod -aG vboxsf $USER                # després, TANCA LA SESSIÓ i torna a entrar
id | grep vboxsf
echo "creat a UD1" > /media/sf_compartida/des-de-UD1.txt
ls -l /media/sf_compartida
```

<span class="etq etq-veure">Què has de veure</span> Primer *Permission denied*; després d'entrar al grup, el fitxer creat a UD1 **es veu al portàtil** (`C:\VM\compartida`). Crea un fitxer al portàtil (`des-del-portatil.txt`) i comprova que surt a UD1.

### Pas 7 · Carpeta a WC1 (Windows)

<span class="etq etq-maquina">Màquina</span> WC1-DEMO.

```powershell
Get-PSDrive -PSProvider FileSystem             # una unitat nova (p. ex. Z:) amb \\VBOXSVR\compartida
Get-ChildItem \\VBOXSVR\compartida
"creat a WC1" | Out-File \\VBOXSVR\compartida\des-de-WC1.txt
```

<span class="etq etq-veure">Què has de veure</span> Els fitxers del portàtil i d'UD1, i el de WC1 visible al portàtil. **Tres sistemes diferents compartint la mateixa carpeta.**

### Pas 8 · Seguretat (pissarra)

<span class="etq etq-veure">Què has de veure / decidir amb la classe</span> Què comparteixes (una carpeta concreta, mai `C:\` ni la carpeta d'usuari), *Només lectura* quan la VM no hi ha d'escriure, i desactivar el portapapers en VM sensibles (pot passar contrasenyes). Treballar en grup: que **cada membre** faci alguna de les proves i que consti a la memòria.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. La versió de les Guest Additions coincideix amb la de VirtualBox a totes dues VM (passos 1–3).
2. El portapapers funciona en tots dos sentits a UD1 i a WC1 (pas 4).
3. La carpeta `compartida` està definida a les dues VM amb muntatge automàtic (pas 5).
4. L'usuari d'UD1 és al grup `vboxsf` i hi escriu (pas 6).
5. WC1 veu `\\VBOXSVR\compartida` i hi escriu (pas 7).
