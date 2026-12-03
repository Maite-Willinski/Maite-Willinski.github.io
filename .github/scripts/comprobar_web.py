#!/usr/bin/env python3
"""Comprueba las páginas HTML del portafolio antes de publicarlas.

- IDs repetidos dentro de una página
- Imágenes sin texto alternativo (alt)
- Enlaces y recursos locales que no existen (href, src, srcset)
- Anclas (#seccion) que no apuntan a ningún id
- Enlaces que abren pestaña nueva sin rel="noopener"

Uso: python3 .github/scripts/comprobar_web.py index.html 404.html
Sale con código 1 si encuentra algún error (y así la Action falla).
"""
import sys
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import urlparse, unquote

RAIZ = Path(__file__).resolve().parents[2]


class Revisor(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids, self.enlaces, self.errores = {}, [], []

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        linea = self.getpos()[0]
        if "id" in a:
            if a["id"] in self.ids:
                self.errores.append(f"línea {linea}: id repetido '{a['id']}'")
            self.ids[a["id"]] = linea
        if tag == "img" and "alt" not in a:
            self.errores.append(f"línea {linea}: imagen sin alt ({a.get('src')})")
        if tag == "a" and a.get("target") == "_blank" and "noopener" not in (a.get("rel") or ""):
            self.errores.append(f"línea {linea}: enlace a pestaña nueva sin rel=\"noopener\"")
        for attr in ("href", "src"):
            if a.get(attr):
                self.enlaces.append((linea, a[attr]))
        if a.get("srcset"):
            for parte in a["srcset"].split(","):
                self.enlaces.append((linea, parte.strip().split(" ")[0]))


def revisar(pagina: Path):
    r = Revisor()
    r.feed(pagina.read_text(encoding="utf-8"))
    errores = list(r.errores)
    for linea, url in r.enlaces:
        u = urlparse(url)
        if u.scheme in ("http", "https", "mailto", "tel", "data") or url.startswith("//"):
            continue  # los externos los revisa lychee
        if url.startswith("#"):
            if url != "#" and url[1:] not in r.ids:
                errores.append(f"línea {linea}: el ancla {url} no existe")
            continue
        ruta = unquote(u.path)
        destino = (RAIZ / ruta.lstrip("/")) if ruta.startswith("/") else (pagina.parent / ruta)
        if ruta and not destino.exists():
            # el CV puede no estar subido todavía: la web oculta el botón sola
            if "assets/CV_" in ruta:
                print(f"  aviso: {pagina.name} línea {linea}: falta {ruta} (el botón se oculta solo)")
                continue
            errores.append(f"línea {linea}: no existe el archivo {ruta}")
    return errores


def main():
    paginas = [Path(p) for p in sys.argv[1:]] or [RAIZ / "index.html", RAIZ / "404.html"]
    total = 0
    for p in paginas:
        errores = revisar(p.resolve())
        estado = "OK" if not errores else f"{len(errores)} error(es)"
        print(f"{p.name}: {estado}")
        for e in errores:
            print(f"  - {e}")
        total += len(errores)
    sys.exit(1 if total else 0)


if __name__ == "__main__":
    main()
