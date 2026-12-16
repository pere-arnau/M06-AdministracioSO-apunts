[M06](../../README.md) › **Projecte 1 (PR1)** › [RA1 · Servei de directori](README.md)

[← Anterior: h.2](12-h2-client-linux.md) · [Inici](README.md) · [Següent: j.1 →](14-j1-documentacio.md)

# i.1 · Eines gràfiques i comandes d'administració

> **Què has de saber:** dcdiag, canviar el nom del DC, nom alternatiu i taula de consoles.

### Què és

L'apartat i.1 té **quatre parts** i s'avalua **sencer**: cal que les quatre estiguin fetes. Per a cada comanda posa **l'ordre, la sortida en text i un comentari breu**.

### a.1 · Comprovar l'estat del DC amb `dcdiag`

`dcdiag` fa moltes proves al controlador de domini i diu si cadascuna **passa** o **falla**.

```bat
dcdiag /v > C:\informes\dcdiag.txt
```

No l'enganxis sense llegir-lo. Comenta almenys aquestes proves:

| Prova | Què comprova |
|---|---|
| Connectivity | El DC respon per la xarxa |
| Advertising | El DC s'anuncia com a controlador de domini |
| NetLogons | Els permisos de xarxa són correctes |
| SYSVOL | La carpeta de les directives es comparteix bé |
| Services | Els serveis necessaris estan en marxa |
| DNS | El DNS del domini funciona |

Si alguna prova falla, explica per què (per exemple, és normal que surtin avisos de replicació si només hi ha un DC).

### a.2 · Canviar el nom del DC amb `netdom`

Canviar el nom d'un controlador de domini és delicat, perquè el nom és a l'Active Directory, al DNS i a Kerberos. Es fa en **quatre passos**:

```mermaid
flowchart LR
    A["1. Afegir<br/>el nom nou"] --> B["2. Fer-lo<br/>principal"]
    B --> C["3. Reiniciar"]
    C --> D["4. Esborrar<br/>el nom antic"]
```

```bat
netdom computername <nom_actual> /add:<nom_nou>
netdom computername <nom_actual> /makeprimary:<nom_nou>
shutdown /r /t 0
netdom computername <nom_nou> /remove:<nom_antic>
```

Si **ja vas canviar el nom per la interfície gràfica** abans de promoure, n'hi ha prou de documentar-ho. **Fes una instantània abans de començar.**

### a.3 · Afegir un nom alternatiu al DC

Un **nom alternatiu** fa que el DC respongui també a un altre nom, per exemple `dc.grupX.xxx.yyy`.

```bat
netdom computername ws1.grupX.xxx.yyy /add:dc.grupX.xxx.yyy
netdom computername ws1.grupX.xxx.yyy /enumerate
netdom computername ws1.grupX.xxx.yyy /verify
nslookup dc.grupX.xxx.yyy        (des de WC1)
```

Les tres últimes ordres demostren que el nom funciona de debò.

### b · Taula de consoles d'administració

Fes una taula amb **totes les consoles** que has fet servir, amb el títol de la finestra, la **ruta completa** del fitxer i per a què serveix. Comprova cada ruta amb `where`:

```bat
where dsa.msc gpmc.msc dnsmgmt.msc dhcpmgmt.msc
```

| Títol de la finestra | Ruta | Per a què serveix |
|---|---|---|
| Usuaris i equips de l'Active Directory | `C:\Windows\System32\dsa.msc` | Usuaris, grups, equips i UO |
| Administració de directives de grup | `C:\Windows\System32\gpmc.msc` | Crear, vincular i comprovar GPO |
| DNS | `C:\Windows\System32\dnsmgmt.msc` | Zones, registres i reenviadors |
| ... | ... | ... |

*(Les rutes són un exemple: escriu les que et doni `where` al teu servidor.)*

---
[← Anterior: h.2](12-h2-client-linux.md) · [Inici](README.md) · [Següent: j.1 →](14-j1-documentacio.md)
