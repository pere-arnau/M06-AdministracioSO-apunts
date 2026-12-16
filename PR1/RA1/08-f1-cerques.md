[M06](../../README.md) › **Projecte 1 (PR1)** › [RA1 · Servei de directori](README.md)

[← Anterior: e.3](07-e3-sessions-remotes.md) · [Inici](README.md) · [Següent: g.1 →](09-g1-sessio-windows.md)

# f.1 · Fer cerques al directori

> **Què has de saber:** Tres cerques amb filtres i l'explicació de cada filtre.

### Què és

Un directori serveix sobretot per **buscar**. Les cerques fan servir **filtres** (teoria, apartat 2). A f.1 has de fer **tres cerques** i explicar el filtre de cadascuna:

1. Els usuaris del grup **Administradors del domini**.
2. Els **grups** que has creat per a l'empresa.
3. Els **equips** units al domini.

Un truc: el grup Administradors del domini té un nom diferent segons l'idioma, però el seu identificador (**SID**) sempre acaba en **-512**. Si el busques pel SID, la cerca funciona en qualsevol idioma.

### Com es fa al PR1

Pots fer-ho amb la consola `dsa.msc` (*Cerca*) o amb PowerShell:

```powershell
# 1. Administradors del domini (SID acabat en -512)
Get-ADGroupMember -Identity ((Get-ADDomain).DomainSID.Value + "-512") | Select Name
# 2. Grups de l'empresa (a la UO Grups)
Get-ADGroup -Filter * -SearchBase "OU=Grups,DC=grupX,DC=xxx,DC=yyy" | Select Name
# 3. Equips del domini
Get-ADComputer -Filter * | Select Name
```

Des d'UD1 (ja unit al domini) també pots fer una cerca **LDAP**. Primer t'identifiques amb Kerberos:

```bash
sudo apt install -y ldap-utils libsasl2-modules-gssapi-mit
kinit usuari@GRUPX.XXX.YYY
ldapsearch -LLL -Y GSSAPI -H ldap://ws1.grupX.xxx.yyy \
  -b "DC=grupX,DC=xxx,DC=yyy" "(objectClass=computer)" cn
```

### Com es comprova

Cada cerca ha de tornar el que esperes: compara el resultat amb l'inventari de l'apartat a.1.

### Errors habituals

- Buscar el grup pel nom en un idioma que no és el del servidor.
- Buscar equips només en una UO i deixar-ne fora.
- No explicar el filtre.

---
[← Anterior: e.3](07-e3-sessions-remotes.md) · [Inici](README.md) · [Següent: g.1 →](09-g1-sessio-windows.md)
