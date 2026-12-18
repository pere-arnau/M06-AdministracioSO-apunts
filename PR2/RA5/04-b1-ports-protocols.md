[M06](../../README.md) › **Projecte 2 (PR2)** › [RA5 · Servidors d'impressió](README.md)

[← Anterior: a.2](03-a2-impressio-cups.md) · [Inici](README.md) · [Següent: c.1 →](05-c1-eines-grafiques.md)

# b.1 · Protocols i ports de la impressió

> **Què has de saber:** Identificar quins protocols fa servir cada tram d'impressió del projecte, per quin port, i demostrar-ho amb una ordre o una captura.

**Què demana la rúbrica:** *Identifica els protocols emprats en la gestió i l'ús d'impressores, indicant els ports emprats en cada cas.*

### Què és

Cada vegada que un treball d'impressió passa d'una màquina a una altra, fa servir un **protocol** que escolta en un **port**. Has de fer la llista dels que fa servir el **teu** projecte (no una llista general) i demostrar-ne almenys un amb una prova.

La taula general és a la [teoria](01-teoria-impressio.md), apartat 5.

### Com es fa al PR2

#### Model de taula *[FICTÍCIA]*

| Tram | Protocol | Port | Per a què | On es veu |
|---|---|---|---|---|
| WC1 → WS1 | SMB + RPC | 445/TCP, 135/TCP + dinàmics | Imprimir a `\\ws1\Aula-BN` | a.1 |
| WS1 → impressora de l'aula | RAW (JetDirect) | 9100/TCP | Port TCP/IP estàndard | e.1 |
| UD1 → US1 | IPP | 631/TCP | Imprimir a `PDF` | a.2 |
| Navegador → US1 | HTTPS (IPPS) | 631/TCP | Interfície web de CUPS | d.1 |
| WS1 → US1 | IPP (HTTP) | 631/TCP | `US1-PDF` | h.1 |
| US1 → WS1 | SMB | 445/TCP | `WS1-PDF` | h.2 |
| UD1 ↔ xarxa | mDNS | 5353/UDP | Trobar impressores soles | a.2 |
| WS1 → impressora | SNMP | 161/UDP | Estat i tòner | e.1 |

#### Demostrar que el port escolta

```bash
# A US1
sudo ss -tlnp | grep 631                # cupsd escoltant a 0.0.0.0:631
nc -zv ws1.grupX.xxx.yyy 445            # des de US1, el WS1 respon al 445
nc -zv 10.20.0.100 9100                   # la impressora de l'aula respon al 9100
```

```powershell
# A WS1 o WC1
Test-NetConnection us1.grupX.xxx.yyy -Port 631
Test-NetConnection 10.20.0.100 -Port 9100
Get-NetFirewallRule -DisplayGroup "*impressores*" | Format-Table DisplayName, Enabled, Direction
```

#### Veure el protocol en acció

Mentre imprimeixes des d'UD1, captura el trànsit a US1:

```bash
sudo tcpdump -i any -nn port 631 -c 20
```

O fes-ho amb Wireshark i el filtre `ipp || smb2 || tcp.port == 9100`.

### Com es comprova

- La taula té **tots els trams** que hi ha al teu projecte i cap que no hi sigui.
- Almenys una **prova de port** per a cada protocol principal (IPP, SMB, 9100).
- Una **captura de trànsit** on es veu un treball real.

### Errors habituals

- Copiar la llista de ports de la teoria sense dir quin tram del projecte els fa servir.
- Confondre el **631** (IPP, CUPS) amb el **9100** (RAW, cap a la impressora).
- Oblidar que des de Windows 11 22H2 el client parla amb el servidor d'impressió per **RPC sobre TCP**: si el tallafoc talla els ports dinàmics, la connexió falla encara que el 445 estigui obert.


---
[← Anterior: a.2](03-a2-impressio-cups.md) · [Inici](README.md) · [Següent: c.1 →](05-c1-eines-grafiques.md)
