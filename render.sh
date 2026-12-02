#!/bin/bash
# Renderiza el libro, copia los artefactos y los archivos descargables a docs/.
set -euo pipefail
cd "$(dirname "$0")"
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript -e 'bookdown::render_book("index.Rmd", "bookdown::gitbook", quiet = TRUE)'
python3 artefactos/empaquetar.py
for f in dofile/*/*.{do,R,py,csv,dta,ipynb,png,zip,txt,pdf}; do
  [ -e "$f" ] || continue
  mkdir -p "docs/$(dirname "$f")"; cp -X "$f" "docs/$f"
done
rm -f docs/*.md
echo "Listo: docs/"
