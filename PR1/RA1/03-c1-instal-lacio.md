[M06](../../README.md) › **Projecte 1 (PR1)** › [RA1 · Servei de directori](README.md)

[← Anterior: b.1](02-b1-usuaris-grups-gpo.md) · [Inici](README.md) · [Següent: d.1 →](04-d1-configuracio-dc.md)

# c.1 · Instal·lar l'Active Directory i promoure el controlador de domini

> **Què has de saber:** Preparar el servidor, instal·lar el rol AD DS i promoure WS1.

### Què és

Convertir un servidor en controlador de domini es fa en **dos passos**: primer s'**instal·la el rol** AD DS i després es **promou** el servidor. En la promoció es crea el **bosc** i el **domini**, s'instal·la el **DNS** i es tria la contrasenya del **mode de restauració** (DSRM), que serveix per recuperar el directori si s'espatlla.

```mermaid
flowchart LR
    P["1. Preparar<br/>nom · IP fixa · hora"] --> R["2. Instal·lar el rol<br/>AD DS + DNS"]
    R --> PR["3. Promoure<br/>bosc nou"]
    PR --> V["4. Reiniciar<br/>i comprovar"]
```

### Com es fa al PR1

1. **Prepara WS1**: nom definitiu (**WS1**), **IP fixa** a la Host-Only, DNS apuntant a ell mateix i **hora correcta**. La majoria d'errors venen d'aquest pas.
2. **Fes una instantània** de WS1. Si alguna cosa va malament, tornar enrere és molt més ràpid que reparar-ho.
3. Instal·la el rol i promou el servidor (amb l'assistent del *Server Manager* o amb PowerShell):

```powershell
Install-WindowsFeature AD-Domain-Services,DNS -IncludeManagementTools
Install-ADDSForest -DomainName "grupX.xxx.yyy" -DomainNetbiosName "GRUPX" `
  -InstallDns -CreateDnsDelegation:$false
```

`-CreateDnsDelegation:$false` vol dir que la delegació **no la fa Windows**: la configures tu a US1 (apartat e.1). Per això és normal que l'assistent avisi que no la pot crear.

El **nom NetBIOS** (`GRUPX`) és el nom curt del domini, el que veuràs a `GRUPX\usuari`. Com a màxim, 15 caràcters.

### Com es comprova

Després de reiniciar, entra com a `GRUPX\Administrador` i executa:

```powershell
Get-ADDomainController
dcdiag
```

### Errors habituals

- Promoure amb **IP dinàmica**.
- DNS del servidor apuntant a un DNS extern.
- Fer servir el nom de la teoria (`empresa.cat`) en lloc del domini del PR1.

---
[← Anterior: b.1](02-b1-usuaris-grups-gpo.md) · [Inici](README.md) · [Següent: d.1 →](04-d1-configuracio-dc.md)
