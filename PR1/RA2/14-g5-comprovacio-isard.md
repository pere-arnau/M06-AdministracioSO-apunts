[M06](../../README.md) › **Projecte 1 (PR1)** › [RA2 · Processos i serveis de xarxa](README.md)

[← Anterior: g.4](13-g4-comprovacio-aws.md) · [Inici](README.md) · [Següent: g.6 →](15-g6-apagada-supermicro.md)

# g.5 · Comprovar els serveis al núvol (Isard)

> **Què has de saber:** DD1 s'instal·la per xarxa des d'US2 i després surt a Internet amb US2 com a router.

### Què és

A g.5 la prova és fer el que s'ha preparat: **instal·lar DD1 per la xarxa** des d'US2 i, al final, comprovar que DD1 surt a Internet **a través d'US2**.

### Com es fa al PR1

#### La prova: instal·lar DD1 per xarxa

1. A Isard, DD1 amb la xarxa **PersonalX** (i Default, al principi, si cal) i l'arrencada per xarxa la primera.
2. A US2, segueix el registre mentre engegues DD1:

```bash
journalctl -u isc-dhcp-server -f            # DHCPDISCOVER → DHCPOFFER → DHCPREQUEST → DHCPACK
sudo tcpdump -ni <IF_PERSONAL> port 69      # la lectura de pxelinux.0 (o bootnetx64.efi)
```

3. A DD1 apareix el menú de l'instal·lador de Debian. Instal·la Debian amb escriptori (és l'**Extra.5**).
4. Quan acabi, **treu la xarxa Default de DD1** i comprova que surt a Internet per US2:

```bash
ip route                    # default via 192.168.15X.1 (US2)
ping -c2 1.1.1.1 ; ping -c2 deb.debian.org
tracepath -n 1.1.1.1        # el primer salt és US2
```

#### Seqüència d'arrencada d'US2

Després de reiniciar US2: `systemd-analyze critical-chain isc-dhcp-server.service`. Si el DHCP falla a l'arrencada, sol ser perquè ha arrencat abans que la interfície tingués IP: el registre ho dirà.

### Errors habituals

- No guardar el registre del DHCP i del TFTP (només la captura de l'instal·lador).
- DD1 que encara té la Default i surt a Internet per allà, no per US2.
- Oblidar el MASQUERADE persistent.


---
[← Anterior: g.4](13-g4-comprovacio-aws.md) · [Inici](README.md) · [Següent: g.6 →](15-g6-apagada-supermicro.md)
