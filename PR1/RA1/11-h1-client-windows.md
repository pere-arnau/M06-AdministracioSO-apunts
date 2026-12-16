[M06](../../README.md) › **Projecte 1 (PR1)** › [RA1 · Servei de directori](README.md)

[← Anterior: g.2](10-g2-sessio-linux.md) · [Inici](README.md) · [Següent: h.2 →](12-h2-client-linux.md)

# h.1 · Unir el client Windows al domini

> **Què has de saber:** Unir WC1 i comprovar-ho des del DC i des del client.

### Què és

**Unir** un equip al domini vol dir crear-li un **compte d'equip** a l'Active Directory. L'equip i el DC comparteixen una contrasenya secreta que fan servir per confiar l'un en l'altre (el **canal segur**).

Si tornes WC1 a una instantània antiga, aquesta contrasenya pot deixar de coincidir i surt l'error *«La relació de confiança entre aquesta estació de treball i el domini principal ha fallat»*. La solució és tornar a unir l'equip.

### Com es fa al PR1

1. Posa **WS1 com a DNS** de WC1 i comprova que hi arribes per la Host-Only.
2. Uneix WC1 al domini (*Sistema → Canviar el nom → Domini*) o amb PowerShell:

```powershell
Add-Computer -DomainName grupX.xxx.yyy -Credential GRUPX\Administrador -Restart
```

3. Instal·la les **RSAT** a WC1 (les eines per administrar l'Active Directory des del client).

### Com es comprova

Cal comprovar-ho **des dels dos costats**:

```powershell
# Des de WS1 (el DC)
Get-ADComputer WC1
Resolve-DnsName wc1.grupX.xxx.yyy

# Des de WC1 (el client)
Get-CimInstance Win32_ComputerSystem | Select Name,Domain,PartOfDomain
Test-ComputerSecureChannel
```

### Errors habituals

- El DNS de WC1 no és WS1.
- WC1 només té la xarxa NAT activa.
- Tornar WC1 a una instantània antiga i trencar el canal segur.

---
[← Anterior: g.2](10-g2-sessio-linux.md) · [Inici](README.md) · [Següent: h.2 →](12-h2-client-linux.md)
