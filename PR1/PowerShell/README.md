[M06](../../README.md) › **Projecte 1 (PR1)** › **PowerShell**

# M06 · PR1 — PowerShell per seguir les demos

A les demos de Windows del PR1 (RA1, RA2, RA3, RA4 i RA6) farem servir moltes ordres de PowerShell. Aquí tens el que et cal per no perdre't: una **sessió zero** per aprendre a llegir les ordres, una **xuleta d'una pàgina per RA** i uns **scripts ja fets** per a les ordres més llargues.

Versió 1.0 · 18/12/2026 · Ordres contrastades amb la documentació oficial: comprova-les al teu entorn i fes una instantània abans de les accions de risc.

## Sessió zero

Fitxa pràctica de la primera sessió de la RA1 (1–2 hores): ordres Verb-Nom, ajuda, paràmetres, objectes, canonada, variables, ordres de xarxa, canvis amb `-WhatIf`, scripts i errors. Exercicis E1–E15, repte final i autoavaluació.

- [Sessió zero (web)](sessio-zero.md)
- [Sessió zero (PDF)](pdf/PR1_M06_PowerShell_Sessio_zero_alumnat.pdf)

## Xuletes per RA

Una pàgina amb les ordres que surten a les demos de cada RA: què fa cada una i un exemple.

| RA | Xuleta |
|---|---|
| RA1 · Servei de directori | [PR1_M06_RA1_Xuleta_PowerShell.pdf](pdf/PR1_M06_RA1_Xuleta_PowerShell.pdf) |
| RA2 · Processos i serveis de xarxa | [PR1_M06_RA2_Xuleta_PowerShell.pdf](pdf/PR1_M06_RA2_Xuleta_PowerShell.pdf) |
| RA3 · Automatització de tasques | [PR1_M06_RA3_Xuleta_PowerShell.pdf](pdf/PR1_M06_RA3_Xuleta_PowerShell.pdf) |
| RA4 · Administració remota | [PR1_M06_RA4_Xuleta_PowerShell.pdf](pdf/PR1_M06_RA4_Xuleta_PowerShell.pdf) |
| RA6 · Integració de sistemes | [PR1_M06_RA6_Xuleta_PowerShell.pdf](pdf/PR1_M06_RA6_Xuleta_PowerShell.pdf) |

## Scripts ja fets

Per a les ordres llargues de les demos. **Baixa'ls tots junts:** [PR1_M06_PowerShell_scripts.zip](scripts/PR1_M06_PowerShell_scripts.zip) (inclou el [LLEGEIX-ME](scripts/LLEGEIX-ME.txt)).

**Com es fan servir:**

1. Obre el `.ps1` amb el Bloc de notes i llegeix la capçalera: què fa, on s'executa i un exemple.
2. Canvia només els valors del bloc `param( ... )` del principi (número de grup, domini, usuaris...), o passa'ls en executar-lo.
3. PowerShell com a administrador, a la carpeta dels scripts: `powershell -ExecutionPolicy Bypass -File .\nom-del-script.ps1 -Grup 3`
4. Si el script admet `-WhatIf`, prova'l primer així: diu què faria sense fer-ho.
5. Llegeix la comprovació del final: és el que has de veure.

| RA | Script | On | Què fa |
|---|---|---|---|
| RA1 | [PR1-RA1-01-Prepara-Servidor.ps1](scripts/PR1-RA1-01-Prepara-Servidor.ps1) | WS1 | IP fixa, DNS i nom del servidor |
| RA1 | [PR1-RA1-01-Promou-DC.ps1](scripts/PR1-RA1-01-Promou-DC.ps1) | WS1 | Rols AD DS i DNS, assaig i promoció a DC |
| RA1 | [PR1-RA1-03-Crea-Estructura.ps1](scripts/PR1-RA1-03-Crea-Estructura.ps1) | WS1 | UO, usuaris, grups AGDLP, carpeta amb permís i GPO |
| RA1 | [PR1-RA1-Comprova-Domini.ps1](scripts/PR1-RA1-Comprova-Domini.ps1) | WS1 | Revisió del domini i cerques de f.1 (no canvia res) |
| RA1 | [PR1-RA1-04-Comparteix-Software.ps1](scripts/PR1-RA1-04-Comparteix-Software.ps1) | WS1 | Carpeta `C:\Software`, recurs `Software$` i WC1 a la UO Equips |
| RA1 | [PR1-RA1-05-Uneix-Client.ps1](scripts/PR1-RA1-05-Uneix-Client.ps1) | WC1 | Xarxa de WC1 i unió al domini |
| RA1 | [PR1-RA1-06-Activa-RDP.ps1](scripts/PR1-RA1-06-Activa-RDP.ps1) | WS1 | Escriptori remot amb NLA |
| RA2 | [PR1-RA2-02-Inventari-Serveis.ps1](scripts/PR1-RA2-02-Inventari-Serveis.ps1) | WS1 | Serveis, PID, dependències i arrencada (no canvia res) |
| RA3 | [PR1-RA3-02-Crea-Tasca-Copia.ps1](scripts/PR1-RA3-02-Crea-Tasca-Copia.ps1) | WS1 | Guió de còpia i tasca programada (`-Esborra` ho treu) |
| RA4 | [PR1-RA4-04-Serveis-Remots-WS1.ps1](scripts/PR1-RA4-04-Serveis-Remots-WS1.ps1) | WS1 | RDP amb NLA, WinRM i OpenSSH |
| RA4 | [PR1-RA4-05-Instal-la-RSAT.ps1](scripts/PR1-RA4-05-Instal-la-RSAT.ps1) | WC1 | RSAT d'AD, DNS, GPO i Server Manager |
| RA4 | [PR1-RA4-06-Sessions-Remotes.ps1](scripts/PR1-RA4-06-Sessions-Remotes.ps1) | WS1 | Qui està connectat i des d'on (no canvia res) |
| RA6 | [PR1-RA6-04-Ajusta-Software.ps1](scripts/PR1-RA6-04-Ajusta-Software.ps1) | WS1 | `Software$` amb el mínim privilegi |
| RA6 | [PR1-RA6-06-Prova-Serveis.ps1](scripts/PR1-RA6-06-Prova-Serveis.ps1) | WC1 | Prova de tots els serveis de l'escenari (no canvia res) |

> **Avís:** fes servir els scripts només amb màquines de laboratori en xarxes aïllades, i fes una instantània de la VM abans d'executar-ne un que canviï coses. Entendre les ordres forma part de la RA: llegeix el script amb la demo al costat.

---

[M06](../../README.md)
