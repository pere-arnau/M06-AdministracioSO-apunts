[M06](../../README.md) › **Projecte 2 (PR2)** › [RA5 · Servidors d'impressió](README.md)

[← Anterior: d.1](06-d1-cups-web.md) · [Inici](README.md) · [Següent: e.2 →](08-e2-impressora-pdf.md)

# e.1 · Cua d'impressió publicada a l'Active Directory

> **Què has de saber:** Instal·lar el rol de servidor d'impressió al WS1, crear les impressores lògiques de l'aula (blanc i negre i color), compartir-les, publicar-les a l'AD i protegir-les amb un grup de seguretat.

**Què demana la rúbrica:** *Crea i classifica impressores lògiques: cua d'impressió publicada a Active Directory.*

### Què és

Aquí crees les **impressores lògiques** del WS1 i les **classifiques**. Classificar vol dir donar a cada impressora lògica un ús diferent, encara que vagin al mateix aparell:

- `Aula-BN`: blanc i negre, per a tothom del grup `G_Impressio`.
- `Aula-Color`: color, per exemple només per als professors o amb menys prioritat.

**Publicar** una impressora a l'AD crea un objecte `printQueue` al directori. Gràcies a això, els clients la poden cercar (apartat [a.1](02-a1-impressio-ad.md)).

### Com es fa al PR2

#### 1. Instal·lar el rol al WS1

```powershell
Install-WindowsFeature Print-Server -IncludeManagementTools
```

O amb l'eina gràfica: *Administrador del servidor → Afegeix rols → Serveis d'impressió i documents → Servidor d'impressió*.

#### 2. Crear el port i les dues impressores lògiques

```powershell
Add-PrinterPort -Name "IP_10.20.0.100" -PrinterHostAddress "10.20.0.100"      # port TCP/IP estàndard (9100)
Get-PrinterDriver                                                         # controladors disponibles
Add-PrinterDriver -Name "Microsoft PS Class Driver"                       # o el del fabricant
Add-Printer -Name "Aula-BN"    -DriverName "Microsoft PS Class Driver" -PortName "IP_10.20.0.100" -Location "Aula 2.01"
Add-Printer -Name "Aula-Color" -DriverName "Microsoft PS Class Driver" -PortName "IP_10.20.0.100" -Location "Aula 2.01"
Set-PrintConfiguration -PrinterName "Aula-BN" -Color $false
```

Si l'aparell no accepta PostScript, fes servir el controlador del fabricant o el `Microsoft PCL6 Class Driver`. Mira quin «idioma» accepta la impressora: és el que s'anomena controlador **en blanc i negre i en color**.

#### 3. Compartir i publicar

```powershell
Set-Printer -Name "Aula-BN"    -Shared $true -ShareName "Aula-BN"    -Published $true
Set-Printer -Name "Aula-Color" -Shared $true -ShareName "Aula-Color" -Published $true
```

A l'eina gràfica: *Propietats → Ús compartit → Comparteix aquesta impressora* i **Mostra a la llista del directori**.

#### 4. Protegir la cua amb un grup de seguretat

1. Crea el grup global `G_Impressio` a l'AD i hi afegeix els usuaris que hi poden imprimir.
2. A *Propietats → Seguretat* de `Aula-BN`: afegeix `G_Impressio` amb **Imprimeix** i treu **Imprimeix** a *Tothom* (*Everyone*).
3. Fes el mateix a `Aula-Color` amb el grup que hagis decidit.

#### 5. Comprovar que és al directori

```powershell
Get-ADObject -Filter 'objectClass -eq "printQueue"' -Properties printerName, serverName, location |
  Format-Table printerName, serverName, location
```

A *Usuaris i equips de l'Active Directory*, activa *Visualitza → Usuaris, contactes, grups i equips com a contenidors*. Obre l'equip **WS1**: hi veuràs les impressores publicades.

### Com es comprova

- `Get-Printer` amb les dues impressores *Shared* i *Published*.
- L'objecte `printQueue` al directori, amb la consulta o la captura de la consola.
- La pestanya **Seguretat** amb el grup, i la prova positiva i la negativa de l'apartat a.1.

### Errors habituals

- Compartir sense **publicar**: la impressora funciona amb `\\ws1\Aula-BN`, però no surt a la cerca de l'AD.
- Deixar *Tothom* amb permís d'imprimir: la protecció pel grup no serveix de res.
- Crear dues impressores lògiques idèntiques: si són iguals, no estan **classificades**. Cada una ha de tenir una configuració o uns permisos diferents.


---
[← Anterior: d.1](06-d1-cups-web.md) · [Inici](README.md) · [Següent: e.2 →](08-e2-impressora-pdf.md)
