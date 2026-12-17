# Demos de la RA3

!!! warning "Material de suport per a les classes"
    Aquestes demos són el guió pas a pas que segueix el professorat a l'aula. Les ordres s'han contrastat
    amb la documentació oficial, però **no totes s'han provat encara al laboratori**. Fes servir sempre
    els valors del teu grup i fes una instantània de les màquines abans de les accions de risc.

Cada demo indica a quina <span class="etq etq-maquina">Màquina</span> ets, què fa cada ordre (<span class="etq etq-fa">Què fa</span>), què <span class="etq etq-veure">Has de veure</span> abans de continuar i què fer <span class="etq etq-falla">Si no surt</span>.

| Demo | Criteris | Durada |
|---|---|---|
| [Demo 1 · Planificar tasques a Linux: at, cron i systemd timers](01-planificar-linux.md) | Base de b.1, b.2 i d.2 (criteris b, c i d del currículum) | 60–75 min |
| [Demo 2 · El Programador de tasques de Windows (eina gràfica) i les seves ordres](02-programador-windows.md) | Eines gràfiques per planificar (lletra G; criteris f i g del currículum) | 40–50 min |
| [Demo 3 · Apagada automàtica del Proxmox: programar-la i comprovar-la sense apagar](03-apagada-proxmox.md) | b.1 · b.2 | 60–75 min |
| [Demo 4 · Còpies periòdiques de les VM del CPD amb la interfície de Proxmox, i restauració](04-copies-proxmox.md) | g.1 · h.1 | 60–75 min |
| [Demo 5 · Còpies periòdiques del programari d'una VM: guió, timer, retenció i restauració](05-copies-programari.md) | d.2 · h.1 | 50–60 min |
| [Demo 6 · Vagrantfile general: quatre màquines, quatre xarxes i el pont br0](06-vagrantfile-br0.md) | d.1 · I.1 (i la capa 1 d'I.2) | 75–90 min |
| [Demo 7 · Ansible: controlador a US1, clients a US2–US4 i el primer playbook](07-ansible-controlador.md) | I.2–I.5 (Ansible) · d.2 a les quatre màquines | 60–75 min |
| [Demo 8 · Desplegar amb Ansible els serveis d'US1 i US2: DNS primari i secundari, Apache, Webalizer i NGINX](08-desplegar-us1-us2.md) | I.2 · I.3 | 75–90 min |
| [Demo 9 · Desplegar US3 (FOG) i US4 (iPXE) amb Ansible, i la prova final des de zero](09-desplegar-us3-us4.md) | I.4 · I.5 · I.1–I.5 (prova final) | 75–90 min + la prova final (30–45 min, sense supervisió) |
