#!/usr/bin/env python3
"""Falla si alguna pàgina del lloc carrega scripts, estils, fonts o imatges de fora.
Els enllaços normals (<a href>) a webs externes sí que es permeten.
Ús: python3 scripts/comprova_externs.py site
"""
import pathlib, re, sys

arrel = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else "site")
PATRONS = [
    re.compile(r'<script[^>]+src="(https?:)?//', re.I),
    re.compile(r'<link[^>]+href="(https?:)?//[^"]*"[^>]*rel="(stylesheet|preconnect|preload|dns-prefetch)', re.I),
    re.compile(r'<link[^>]+rel="(stylesheet|preconnect|preload|dns-prefetch)"[^>]+href="(https?:)?//', re.I),
    re.compile(r'<(img|iframe|source|video|audio)[^>]+src="(https?:)?//', re.I),
    re.compile(r'fonts\.(googleapis|gstatic)\.com', re.I),
    re.compile(r'googletagmanager|google-analytics|plausible\.io|matomo', re.I),
]
errors = []
for f in arrel.rglob("*.html"):
    text = f.read_text(encoding="utf-8", errors="ignore")
    for p in PATRONS:
        for m in p.finditer(text):
            errors.append("%s: %s" % (f.relative_to(arrel), text[m.start():m.start() + 120]))
if errors:
    print("Recursos externs trobats:\n" + "\n".join(errors[:50]))
    sys.exit(1)
print("Cap recurs extern a %d pàgines." % len(list(arrel.rglob('*.html'))))
