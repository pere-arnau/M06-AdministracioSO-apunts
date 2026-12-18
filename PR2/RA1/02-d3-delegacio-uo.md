[M06](../../README.md) › **Projecte 2 (PR2)** › [RA1 · Servei de directori](README.md)

[← Anterior: Context](00-infraestructura.md) · [Inici](README.md) · [Següent: f.1 →](03-f1-filtres-ldap.md)

# d.3 · Delegar l'administració d'una UO a un grup

> **Què has de saber:** Donar a un grup de tècnics permís per gestionar els comptes d'una sola UO, sense fer-los administradors del domini, i demostrar que hi poden treballar i que fora de la UO no poden.

**Què demana la rúbrica (proposta):** *Delega l'administració d'una UO a un grup (Assistent de delegació de control) i comprova que un usuari del grup hi pot crear comptes i que fora de la UO no pot.*

### Què és

A una empresa, el personal de **suport** ha de poder crear usuaris i canviar contrasenyes, però no ha de poder tocar els servidors, les GPO o els administradors. Si el fas **Administrador del domini**, pot fer-ho **tot**. La solució és **delegar**: donar-li només els permisos que necessita i només sobre una **UO**.

Tècnicament, cada objecte de l'AD té una **llista de permisos** (com una carpeta NTFS). Delegar és afegir-hi permisos per a un grup. L'**Assistent de delegació de control** ho fa per tu amb les tasques més habituals. Com que els permisos s'**hereten**, el que dones a la UO serveix per a tots els objectes que hi ha a dins.

### Com es fa al PR2

#### 1. Preparar la UO, el grup i un usuari de prova

A WS1, amb PowerShell d'administrador (canvia `grupX` pel teu domini):

```powershell
New-ADOrganizationalUnit -Name "GrupX" -Path "DC=grupX,DC=xxx,DC=yyy"
New-ADOrganizationalUnit -Name "Usuaris" -Path "OU=GrupX,DC=grupX,DC=xxx,DC=yyy"
New-ADGroup -Name "G_Suport" -GroupScope Global -Path "OU=GrupX,DC=grupX,DC=xxx,DC=yyy"
New-ADUser -Name "tecnic1" -Path "OU=GrupX,DC=grupX,DC=xxx,DC=yyy" -AccountPassword (Read-Host -AsSecureString) -Enabled $true
Add-ADGroupMember -Identity G_Suport -Members tecnic1
```

Si al PR2 ja tens una estructura d'UO, fes servir la teva i adapta els noms.

#### 2. Delegar amb l'assistent

1. `dsa.msc` (*Usuaris i equips de l'Active Directory*) → clic dret a la UO **Usuaris** → **Delega el control…**
2. *Usuaris o grups*: afegeix **G_Suport**.
3. *Tasques que es delegaran*: marca **Crea, suprimeix i gestiona comptes d'usuari** i **Restableix les contrasenyes d'usuari i força el canvi de contrasenya en el proper inici de sessió**.
4. *Finalitza*.

#### 3. Veure què ha fet l'assistent

```powershell
dsacls "OU=Usuaris,OU=GrupX,DC=grupX,DC=xxx,DC=yyy" | Select-String "G_Suport"
```

O a la consola: *Visualització → Funcions avançades*, propietats de la UO → pestanya **Seguretat** → *Opcions avançades*. Hi ha entrades noves per a `G_Suport`, aplicades a *Aquest objecte i tots els descendents* o a *Objectes Usuari descendents*.

#### 4. Provar-ho amb el tècnic

A WC1 (amb les RSAT del PR1), inicia sessió com a `tecnic1` o obre la consola com a ell (`runas /user:GRUPX\tecnic1 "mmc dsa.msc"`):

- **Prova positiva:** crea l'usuari `prova.delegacio` a la UO `Usuaris` i restableix-li la contrasenya. Funciona.
- **Prova negativa:** intenta crear un usuari al contenidor `Users` o a una altra UO, o afegir-te al grup *Admins. del domini*. Surt **Accés denegat**.

### Com es comprova

- Captura de l'assistent amb el grup i les tasques triades.
- La sortida de `dsacls` (o la pestanya *Seguretat* avançada) amb les entrades de `G_Suport`.
- La prova **positiva** i la **negativa** fetes amb `tecnic1`, amb el missatge d'error.

### Errors habituals

- Delegar a un **usuari** en lloc d'a un **grup**: quan canviï el tècnic, caldrà tornar a delegar.
- Fer `tecnic1` membre d'*Admins. del domini* «perquè funcioni»: aleshores no estàs delegant res.
- Fer la prova amb l'administrador: tot funciona i no demostra res.
- No fer la prova negativa.

---
[← Anterior: Context](00-infraestructura.md) · [Inici](README.md) · [Següent: f.1 →](03-f1-filtres-ldap.md)
