[M06](../../README.md) › **Projecte 1 (PR1)** › [RA2 · Processos i serveis de xarxa](README.md)

[← Anterior: e.1](09-e1-apagada-proxmox.md) · [Inici](README.md) · [Següent: g.2 →](11-g2-comprovacio-vagrant.md)

# g.1 · Comprovar els serveis de les VM del portàtil

> **Què has de saber:** Provar des dels clients que els serveis de WS1 funcionen i que UD2 arrenca per xarxa.

### Què és

Els apartats **g** demanen **comprovar que els serveis funcionen**. Una bona comprovació:

1. Es fa **des d'un altre equip** (un client), no des del mateix servidor.
2. Es fa **després d'un reinici**, per veure que el servei torna sol.
3. Mostra l'**ordre d'arrencada** dels serveis.

A g.1 ho fas amb les màquines del portàtil que no són de Vagrant (WS1, WC1, UD1 i UD2).

### Com es fa al PR1

#### Proves per servei

| Servei (màquina) | Prova | Des d'on | Què has de veure |
|---|---|---|---|
| DNS del domini (WS1) | `Resolve-DnsName ws1.grupX.xxx.yyy` · `nslookup grupX.xxx.yyy` | WC1 | La IP de WS1 |
| Reenviador (WS1 → US1) | `Resolve-DnsName www.debian.org` | WC1 | Resol un nom extern |
| DHCP Windows (WS1) | `ipconfig /release` i `ipconfig /renew` | WC1 | Rep la IP de la seva reserva i `Servidor DHCP` = WS1 |
| AD DS (WS1) | `nltest /dsgetdc:grupX.xxx.yyy` | WC1 | Troba WS1 com a DC |
| Domini des de Linux | `getent passwd usuari@grupX.xxx.yyy` | UD1 | Retorna l'usuari del domini |
| Arrencada per xarxa | Engegar UD2 | — | DHCP → TFTP → Puppy (captura de cada pantalla) |

#### La seqüència d'arrencada de WS1

Windows no té `systemd-analyze`, però pots veure quan ha arrencat cada servei al **Visor d'esdeveniments** (*Registres de Windows → Sistema*, origen *Service Control Manager*, esdeveniment **7036**: «el servei X ha entrat en estat d'execució»):

```powershell
Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Service Control Manager'; Id=7036} -MaxEvents 40 |
  Where-Object Message -match 'DNS|DHCP|Active Directory|Netlogon' |
  Format-Table TimeCreated, Message -Wrap
(Get-CimInstance Win32_OperatingSystem).LastBootUpTime
```

Ordena'ls per hora i veuràs que el DNS i AD DS arrenquen abans que Netlogon, que en depèn.

### Errors habituals

- Fer totes les proves des de WS1.
- WC1 amb un DNS que no és WS1 (no troba el domini, però sí Internet, i sembla que funciona).
- Captures d'UD2 que no mostren que arrenca per xarxa.


---
[← Anterior: e.1](09-e1-apagada-proxmox.md) · [Inici](README.md) · [Següent: g.2 →](11-g2-comprovacio-vagrant.md)
