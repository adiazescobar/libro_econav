#!/bin/bash
# Mide, ya dibujadas por MathJax, las fórmulas que no caben en la página.
# Uso: herramientas/revisar_formulas.sh [ancho de ventana, por defecto 1300]
cd "$(dirname "$0")/../docs" || exit 1
W=${1:-1300}; CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
for p in $(ls *.html | grep -v -E '^(index|404|prueba-de-entrada|_)'); do
  python3 -c "import sys;s=open('$p').read();j=open('../herramientas/medir_formulas.js').read();open('_chk.html','w').write(s.replace('</body>',j+'</body>'))"
  echo "== $p: $("$CHROME" --headless=new --disable-gpu --window-size=$W,900 --virtual-time-budget=30000 --dump-dom "file://$PWD/_chk.html" 2>/dev/null | python3 -c "import sys,re,html;t=sys.stdin.read();m=re.search(r'<pre id=\"REPORTE\">(.*?)</pre>',t,re.S);print(html.unescape(m.group(1)).strip() if m else 'sin reporte')")"
done
rm -f _chk.html
