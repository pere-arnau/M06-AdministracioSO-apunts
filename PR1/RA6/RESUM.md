[M06](../../README.md) › **Projecte 1 (PR1)** › [RA6 · Integració de sistemes](README.md)

# Resum · PR1 · RA6 · Integració de sistemes operatius lliures i propietaris

[Inici](README.md)

Aquest resum recull en poques pàgines el que has de saber i fer a la RA6. Tens la teoria completa a la pàgina de [teoria](01-teoria-integracio.md) i el detall de cada apartat a la [wiki](README.md).

## La idea en un paràgraf

**Integrar sistemes** vol dir fer que equips amb **sistemes operatius diferents** treballin junts i **comparteixin recursos**. Al PR1 conviuen sistemes **lliures** (Ubuntu, Proxmox, TrueNAS) i **propietaris** (Windows Server 2025, Windows 11). A la RA6 has d'explicar **per què** hi ha de tots dos (a.1), comprovar que **es veuen** entre ells (c.1), fer la llista dels **serveis que comparteixen recursos** (d.1), crear al TrueNAS la carpeta **NFS «BackUps» de 10 GB** (e.2) i fer-la servir per **gestionar les còpies** de la RA3 (g.2), posar **permisos** a cada recurs i provar-los (b.1), **provar tots els serveis** des dels clients (f.1), fer funcionar el **porta-retalls i les carpetes de VirtualBox** en tots dos sentits (g.1) i **documentar-ho** tot (h.1). Recorda: un recurs **compartit** encara no és un recurs **accessible**, amb **els permisos correctes**, **persistent** i **documentat**.

## Apartats, què fer i com comprovar-ho

| Apartat | Què has de fer | Comprovació principal |
|---|---|---|
| a.1 | Justificar per què cada servei és al sistema on és i quins requisits d'interoperabilitat hi ha | Taula servei · sistema · per què · alternativa, amb el teu projecte |
| b.1 | Permisos de cada recurs compartit, especificats i aplicats | Taula + configuració + prova **positiva i negativa** |
| c.1 | Matriu de connectivitat entre nodes de sistemes diferents i registre d'incidències | `ping`, `resolvectl query`, `nc -zv` · `Test-NetConnection -Port` |
| d.1 | Inventari dels serveis de compartició: servidor, clients, utilitat, port | Taula completa i coherent amb el que hi ha muntat |
| e.2 | Disc de 10 GB → pool → dataset `BackUps` → NFS amb *Hosts* i *Maproot* → servei automàtic | `showmount -e` · `mount -t nfs` · reiniciar el TrueNAS i tornar-ho a provar |
| f.1 | Una prova de cada servei des del client que el fa servir | NFS, SMB (també des de Linux), TFTP, HTTP, carpetes de VirtualBox |
| g.1 | Guest Additions, portapapers **bidireccional** i carpeta compartida a UD1 i a WC1 | Copiar i enganxar i un fitxer **en tots dos sentits**, a totes dues VM |
| g.2 | NFS al Proxmox (`truenas-copies`) i a un Linux (`/mnt/copies`, persistent) i gestió de les còpies | `pvesm status` · `findmnt /mnt/copies` després de reiniciar · llistar, restaurar, esborrar |
| h.1 | Una fitxa per recurs compartit | Un company podria refer el recurs amb la fitxa |

L'**e.1** (LUN iSCSI al TrueNAS) està **anul·lat** aquest curs: no es fa, i tampoc els iniciadors iSCSI de WS1 i WC1 de l'esquema.

## Conceptes clau

| Concepte | En una frase |
|---|---|
| Escenari heterogeni | Una xarxa amb sistemes operatius diferents que treballen junts. Necessiten un DNS comú, la mateixa hora i els ports oberts. |
| NFS | La manera de compartir carpetes de Linux i Unix. Fa servir el port 2049. |
| Equips permesos (NFS) | L'NFS es fia del client: per això només s'hi deixa entrar els equips que el necessiten. |
| root_squash / Maproot | El root del client no és root al servidor (per defecte, passa a ser l'usuari `nobody`). |
| Pool i dataset | Al TrueNAS, el pool agrupa els discos i el dataset és la carpeta que es comparteix. |
| SMB | La manera de compartir carpetes de Windows (port 445). A Linux: `smbclient`, `mount -t cifs` i Samba. |
| Permisos del recurs i NTFS | A Windows s'apliquen tots dos i guanya el més restrictiu. El `$` amaga el recurs, però no el protegeix. |
| iSCSI | Comparteix un disc sencer, no carpetes. Aquest curs no es fa. |
| Guest Additions | Programes que s'instal·len dins la màquina virtual per tenir porta-retalls i carpetes compartides. |
| `vboxsf` | El grup de Linux que pot entrar a les carpetes compartides de VirtualBox (`/media/sf_*`). |
| `_netdev`, `nofail` | Opcions de `/etc/fstab` perquè l'NFS es munti quan hi ha xarxa i, si falla, l'equip arrenqui igualment. |

## Ordres que has de conèixer

```bash
showmount -e <IP_TRUENAS>                              # exportacions NFS
sudo mount -t nfs <IP_TRUENAS>:/mnt/backups/BackUps /mnt/prova
findmnt /mnt/copies ; df -h /mnt/copies                # està muntat? quant espai?
pvesm add nfs truenas-copies --server <IP_TRUENAS> --export /mnt/backups/BackUps --content backup
pvesm status ; pvesm list truenas-copies               # Proxmox
smbclient '//ws1.grupX.xxx.yyy/Software$' --use-kerberos=required -c ls
nc -zv <IP> 2049 ; nmap -p 22,53,445,2049,3389 192.168.6X.10-14
resolvectl query ws1.grupX.xxx.yyy ; timedatectl
sudo usermod -aG vboxsf $USER ; ls /media/sf_compartida
VBoxManage modifyvm "UD1" --clipboard-mode=bidirectional
VBoxManage sharedfolder add "UD1" --name=compartida --hostpath="C:\VM\compartida" --automount
```

```powershell
Test-NetConnection ws1 -Port 445 ; Resolve-DnsName us1.xxx.yyy
Get-SmbShare ; Get-SmbShareAccess -Name 'Software$' ; icacls C:\Software
Test-Path '\\ws1\Software$\7z-x64.msi'
dir \\VBOXSVR\compartida
```

## Els errors més freqüents

1. Compartir l'NFS **sense *Hosts*** (obert a tothom) quan hi ha còpies amb secrets.
2. Compartir l'arrel del pool en lloc del dataset.
3. Servei NFS sense *Start Automatically*: desapareix en reiniciar el TrueNAS.
4. `fstab` sense `nofail`: la VM es penja si el TrueNAS no hi és.
5. Fer només la prova positiva dels permisos, sense la negativa.
6. Concloure «no hi ha xarxa» perquè falla un ping a un Windows (és el tallafoc).
7. Portapapers en un sol sentit, o carpeta compartida només a una VM.
8. Oblidar el grup `vboxsf` a Linux.
9. Documentar amb captures sense text, o amb rutes que no són les reals.

**Recorda:** les ordres s'han contrastat amb la documentació oficial, però **no s'han provat al laboratori**. Avisa el grup abans de tocar el pool del TrueNAS: esborrar-lo destrueix les còpies de tothom.
