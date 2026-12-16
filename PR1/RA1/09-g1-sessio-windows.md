[M06](../../README.md) › **Projecte 1 (PR1)** › [RA1 · Servei de directori](README.md)

[← Anterior: f.1](08-f1-cerques.md) · [Inici](README.md) · [Següent: g.2 →](10-g2-sessio-linux.md)

# g.1 · Iniciar sessió amb un usuari del domini (Windows)

> **Què has de saber:** Autenticació centralitzada i Kerberos, al DC i a WC1.

### Què és

L'avantatge principal d'un domini és l'**autenticació centralitzada**: cada usuari té **un sol compte**, guardat a WS1, i el pot fer servir a **qualsevol equip** del domini. Qui comprova la contrasenya és el controlador de domini, amb **Kerberos** (teoria, apartat 3).

```mermaid
sequenceDiagram
    participant U as WC1 (usuari)
    participant DC as WS1 (controlador)
    U->>DC: Soc l'usuari ncognom (i ho demostro)
    DC-->>U: Tiquet
    U->>DC: Amb aquest tiquet, vull entrar a un servei
    DC-->>U: Tiquet del servei
```

### Com es fa al PR1

Has de demostrar **dues coses**:

1. Una **sessió remota a WS1** (Escriptori remot) amb un usuari del domini.
2. Una **sessió local a WC1** amb un usuari del domini: a la pantalla d'inici, tria *Un altre usuari* i escriu `GRUPX\usuari`.

### Com es comprova

Un cop dins de WC1:

```bat
whoami
echo %LOGONSERVER%
klist
```

`whoami` ha de mostrar `grupx\usuari`, `%LOGONSERVER%` ha de ser `\\WS1` i `klist` ha de mostrar els tiquets de Kerberos.

Compte: si WS1 està apagat, WC1 et pot deixar entrar amb la contrasenya que recorda de l'última vegada. Per això cal mostrar `LOGONSERVER` i `klist`.

### Errors habituals

- Entrar amb un **usuari local** que té el mateix nom.
- **Hora** desfasada entre WC1 i WS1.
- Contrasenya caducada o que s'ha de canviar en el primer inici.

---
[← Anterior: f.1](08-f1-cerques.md) · [Inici](README.md) · [Següent: g.2 →](10-g2-sessio-linux.md)
