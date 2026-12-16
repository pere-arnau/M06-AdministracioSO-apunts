[M06](../../README.md) › **Projecte 1 (PR1)** › [RA1 · Servei de directori](README.md)

[← Anterior: g.1](09-g1-sessio-windows.md) · [Inici](README.md) · [Següent: h.1 →](11-h1-client-windows.md)

# g.2 · Iniciar sessió amb un usuari del domini (Linux)

> **Què has de saber:** realmd i SSSD a UD1, i la carpeta personal automàtica.

### Què és

Un Linux també pot fer servir l'Active Directory per identificar els usuaris. A Ubuntu es fa amb tres peces:

| Peça | Què fa |
|---|---|
| **realmd** (`realm`) | Troba el domini i hi uneix l'equip |
| **SSSD** | Cada vegada que algú entra, pregunta a WS1 qui és i comprova la contrasenya |
| **mkhomedir** | Crea la carpeta personal (`/home/...`) la primera vegada que l'usuari entra |

```mermaid
flowchart LR
    L["Inici de sessió a UD1"] --> SSSD["SSSD"]
    SSSD -- "qui és? (LDAP)" --> WS1["WS1"]
    SSSD -- "contrasenya (Kerberos)" --> WS1
    L --> MK["mkhomedir<br/>crea /home/..."]
```

### Com es fa al PR1

1. Comprova que UD1 té **WS1 com a DNS** i l'**hora** correcta.
2. Instal·la els paquets i uneix l'equip:

```bash
sudo apt install -y sssd-ad sssd-tools realmd adcli
sudo realm discover grupX.xxx.yyy
sudo realm join -U Administrator grupX.xxx.yyy
sudo pam-auth-update --enable mkhomedir
```

3. Tanca la sessió i **entra a la pantalla gràfica** amb `usuari@grupX.xxx.yyy`.

### Com es comprova

```bash
id usuari@grupX.xxx.yyy
ls /home
```

`id` ha de mostrar l'usuari i els seus grups del domini, i a `/home` hi ha d'haver la seva carpeta.

### Errors habituals

- `realm discover` no troba res: el DNS d'UD1 no és WS1.
- `realm join` falla: l'**hora** està desfasada.
- L'usuari existeix però no es crea la carpeta: falta **mkhomedir**.

---
[← Anterior: g.1](09-g1-sessio-windows.md) · [Inici](README.md) · [Següent: h.1 →](11-h1-client-windows.md)
