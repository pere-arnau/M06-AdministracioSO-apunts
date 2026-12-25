[M06](../../README.md) › **Projecte 2 (PR2)** › **RA3 · Automatització de tasques**

# M06 · PR2 · RA3 — Automatització de tasques del sistema

Guia de consulta del CFGS ASIX (curs 2026-27). La RA3 del PR2 tracta l'**automatització amb seguretat**: qui pot programar tasques i amb quin compte s'executen, la **còpia de la base de dades** del PR2.1 cap al TrueNAS amb rotació i prova de restauració, l'**alta i baixa de comptes** a Linux a partir d'un fitxer, les **eines gràfiques** de planificació a Linux i a Windows, i la documentació de totes les tasques. El que ja es va fer al PR1 (apagada del Proxmox, Vagrant, còpies de les màquines) no es repeteix. **No substitueix la rúbrica oficial ni les indicacions del professorat.**

Versió 1.1 · 25/12/2026 · També la tens en PDF: [`pdf/PR2_M06_RA3_Guia.pdf`](pdf/PR2_M06_RA3_Guia.pdf) · Resum: [`RESUM.md`](RESUM.md)

> **Rúbrica en revisió.** Aquesta guia segueix la proposta de rúbrica del PR2 que el professorat està validant (6 files, 18 punts). Si alguna fila canvia, la guia s'actualitzarà.

## Índex

| Apartat | Què has de saber |
|---|---|
| [Teoria · Automatitzar amb seguretat](01-teoria-automatitzacio-pr2.md) | Avantatges, restriccions (qui programa i amb quin compte), còpies de bases de dades restaurables, comptes a partir d'un fitxer, eines gràfiques i tasques no interactives |
| [Context · La RA3 dins del PR2](00-infraestructura.md) | Les tasques, les màquines, l'ordre de treball i la relació amb el PR1 |
| [c.1 · Restriccions de seguretat a les tasques programades](02-c1-restriccions.md) | Decidir qui pot programar tasques en un servidor del PR2 (cron.allow, cron.deny, at.allow, at.deny), fer que cada tasca s'executi amb un compte amb els permisos justos, i demostrar-ho amb una prova positiva i una de negativa. |
| [d.1 · Còpia periòdica de la base de dades cap al TrueNAS, amb rotació i prova de restauració](03-d1-copia-bbdd.md) | Programar amb cron una còpia diària de la base de dades del PR2.1 (mysqldump) cap a l'NFS del TrueNAS, que guardi només les còpies dels últims dies (rotació), que deixi registre, i demostrar que una còpia es pot restaurar. |
| [e.1 · Automatitzar l'alta i la baixa de comptes a Linux a partir d'un fitxer](04-e1-comptes-linux.md) | Donar d'alta molts usuaris alhora en un Linux del PR2 a partir d'un fitxer (newusers, chpasswd o un guió), i donar-los de baixa de la mateixa manera, de forma repetible i segura. |
| [f.1 · Instal·lar i configurar una eina gràfica de planificació a Linux](05-f1-eina-grafica-linux.md) | Instal·lar en un Linux del PR2 una eina gràfica per gestionar les tasques programades (per exemple, el mòdul de tasques de Webmin), programar-hi una tasca, i comprovar que el que es fa a l'eina gràfica és el mateix que hi ha a cron. |
| [g.1 · Programar amb el Programador de tasques el guió de detecció de canvi de MAC](06-g1-programador-tasques-mac.md) | Programar amb el Programador de tasques de Windows (eina gràfica) l'execució periòdica de la versió no interactiva del guió que detecta si ha canviat la MAC de la porta d'enllaç, i comprovar-ne l'historial. |
| [h.1 · Documentar les tasques programades del PR2](07-h1-documentacio-tasques.md) | Fer l'inventari de totes les tasques programades del PR2 (Linux i Windows): què fan, quan s'executen, amb quin compte, on deixen el registre i com es comprova que funcionen. |

## Com fer servir aquesta guia

Comença per la [teoria](01-teoria-automatitzacio-pr2.md) i el [context](00-infraestructura.md). Després segueix l'ordre de treball del context: primer les restriccions (c.1), després les tasques (d.1, e.1, f.1, g.1) i al final la documentació (h.1). Substitueix sempre `X` (número de grup) i les adreces pels valors del teu grup.

## Fonts

- Proposta de rúbrica PR2 - M06 (RA3) i enunciat PR2.1 (punt 10, còpies de la base de dades al TrueNAS).
- Teoria Base 0374 (MP06), RA3.
- Documentació oficial: pàgines de manual de Linux (`crontab`, `at`, `newusers`, `chpasswd`, `chage`), MariaDB (`mysqldump`), Webmin, Microsoft Learn (*Task Scheduler*, `ScheduledTasks`).

Les ordres s'han contrastat amb la documentació oficial, però **no s'han provat al laboratori**: comprova-les al teu entorn i fes instantànies abans de les accions de risc (sobretot abans de restaurar còpies).
