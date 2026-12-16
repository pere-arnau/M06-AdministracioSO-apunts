[M06](../../README.md) › **Projecte 1 (PR1)** › [RA1 · Servei de directori](README.md)

[← Anterior: h.1](11-h1-client-windows.md) · [Inici](README.md) · [Següent: i.1 →](13-i1-eines-comandes.md)

# h.2 · Unir el client Linux al domini

> **Què has de saber:** Comprovar des del DC i des d'UD1 que UD1 és membre del domini.

### Què és

Quan `realm join` uneix UD1 al domini (apartat g.2), passa el mateix que amb un Windows: es crea un **compte d'equip** a l'Active Directory. UD1 en guarda la clau en un fitxer anomenat **keytab** (`/etc/krb5.keytab`).

Diferència entre g.2 i h.2: a **g.2** demostres que **un usuari** del domini pot entrar a UD1; a **h.2** demostres que **l'equip** UD1 és membre del domini.

### Com es fa al PR1

La unió ja la tens feta a g.2. Aquí ho documentes com a integració de l'equip i ho comproves des dels dos costats.

### Com es comprova

```powershell
# Des de WS1 (el DC)
Get-ADComputer UD1
Resolve-DnsName ud1.grupX.xxx.yyy
```

```bash
# Des d'UD1 (el client)
realm list
sudo sssctl domain-status grupX.xxx.yyy
sudo klist -k
```

- `realm list` mostra el domini al qual pertany UD1.
- `sssctl domain-status` diu si SSSD està connectat al DC.
- `klist -k` mostra les claus del keytab.

### Errors habituals

- Presentar només les proves d'un costat.
- No tenir el registre DNS d'UD1 a WS1.

---
[← Anterior: h.1](11-h1-client-windows.md) · [Inici](README.md) · [Següent: i.1 →](13-i1-eines-comandes.md)
