#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Genera includes/abreviatures.md (descripció en passar el ratolí per sobre de cada sigla)
i docs/glossari.md (pàgina de consulta) a partir de la mateixa llista."""
import os, sys
ARREL = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
G = [
 ("AD", "Active Directory: el servei de directori de Microsoft"),
 ("AD DS", "Active Directory Domain Services: el rol que converteix un Windows Server en controlador de domini"),
 ("AGDLP", "Comptes → grups Globals → grups de Domini Locals → Permisos: model per assignar permisos"),
 ("AWS", "Amazon Web Services: núvol públic d'Amazon"),
 ("BIOS", "Basic Input/Output System: microprogramari d'arrencada de l'equip"),
 ("BMC", "Baseboard Management Controller: controlador de gestió remota de la placa del servidor"),
 ("CPD", "Centre de Processament de Dades"),
 ("DC", "Domain Controller: controlador de domini"),
 ("DHCP", "Dynamic Host Configuration Protocol: assigna adreces IP i paràmetres de xarxa als equips"),
 ("DN", "Distinguished Name: nom únic d'un objecte al directori"),
 ("DNS", "Domain Name System: tradueix noms a adreces IP i a l'inrevés"),
 ("DSRM", "Directory Services Restore Mode: mode de restauració del controlador de domini"),
 ("EC2", "Elastic Compute Cloud: màquines virtuals d'AWS"),
 ("FOG", "Programari lliure per clonar i desplegar imatges per xarxa"),
 ("FSMO", "Flexible Single Master Operations: rols únics d'un domini o bosc"),
 ("GPO", "Group Policy Object: objecte de directiva de grup"),
 ("HTTP", "Hypertext Transfer Protocol: protocol del web"),
 ("HTTPS", "HTTP xifrat amb TLS"),
 ("IPMI", "Intelligent Platform Management Interface: gestió remota del maquinari del servidor"),
 ("ISO", "Imatge de disc òptic"),
 ("LDAP", "Lightweight Directory Access Protocol: protocol d'accés al directori"),
 ("LDAPS", "LDAP xifrat amb TLS (port 636)"),
 ("MAC", "Media Access Control: adreça física de la targeta de xarxa"),
 ("MMC", "Microsoft Management Console: consoles d'administració de Windows"),
 ("MSI", "Paquet d'instal·lació de Windows Installer"),
 ("NAT", "Network Address Translation: traducció d'adreces de xarxa"),
 ("NetBIOS", "Nom curt (antic) del domini o de l'equip a Windows"),
 ("NFS", "Network File System: compartició de fitxers en xarxa, habitual a Linux"),
 ("NLA", "Network Level Authentication: autenticació prèvia a la sessió d'Escriptori remot"),
 ("PAM", "Pluggable Authentication Modules: mòduls d'autenticació de Linux"),
 ("PID", "Process ID: identificador d'un procés"),
 ("PXE", "Preboot Execution Environment: arrencada d'un equip per la xarxa"),
 ("RDP", "Remote Desktop Protocol: protocol de l'Escriptori remot"),
 ("RSAT", "Remote Server Administration Tools: eines d'administració remota de Windows Server"),
 ("SID", "Security Identifier: identificador de seguretat d'un compte o grup"),
 ("SMB", "Server Message Block: compartició de fitxers i impressores, habitual a Windows"),
 ("SRV", "Registre DNS que indica on és un servei (per exemple, els controladors de domini)"),
 ("SSH", "Secure Shell: accés remot xifrat a la línia d'ordres"),
 ("SSSD", "System Security Services Daemon: integra Linux amb directoris com l'AD"),
 ("TCP", "Transmission Control Protocol: transport fiable orientat a connexió"),
 ("TFTP", "Trivial File Transfer Protocol: transferència senzilla de fitxers, usada a l'arrencada per xarxa"),
 ("UDP", "User Datagram Protocol: transport sense connexió"),
 ("UO", "Unitat organitzativa: contenidor del directori per organitzar objectes i aplicar GPO"),
 ("VM", "Màquina virtual"),
]
open(os.path.join(ARREL, "includes", "abreviatures.md"), "w", encoding="utf-8").write(
    "".join("*[%s]: %s\n" % (s, d) for s, d in G))
p = ["# Glossari", "", "Sigles i termes que surten sovint als materials. A qualsevol pàgina, si passes el ratolí "
     "per sobre d'una d'aquestes sigles (o la toques al mòbil), en veuràs la descripció.", "",
     "| Sigla | Què vol dir |", "|---|---|"]
p += ["| **%s** | %s |" % (s, d[0].upper() + d[1:]) for s, d in sorted(G, key=lambda x: x[0].lower())]
open(os.path.join(ARREL, "docs", "glossari.md"), "w", encoding="utf-8").write("\n".join(p) + "\n")
print("glossari:", len(G), "entrades")
