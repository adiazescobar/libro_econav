"""Envuelve cada artefacto (fragmento HTML publicado en claude.ai) en una página
completa para el libro y avisa su altura al capítulo que lo incrusta.
Uso: python3 artefactos/empaquetar.py [carpeta_salida]   (por defecto docs/artefactos)"""
import pathlib, sys

AQUI = pathlib.Path(__file__).resolve().parent
SALIDA = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else AQUI.parent / "docs" / "artefactos"

CABEZA = """<!doctype html>
<html lang="es" data-theme="light"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<style>body{margin:0}img{max-width:100%}[hidden]{display:none!important}</style>
</head><body>
"""
PIE = """
<script>
(() => {
  const avisar = () => parent.postMessage({artefacto: location.pathname + location.hash,
    alto: Math.ceil(document.body.getBoundingClientRect().height)}, "*");
  new ResizeObserver(avisar).observe(document.body);
  addEventListener("hashchange", avisar); addEventListener("load", avisar);
})();
</script>
</body></html>
"""

SALIDA.mkdir(parents=True, exist_ok=True)
for f in sorted(p for p in AQUI.glob("*.html") if not p.name.startswith("_")):
    (SALIDA / f.name).write_text(CABEZA + f.read_text(encoding="utf-8") + PIE, encoding="utf-8")
    print("->", SALIDA / f.name)
