[M06](../../README.md) › **Projecte 2 (PR2)** › [RA1 · Servei de directori](README.md)

[← Anterior: f.1](03-f1-filtres-ldap.md) · [Inici](README.md) · [Següent: j.1 →](05-j1-documentacio.md)

# i.1 · Forçar i comprovar l'aplicació de les GPO

> **Què has de saber:** Forçar l'aplicació de les GPO en un client i al DC amb `gpupdate`, comprovar-ne el resultat amb `gpresult` i amb la consola, i comentar a la memòria què vol dir la sortida.

**Què demana la rúbrica:** *a) ordres de la consola cmd: aplicació forçada de GPO en un client i/o al DC; cal reproduir el resultat a la memòria i comentar-ne les informacions interessants. b) consola d'administració: comprovació de l'aplicació de la GPO a un usuari (b.1) i a un equip (b.2) del domini.*

### Què és

Les GPO no s'apliquen a l'instant: el client les revisa en arrencar, en iniciar sessió i cada 90 minuts. Quan proves una GPO, **forces** l'aplicació amb `gpupdate` i després **comproves** amb `gpresult` quines s'han aplicat i quines no, i per què.

La rúbrica demana dues coses: les **ordres** (part a) i la **consola** (part b). I insisteix que **comentis** la sortida: no n'hi ha prou d'enganxar-la.

### Com es fa al PR2

Fes servir les GPO del teu domini del PR2: la `GPO-Usuaris` enllaçada a la UO `Usuaris` (la que has delegat a la [d.3](02-d3-delegacio-uo.md)), que posa un fons d'escriptori i desactiva el Tauler de control, i una GPO a la UO `Equips-Aula` que canvia el temps de bloqueig de pantalla. Així a `gpresult` veuràs l'efecte de la part d'**usuari** i de la d'**equip**. Si el grup ja té la GPO de la impressora ([RA5 g.2](../RA5/14-g2-impressora-gpo.md)), també hi sortirà: comenta-la, però la i.1 no la puntua.

#### a) Ordres al client (WC1) i al DC (WS1)

**Al client**, inicia la sessió amb l'usuari que vols comprovar i obre **dues finestres** de `cmd`. La part d'equip només es veu com a administrador, però una finestra oberta amb un altre compte no ensenya la part del teu usuari.

A la finestra **normal** (la part d'usuari):

```cmd
gpupdate /force
gpresult /r /scope user
```

A la finestra **d'administrador** (la part d'equip i l'informe web; canvia `DOMINI\usuari` pel teu usuari de prova):

```cmd
gpresult /r /scope computer
gpresult /user DOMINI\usuari /h C:\informe-gpo.html
```

**Al DC**, en una finestra d'administrador, executa `gpupdate /force` i després `gpresult /r`.

Què has de **comentar** de `gpresult /r`:

| Línia de la sortida | Què vol dir |
|---|---|
| *Configuració de l'equip* → *Nom del lloc*, *Controlador de domini* | Quin DC ha donat les GPO |
| *Darrera aplicació de la directiva de grup* | Quan s'han aplicat per última vegada (ha de ser ara mateix) |
| *Objectes de directiva de grup aplicats* | Les GPO que han arribat (hi ha de sortir la GPO que estàs provant) |
| *Els següents GPO no s'han aplicat perquè s'han filtrat* | Les que no han arribat i el motiu (*Vincle desactivat*, *Buit*, *Denegat per seguretat*…) |
| *L'equip / l'usuari forma part dels grups de seguretat següents* | Els grups que fan que una GPO s'apliqui o no |

#### b) Consola d'administració (WS1)

1. `gpmc.msc` → **Resultats de directiva de grup** → clic dret → *Assistent de resultats de directiva de grup*.
2. Tria l'**equip** WC1 i l'**usuari** amb qui has iniciat sessió.
3. A l'informe, la pestanya **Resum** mostra les GPO aplicades a l'equip (b.2) i a l'usuari (b.1). La pestanya **Configuració** mostra cada paràmetre i quina GPO l'ha posat.

També pots fer servir `rsop.msc` al mateix client.

### Com es comprova

- La sortida de `gpupdate /force` i `gpresult /r` **al client (part d'usuari i part d'equip) i al DC**, amb el comentari de cada bloc.
- L'informe de la consola per a un **usuari** (b.1) i per a un **equip** (b.2), amb una GPO del PR2.

### Errors habituals

- Enganxar la sortida sense comentar-la.
- Executar `gpresult /scope computer` sense ser administrador: no mostra la part d'equip.
- Buscar la part d'usuari en una finestra d'administrador oberta amb un altre compte: ensenya les GPO de l'administrador, o diu que l'usuari no té dades (*does not have RSOP data*). Fes servir la finestra normal o afegeix `/user DOMINI\usuari`.
- Una GPO que no s'aplica i no mirar el bloc de *filtrades*, que en diu el motiu.

---
[← Anterior: f.1](03-f1-filtres-ldap.md) · [Inici](README.md) · [Següent: j.1 →](05-j1-documentacio.md)
