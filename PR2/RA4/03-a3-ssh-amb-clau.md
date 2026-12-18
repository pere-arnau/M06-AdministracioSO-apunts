[M06](../../README.md) › **Projecte 2 (PR2)** › [RA4 · Administració remota](README.md)

[← Anterior: a.2](02-a2-ssh-des-de-windows.md) · [Inici](README.md) · [Següent: c.1 →](04-c1-compartir-escriptori.md)

# a.3 · SSH amb clau des de Windows (PuTTY o OpenSSH) i clau protegida amb contrasenya

> **Què has de saber:** Entrar a UDG des del Windows de l'aula amb un parell de claus, amb la clau privada protegida amb una frase de pas, i saber configurar-la a PuTTY o a OpenSSH de Windows.

**Què demana la rúbrica:** *El mateix que l'a.2, AMB CERTIFICAT (documenta la configuració del certificat privat al Windows, amb PuTTY o similars). L'enunciat demana que no es faci servir la contrasenya de l'SSH, però que el certificat sí que en tingui.*

### Què és

Al PR1 vas desplegar claus entre màquines Linux amb Ansible. Ara la clau privada és **al Windows de l'aula**, i això canvia les eines i els formats:

- **PuTTY** fa servir el seu format de clau privada (`.ppk`) i el genera amb **PuTTYgen**.
- **OpenSSH de Windows** fa servir el mateix format que Linux (`id_ed25519`) i es genera amb `ssh-keygen`.

La clau pública sempre acaba al mateix lloc: `~/.ssh/authorized_keys` de l'usuari a UDG.

La **frase de pas** xifra la clau privada al disc. Si algú copia el fitxer, no la pot fer servir sense la frase. Per no haver-la d'escriure cada vegada, hi ha els **agents**: **Pageant** (PuTTY) o el servei `ssh-agent` (OpenSSH).

> La rúbrica en diu «certificat», però el que es fa servir és un **parell de claus**. Un certificat SSH és una clau signada per una autoritat. Aquí no cal.

### Com es fa al PR2 (opció A: PuTTY)

1. Obre **PuTTYgen**. Tipus **EdDSA (Ed25519)** → *Generate* (mou el ratolí).
2. Escriu una **Key passphrase** i confirma-la.
3. *Save private key* → `udg.ppk`. **No** la desis a una carpeta compartida.
4. Copia el text de *Public key for pasting into OpenSSH authorized_keys file*.
5. A UDG (per l'SSH amb contrasenya de l'a.2):

```bash
mkdir -p ~/.ssh && chmod 700 ~/.ssh
nano ~/.ssh/authorized_keys        # enganxa-hi la línia ssh-ed25519 AAAA... i desa
chmod 600 ~/.ssh/authorized_keys
```

6. A PuTTY: *Connection → SSH → Auth → Credentials → Private key file for authentication* → `udg.ppk`. A *Connection → Data*, *Auto-login username* = el teu usuari. Desa la sessió.
7. Connecta't: PuTTY demana la **frase de pas de la clau**, no la contrasenya de l'usuari.

### Com es fa al PR2 (opció B: OpenSSH de Windows)

```powershell
ssh-keygen -t ed25519 -C "grupX-aula"           # demana la frase de pas
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh usuari@10.30.X.254 "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
ssh usuari@10.30.X.254                          # ara demana la frase de pas de la clau
```

Windows no té `ssh-copy-id`: per això es fa amb `type` i una canonada.

### Tancar l'entrada amb contrasenya (recomanat)

Quan la clau funcioni, a UDG:

```bash
echo "PasswordAuthentication no" | sudo tee /etc/ssh/sshd_config.d/10-nomes-claus.conf
sudo sshd -t && sudo systemctl restart ssh
```

El fitxer comença per `10-` perquè `sshd` es queda amb el **primer** valor que llegeix, i a vegades hi ha un `50-cloud-init.conf` que posa `yes`. **No tanquis** la sessió oberta fins que hagis provat d'entrar amb la clau des d'una altra finestra.

### Com es comprova

- Captura de PuTTYgen amb el tipus de clau i la frase de pas (sense ensenyar la clau privada).
- Captura de la configuració de PuTTY (*Credentials*) o de `ssh-keygen`.
- La connexió que demana *Passphrase for key* i entra a UDG.
- Opcional: `ssh -o PubkeyAuthentication=no usuari@10.30.X.254` dona *Permission denied (publickey)*. Això demostra que la contrasenya ja no serveix.

### Errors habituals

- *Server refused our key*: permisos massa oberts a `~/.ssh` o a `authorized_keys`, o la clau enganxada partida en diverses línies.
- Enganxar a `authorized_keys` el contingut del `.ppk`: és la clau **privada** en format PuTTY. Ha d'anar la línia `ssh-ed25519 AAAA…`.
- Clau sense frase de pas: l'enunciat la demana.
- Quedar-se fora en desactivar la contrasenya: per això es prova abans en una altra finestra.


---
[← Anterior: a.2](02-a2-ssh-des-de-windows.md) · [Inici](README.md) · [Següent: c.1 →](04-c1-compartir-escriptori.md)
