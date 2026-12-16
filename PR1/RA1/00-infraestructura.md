[M06](../../README.md) › **Projecte 1 (PR1)** › [RA1 · Servei de directori](README.md)

[← Anterior: Teoria](00-teoria.md) · [Inici](README.md) · [Següent: a.1 →](01-a1-objectes.md)

# Context · La xarxa del PR1 i el paper de la RA1

> **Què has de saber:** Quines màquines intervenen a la RA1 i com es connecten.

A la RA1 muntes el **servei de directori** de la teva empresa. Hi intervenen quatre màquines:

| Màquina | Sistema | Paper a la RA1 |
|---|---|---|
| **WS1** | Windows Server 2025 Datacenter (amb escriptori) | **Controlador de domini** del domini **GrupX.xxx.yyy**, **DNS** del domini i **DHCP** dels Windows |
| **WC1** | Windows 11 Pro o Enterprise | **Client Windows**: s'uneix al domini i té les eines RSAT |
| **UD1** | Ubuntu Desktop | **Client Linux**: s'uneix al domini |
| **US1** | Ubuntu Server (amb Vagrant) | **DNS del domini pare**: delega el subdomini a WS1 |

```mermaid
flowchart LR
    US1["US1 · Ubuntu Server<br/>DNS del domini pare"]
    WS1["WS1 · Windows Server 2025<br/>Controlador de domini<br/>DNS · DHCP"]
    WC1["WC1 · Windows 11<br/>client del domini"]
    UD1["UD1 · Ubuntu Desktop<br/>client del domini"]
    US1 -- "delegació" --> WS1
    WS1 -- "reenviador" --> US1
    WC1 -- "DNS = WS1" --> WS1
    UD1 -- "DNS = WS1" --> WS1
```

**Com es relacionen els dos DNS.** US1 és el DNS del domini pare (`xxx.yyy`) i **delega** el subdomini `grupX.xxx.yyy` a WS1: diu «d'aquest subdomini, pregunta a WS1». Al revés, quan WS1 no sap resoldre un nom, el **reenvia** a US1.

**Xarxes.** Tot el treball del domini es fa per la xarxa **Host-Only**, amb l'adreçament de l'esquema del PR1: **192.168.6X.0** (X = número del grup), amb una màscara entre /22 i /25. La NAT només serveix per instal·lar programes i sortir a Internet. **Mana sempre l'esquema del projecte d'aquest curs.**

**Noms.** A la teoria fem servir `empresa.cat`, però al projecte has de fer servir el domini **GrupX.xxx.yyy**. Substitueix sempre `X`, `xxx`, `yyy`, `<IP_WS1>` i `<IP_US1>` pels valors del teu grup.

### Instal·lat ≠ funciona ≠ documentat

Un servei no està acabat fins que **funciona per a un client**, **aguanta un reinici** i està **documentat**.

---
[← Anterior: Teoria](00-teoria.md) · [Inici](README.md) · [Següent: a.1 →](01-a1-objectes.md)
