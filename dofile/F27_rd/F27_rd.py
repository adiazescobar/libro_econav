# Sesion 27. Regresion discontinua nitida. Lee F27_rd.csv (exportado por F27_rd.do) y reproduce los bloques 1-5.
import pandas as pd
import statsmodels.formula.api as smf
d = pd.read_csv("F27_rd.csv")
rob = lambda f, data: smf.ols(f, data).fit(cov_type="HC1")

# Bloque 1. La regla
print(pd.crosstab(d.beca, d.puntaje >= 60))
# Bloque 2. Comparar con y sin beca
print(rob("matricula ~ beca", d).summary().tables[1])
# Bloque 3. Controlar por el puntaje en toda la muestra
print(rob("matricula ~ beca + x", d).summary().tables[1])
# Bloque 4. Regresion lineal local, ventana de 10 puntos
print(rob("matricula ~ beca * x", d[d.x.abs() <= 10]).summary().tables[1])
# Bloque 5. El ancho de la ventana
for h in [20, 10, 5, 2.5]:
    s = d[d.x.abs() <= h]; m = rob("matricula ~ beca * x", s)
    print(f"ventana {h:4.1f}:  efecto {m.params['beca']:6.3f}  (EE {m.bse['beca']:5.3f})  n = {len(s)}")
