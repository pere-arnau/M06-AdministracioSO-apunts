# Demo 4 · SMB entre Windows i Linux: permisos de Software$ i accés des de WC1 i UD1

!!! info "Fitxa de la demo"
    :lucide-list-checks: **Criteris de la rúbrica:** b.1 · d.1 · f.1  
    :lucide-clock-3: **Durada aproximada:** 45–60 min  
    :lucide-calendar: **Sessió 4 · SMB i permisos**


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

Fer servir la carpeta `Software$` de la RA1 (l'MSI de 7-Zip de la GPO) per explicar els **dos nivells de permisos** de Windows (recurs compartit i NTFS), aplicar-los amb el **mínim privilegi** i demostrar-los amb una prova positiva i una de negativa. Després, accedir-hi des d'**UD1 (Linux) amb Kerberos**: és la prova heterogènia del f.1.

## Què necessites

- WS1-DEMO amb `C:\Software` compartida com a `Software$` (demo 4 de la RA1) i el fitxer `7z-x64.msi`.
- WC1-DEMO amb la sessió d'un usuari **normal** del domini (p. ex. `DEMO\bsoler`, no administrador).
- UD1-DEMO al domini (SSSD) amb la sessió d'un usuari del domini.

### Pas 1 · Dos panys a la mateixa porta (pissarra)

<span class="etq etq-maquina">Màquina</span> Pissarra.

```text
Client ──► [ Permisos del RECURS COMPARTIT ] ──► [ Permisos NTFS ] ──► fitxer
               (només per la xarxa)               (xarxa i local)
Permís efectiu per la xarxa = el MÉS RESTRICTIU dels dos
```

Pregunta: *si el recurs diu Control total i NTFS diu Lectura, què pot fer l'usuari per la xarxa?* (Llegir.)

### Pas 2 · Com està ara

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
Get-SmbShare -Name 'Software$' | Format-List Name, Path, Description, FolderEnumerationMode
Get-SmbShareAccess -Name 'Software$'
icacls C:\Software
```

<span class="etq etq-fa">Què fa</span> Mostra el camí, els permisos del recurs compartit i els NTFS.

<span class="etq etq-veure">Què has de veure</span> `Path : C:\Software`; al recurs, `Authenticated Users` (o *Usuarios autentificados*) amb `Read`; a NTFS, `Administrators:(OI)(CI)(F)`, `SYSTEM:(OI)(CI)(F)` i, segons com es va crear, `Users:(OI)(CI)(RX)`.

### Pas 3 · Ajustar al mínim privilegi

<span class="etq etq-maquina">Màquina</span> WS1-DEMO. **Eina:** PowerShell com a administrador.

```powershell
Grant-SmbShareAccess -Name 'Software$' -AccountName 'Authenticated Users' -AccessRight Read -Force
Grant-SmbShareAccess -Name 'Software$' -AccountName 'BUILTIN\Administrators' -AccessRight Full -Force
Revoke-SmbShareAccess -Name 'Software$' -AccountName 'Everyone' -Force      # si hi era
icacls C:\Software /grant "*S-1-5-11:(OI)(CI)RX"                            # Usuaris autenticats: lectura i execució (NTFS)
Get-SmbShareAccess -Name 'Software$' ; icacls C:\Software
```

<span class="etq etq-fa">Què fa</span> Els usuaris autenticats llegeixen; els administradors tenen control total; `Everyone` fora. El SID `S-1-5-11` és *Usuaris autenticats* en qualsevol idioma.

<span class="etq etq-falla">Si no surt</span> Si `Grant-SmbShareAccess` diu que no troba el compte, el Windows és en un altre idioma: fes servir el nom que surt a `Get-SmbShareAccess` (p. ex. `NT AUTHORITY\Usuarios autentificados`).

### Pas 4 · Prova positiva i negativa des de WC1

<span class="etq etq-maquina">Màquina</span> WC1-DEMO, sessió de `DEMO\bsoler` (usuari normal). **Eina:** PowerShell.

```powershell
Test-Path '\\ws1\Software$\7z-x64.msi'                 # True
Get-ChildItem '\\ws1\Software$'
New-Item '\\ws1\Software$\prova.txt' -ItemType File    # Access to the path ... is denied
net view \\ws1                                         # Software$ NO surt (el $ l'amaga)
```

<span class="etq etq-veure">Què has de veure</span> Pot llegir, **no pot escriure**, i el recurs no surt a la llista. Remarca: **el `$` amaga, no protegeix**; qui protegeix són els permisos.

### Pas 5 · Des de Linux, amb Kerberos

<span class="etq etq-maquina">Màquina</span> UD1-DEMO, sessió d'un usuari del domini. **Eina:** terminal.

```bash
sudo apt install -y smbclient
klist || kinit apuig@DEMO.XXX.YYY                                  # tiquet de Kerberos
smbclient '//ws1.demo.xxx.yyy/Software$' --use-kerberos=required -c 'ls'
smbclient '//ws1.demo.xxx.yyy/Software$' --use-kerberos=required -c 'get 7z-x64.msi /tmp/7z.msi'
ls -l /tmp/7z.msi
smbclient '//ws1.demo.xxx.yyy/Software$' --use-kerberos=required -c 'put /etc/hostname prova.txt'   # NT_STATUS_ACCESS_DENIED
```

<span class="etq etq-fa">Què fa</span> Un client **lliure** llegeix una carpeta d'un servidor **propietari**, autenticat amb el **mateix compte del domini** i sense escriure cap contrasenya (Kerberos).

<span class="etq etq-veure">Què has de veure</span> La llista amb `7z-x64.msi`, la descàrrega correcta i `NT_STATUS_ACCESS_DENIED` en intentar escriure.

<span class="etq etq-falla">Si no surt</span> `NT_STATUS_ACCESS_DENIED` també en llegir → no tens tiquet (`klist`) o el nom no és el FQDN; `Clock skew` → demo 1, pas 6. Gràfic: *Fitxers → Altres ubicacions → Connecta al servidor* → `smb://ws1.demo.xxx.yyy/Software$`.

### Pas 6 · SYSVOL: el recurs que ningú no veu

<span class="etq etq-maquina">Màquina</span> WC1-DEMO.

```powershell
Get-ChildItem \\demo.xxx.yyy\SYSVOL\demo.xxx.yyy\Policies | Select-Object -First 5
gpresult /r /scope computer | Select-String 'GPO_Software'
```

<span class="etq etq-veure">Què has de veure / decidir amb la classe</span> Les GPO arriben als clients **per SMB** des de `SYSVOL`. És un servei de compartició més per a l'inventari del d.1.

## Punts de control (per reprendre la demo si s'interromp)

Si a l'aula perds el fil, comprova aquests punts en ordre. El primer que **no** es compleixi et diu per quin pas has de continuar.

1. `Get-SmbShareAccess` mostra Usuaris autenticats amb Read i administradors amb Full (passos 2 i 3).
2. Des de WC1, un usuari normal llegeix però no escriu (pas 4).
3. Des d'UD1, `smbclient` amb Kerberos llista i baixa l'MSI i no pot escriure (pas 5).
4. `gpresult` a WC1 mostra la GPO servida des de SYSVOL (pas 6).
