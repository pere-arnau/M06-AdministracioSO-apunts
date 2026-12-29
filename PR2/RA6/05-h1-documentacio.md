[M06](../../README.md) › **Projecte 2 (PR2)** › [RA6 · Integració de sistemes](README.md)

[← Anterior: f.1](04-f1-comprovar-serveis.md) · [Inici](README.md) · Següent →

# h.1 · Documentar la configuració dels serveis compartits del PR2

> **Què has de saber:** Fer una fitxa per a cada servei compartit del PR2 (correu, webmail, Jabber, NFS de les còpies, impressió) perquè un altre tècnic el pugui entendre, comprovar i tornar a muntar.

**Què demana la rúbrica:** *Documenta la configuració dels serveis instal·lats en la infraestructura informàtica de l'empresa.* (Al PR2: documenta la configuració dels serveis compartits del PR2.)

### Què és

La documentació d'un servei compartit respon a les preguntes que es farà el tècnic que vingui després de tu: **on és**, **qui el fa servir**, **com està configurat**, **per on passa** i **com sé que funciona**. Si no pot respondre-les amb el teu document, li falta alguna cosa.

### Com es fa al PR2

#### Model de fitxa *[FICTÍCIA]*

| Camp | Correu del grup |
|---|---|
| Servidor | Zentyal · `10.60.X.20` · Orange (Postfix i Dovecot) |
| Recurs | Bústies dels usuaris del domini `grupX.lan` |
| Clients | Thunderbird a Windows (PC de l'aula) i a Linux (UDG); webmail (SOGo) des del navegador |
| Protocol i port | SMTP 25 (entre servidors) · *submission* 587 amb STARTTLS · IMAP 993 |
| Regles del tallafocs | Green → Orange permès per defecte; des de fora, redirecció del 443 cap a l'nginx |
| Com es connecta | Compte `usuari@grupX.lan`, servidor `mail.grupX.lan`, certificat del Zentyal |
| Com es comprova | Correu de Windows a Linux i de Linux a Windows; `nc -zv mail.grupX.lan 993` |
| Riscos i millores | Certificat autosignat (en producció, d'una autoritat reconeguda); quota de les bústies |

Afegeix-hi els registres DNS MX i A. Fes el mateix per al **webmail** (URL, nginx, certificat), **Jabber** (domini, port, qui hi té compte), l'**NFS** de les còpies (una línia si no canvia respecte del PR1) i la **impressió** (enllaç a la RA5).

#### Un esquema de qui comparteix què

```mermaid
flowchart LR
  subgraph Orange
    ZEN["Zentyal<br/>correu · Jabber · SOGo"]
    NGX["nginx"]
  end
  subgraph Green
    UDG["UDG (Linux)"]
  end
  PC["PC de l'aula (Windows)"] -->|443| NGX --> ZEN
  UDG -->|"993 · 587 · 5222"| ZEN
```

#### Treu les dades del sistema

```bash
sudo ss -tlnp                                     # Zentyal: ports en servei
# certificat del correu: de qui és, qui l'ha signat i quan caduca
openssl s_client -connect mail.grupX.lan:993 </dev/null 2>/dev/null | openssl x509 -noout -subject -issuer -enddate
```

Apunta la **data en què caduca** el certificat: aquell dia, el correu deixarà d'anar a tothom alhora.

Del Zentyal, una captura de cada pantalla de configuració, retallada i amb una frase que digui què s'hi veu.

### Com es comprova

- Una fitxa per servei, amb tots els camps. Si no hi ha cap regla, escriu «cap»: un camp buit no diu si no n'hi ha o si t'ho has deixat.
- La prova de debò: deixa la fitxa a un altre grup. Sap a quina màquina entrar, quin port provar i quina regla mirar, sense preguntar-te res?
- L'esquema de qui comparteix què.
- Coherència: el que diu la documentació és el que surt a les proves de l'[f.1](04-f1-comprovar-serveis.md).

### Errors habituals

- Documentar només com s'instal·la i no com està configurat.
- Escriure contrasenyes a la documentació (digues on es guarden, no quines són).
- Oblidar les regles del tallafocs: sense elles, el servei no és reproduïble.


---
[← Anterior: f.1](04-f1-comprovar-serveis.md) · [Inici](README.md) · Següent →
