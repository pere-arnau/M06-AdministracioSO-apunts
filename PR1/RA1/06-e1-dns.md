[M06](../../README.md) › **Projecte 1 (PR1)** › [RA1 · Servei de directori](README.md)

[← Anterior: d.2](05-d2-programari-gpo.md) · [Inici](README.md) · [Següent: e.3 →](07-e3-sessions-remotes.md)

# e.1 · Fer que el DNS i l'Active Directory treballin junts

> **Què has de saber:** Registres SRV, delegació des d'US1 i reenviador des de WS1.

### Què és

**Sense DNS no hi ha Active Directory.** Els clients troben el controlador de domini preguntant al DNS per uns registres especials, els **SRV** (per exemple, `_ldap._tcp.dc._msdcs.grupX.xxx.yyy`). WS1 els crea sol quan es promou.

Al PR1 hi ha **dos DNS** que han de treballar junts:

- **US1** és el DNS del domini pare (`xxx.yyy`). Hi has de crear una **delegació**: uns registres **NS** que diuen «del subdomini `grupX.xxx.yyy`, pregunta a WS1».
- **WS1** és el DNS del subdomini. El que no sap resoldre ho **reenvia** a US1 (**reenviador**).

```mermaid
sequenceDiagram
    participant C as WC1 / UD1
    participant WS1 as WS1 (DNS del domini)
    participant US1 as US1 (DNS pare)
    C->>WS1: On és el controlador de domini? (SRV)
    WS1-->>C: ws1.grupX.xxx.yyy
    C->>WS1: I www.exemple.cat?
    WS1->>US1: No ho sé: ho reenvio
    US1-->>WS1: resposta
    WS1-->>C: resposta
```

Els clients (WC1 i UD1) han de tenir **WS1 com a únic servidor DNS**. Si en tenen un altre, no trobaran el domini.

### Com es fa al PR1

1. A **US1**, afegeix a la zona del domini pare la **delegació** del subdomini cap a WS1 (registre NS i registre A de WS1).
2. A **WS1**, configura **US1 com a reenviador** (consola DNS → Propietats del servidor → Reenviadors).
3. Posa **WS1 com a DNS** a WC1 i UD1.

### Com es comprova

Cal provar-ho **des de dues màquines com a mínim**, no només des de WS1:

```powershell
# A WS1
Get-DnsServerForwarder
Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.grupX.xxx.yyy
```

```bash
# A US1
dig NS grupX.xxx.yyy
# A UD1
resolvectl query ws1.grupX.xxx.yyy
```

### Errors habituals

- Provar-ho només des de WS1.
- Oblidar el reenviador.
- Clients amb el DNS del router.

---
[← Anterior: d.2](05-d2-programari-gpo.md) · [Inici](README.md) · [Següent: e.3 →](07-e3-sessions-remotes.md)
