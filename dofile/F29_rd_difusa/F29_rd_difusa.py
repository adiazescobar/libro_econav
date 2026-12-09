# Sesion 29. Regresion discontinua difusa. Lee F29_rd.csv (exportado por F29_rd_difusa.do) y reproduce los bloques 1-5.
# Requiere pip install rdrobust linearmodels.
import pandas as pd
import statsmodels.formula.api as smf
from linearmodels.iv import IV2SLS
from rdrobust import rdrobust
d = pd.read_csv("F29_rd.csv")
d["x"] = d.puntaje - 60; d["elegible"] = (d.x >= 0).astype(int); d["elegible_x"] = d.elegible * d.x

# Bloque 1. La regla ya no se cumple siempre
print(pd.crosstab(d.elegible, d.beca, normalize="index"))
# Bloque 2. Primera etapa
print(rdrobust(d.beca, d.puntaje, c=60, h=10, kernel="uniform"))
# Bloque 3. Forma reducida
print(rdrobust(d.matricula, d.puntaje, c=60, h=10, kernel="uniform"))
# Bloque 4. Regresion discontinua difusa
print(rdrobust(d.matricula, d.puntaje, c=60, h=10, kernel="uniform", fuzzy=d.beca))
print(rdrobust(d.matricula, d.puntaje, c=60, fuzzy=d.beca))
# Bloque 5. Lo mismo con MC2E, y la comparacion equivocada
s = d[d.x.abs() <= 10]
print(IV2SLS.from_formula("matricula ~ 1 + x + elegible_x + [beca ~ elegible]", s).fit(cov_type="robust").summary.tables[1])
print(smf.ols("matricula ~ beca + x", s).fit(cov_type="HC1").summary().tables[1])
