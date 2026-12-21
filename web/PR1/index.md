# PR1 · Projecte 1

El primer projecte construeix la infraestructura de l'empresa del grup: un domini d'Active Directory (WS1, WC1, UD1), els servidors Ubuntu desplegats amb Vagrant (US1–US4), el CPD amb Proxmox, els serveis al núvol (AWS i Isard) i l'emmagatzematge compartit amb TrueNAS.

| RA | Guia | Resum |
|---|---|---|
| RA1 · Administració del servei de directori | [Guia](RA1/index.md) | [Resum](RA1/resum.md) |
| RA2 · Administració de processos i serveis de xarxa | [Guia](RA2/index.md) | [Resum](RA2/resum.md) |
| RA3 · Automatització de tasques del sistema | [Guia](RA3/index.md) | [Resum](RA3/resum.md) |
| RA4 · Administració remota del sistema operatiu en xarxa | [Guia](RA4/index.md) | [Resum](RA4/resum.md) |
| RA6 · Integració de sistemes operatius lliures i propietaris | [Guia](RA6/index.md) | [Resum](RA6/resum.md) |

!!! tip "PowerShell per seguir les demos"
    Si gairebé no has fet servir PowerShell, comença per la [sessió zero](powershell/sessio-zero.md). Tens també una xuleta d'una pàgina per RA i scripts ja fets per a les ordres llargues: [PowerShell · sessió zero, xuletes i scripts](powershell/index.md).

!!! note "Com encaixen els RA"
    Moltes peces es construeixen en un RA i es reutilitzen en un altre: per exemple, el DNS d'US1 (RA2) col·labora amb el de WS1 (RA1), i el recurs NFS del TrueNAS (RA6) és el destí de les còpies de la RA3. Cada guia ho indica quan passa.
