[M06](../../README.md) › **Projecte 1 (PR1)** › [RA2 · Processos i serveis de xarxa](README.md)

[← Anterior: g.2](11-g2-comprovacio-vagrant.md) · [Inici](README.md) · [Següent: g.4 →](13-g4-comprovacio-aws.md)

# g.3 · Comprovar els serveis del CPD (Proxmox)

> **Què has de saber:** Després de reiniciar el node, tot arrenca sol, en ordre, i els serveis responen des d'un client.

### Què és

A g.3 comproves els serveis del **CPD**. La prova principal és **reiniciar el servidor Proxmox** i veure que totes les màquines tornen soles, en l'ordre previst, i que els seus serveis responen **des d'un client**.

### Com es fa al PR1

#### La prova principal: reiniciar el node

1. Anota l'estat: `qm list`, `pct list` i els serveis de cada convidat.
2. Reinicia el node de manera ordenada (*Reboot* a la interfície web). Pacta-ho amb el grup.
3. Quan torni, **sense tocar res**, comprova:

```bash
journalctl -b -u pve-guests --no-pager      # l'ordre en què s'han engegat els convidats
qm list ; pct list                          # tots els que tenen onboot=1 han de ser "running"
```

#### Proves des d'un client

| Servei | Prova | Des d'on |
|---|---|---|
| Web d'USP1 (virtualhosts) | `curl -I http://<vhost>` (amb el nom resolt pel DNS) | Una altra VM o un portàtil de l'aula |
| DNS d'USP1 | `dig @<IP_USP1> <zona> SOA +short` | Una altra VM |
| BIND9 en Docker | `dig @<IP_UBUNTU_DESKTOP> <zona> SOA +short` | Una altra VM |
| Portainer | Obrir `https://<IP_UBUNTU_DESKTOP>:9443` | Navegador |
| NFS del TrueNAS | `showmount -e <IP_TRUENAS>` i un muntatge | Un client |
| Zabbix | El panell mostra dades recents dels hosts | Navegador |
| Redmine | Obrir la web del contenidor | Navegador |
| FOG | `http://<IP_FOG>/fog/management` i un client a vmbr1 que arrenca per xarxa | Navegador / client lleuger |
| Wazuh | Els agents (1 Linux i 1 Windows) apareixen *Active* | Navegador |

Dins d'una VM, la seqüència d'arrencada: `systemd-analyze critical-chain apache2.service`.

### Errors habituals

- Engegar les VM a mà després del reinici i presentar-ho com si haguessin arrencat soles.
- Proves només des de la consola del node.
- Muntatges NFS que no tornen perquè falta `_netdev` o perquè el client arrenca abans que el TrueNAS.


---
[← Anterior: g.2](11-g2-comprovacio-vagrant.md) · [Inici](README.md) · [Següent: g.4 →](13-g4-comprovacio-aws.md)
