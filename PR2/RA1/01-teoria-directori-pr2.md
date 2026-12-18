[M06](../../README.md) › **Projecte 2 (PR2)** › [RA1 · Servei de directori](README.md)

← Anterior · [Inici](README.md) · [Següent: Context →](00-infraestructura.md)

# Teoria · El directori al PR2: què hi ha de nou

> **Què has de saber:** Com s'aplica una directiva de grup (GPO), com es comprova quines directives ha rebut un equip i un usuari, i per què el PR2 no repeteix el que ja vas fer al PR1.

La teoria general del servei de directori (què és l'AD, dominis, controladors, objectes, UO, grups i GPO) ja la vas treballar al **PR1**: la tens a la [teoria de la RA1 del PR1](../../PR1/RA1/00-teoria.md). Aquesta pàgina només explica el que és **nou** al PR2.

### 1. Recordatori: com s'aplica una GPO

Una **GPO** és un paquet de configuracions que s'enllaça a un **lloc**, un **domini** o una **UO**. S'aplica a tots els usuaris o equips que hi ha a dins.

| Part de la GPO | S'aplica… | Quan |
|---|---|---|
| **Configuració de l'equip** | A l'equip, sigui qui sigui l'usuari | En engegar l'equip i cada 90 minuts (± 30) |
| **Configuració de l'usuari** | A l'usuari, sigui on sigui que iniciï sessió | En iniciar la sessió i cada 90 minuts (± 30) |

Si hi ha diverses GPO, s'apliquen en aquest ordre: **local → lloc → domini → UO** (de la UO més gran a la més petita). Si dues GPO toquen el mateix paràmetre, guanya **l'última que s'aplica**, la que és més a prop de l'objecte.

### 2. Comprovar les GPO: `gpupdate` i `gpresult`

| Ordre o eina | Què fa |
|---|---|
| `gpupdate /force` | Torna a aplicar ara mateix totes les GPO, sense esperar els 90 minuts |
| `gpresult /r` | Resum: quines GPO s'han aplicat a l'equip i a l'usuari, i quines s'han filtrat i per què |
| `gpresult /h informe.html` | El mateix, en un informe web detallat |
| `gpresult /scope computer /v` | Només la part de l'equip, amb tot el detall |
| **Resultats de directiva de grup** (consola `gpmc.msc`) | Des del DC, l'informe de qualsevol usuari en qualsevol equip del domini |
| **RSoP** (`rsop.msc`) | Conjunt resultant de directives, en una consola gràfica |

### Per saber-ne més

- Microsoft Learn: *gpupdate*, *gpresult*, *Group Policy Results*.
