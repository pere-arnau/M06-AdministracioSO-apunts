[M06](../../README.md) › **Projecte 1 (PR1)** › [RA1 · Servei de directori](README.md)

[← Anterior: i.1](13-i1-eines-comandes.md) · [Inici](README.md) · Següent →

# j.1 · Documentar l'estructura i la implantació

> **Què has de saber:** La visió de conjunt del teu domini, perquè una altra persona el pugui entendre i refer.

### Què és

L'apartat j.1 **no és repetir** els altres apartats. És la **visió de conjunt**: el que hauria de llegir una altra persona per entendre el teu domini i poder-lo administrar demà sense preguntar-te res.

```mermaid
flowchart TD
    J["j.1 · Visió de conjunt"] --> T["Xarxa i adreces"]
    J --> O["Arbre d'UO"]
    J --> AG["Usuaris i grups (AGDLP)"]
    J --> GP["GPO"]
    J --> DNS["DNS"]
    J --> PR["Proves i errors resolts"]
    J --> B["Bibliografia"]
```

### Com es fa al PR1

Inclou aquests set elements:

1. **Xarxa i adreces**: un diagrama amb WS1, WC1, UD1 i US1 i una taula de noms i IP.
2. **Arbre d'UO** del domini.
3. **Usuaris i grups**: qui és a cada grup i quins permisos té (AGDLP).
4. **GPO**: nom, on està vinculada i què fa.
5. **DNS**: la zona del domini, la delegació des d'US1 i el reenviador cap a US1.
6. **Proves i errors resolts**: la prova, la màquina on es fa, el resultat i, si hi va haver un problema, com el vas resoldre.
7. **Bibliografia**: títol, organització, adreça web i data de consulta.

### Com ha de ser la memòria

- Un **document únic** amb portada, índex i pàgines numerades.
- Per a cada apartat: **objectiu, procediment, prova i resultat**.
- Les sortides de les comandes **en text** i amb un comentari.
- Cada captura amb un peu que digui **de quina màquina és i què demostra**. Per exemple: *Figura 4. WC1: whoami i klist amb un usuari del domini (g.1)*.
- **Cap contrasenya** ni dada personal real.

---
[← Anterior: i.1](13-i1-eines-comandes.md) · [Inici](README.md) · Següent →
