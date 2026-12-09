# Sesion 26. Variables instrumentales con datos reales (Card, 1995). Lee card.dta de su fuente (libro de Wooldridge) y reproduce los bloques 1-6.
import pandas as pd
import statsmodels.formula.api as smf
from linearmodels.iv import IV2SLS
d = pd.read_stata("http://fmwww.bc.edu/ec-p/data/wooldridge/card.dta")
X = "exper + expersq + black + south + smsa + reg661 + reg662 + reg663 + reg664 + reg665 + reg666 + reg667 + reg668 + smsa66"
ols = lambda f, data=d: smf.ols(f, data).fit(cov_type="HC1")

# Bloque 1. Datos y MCO
print(d[["lwage", "educ", "nearc4"]].describe().round(3))
for f in ["lwage ~ educ", "lwage ~ educ + " + X]:
    m = ols(f); print(f[:20], round(m.params["educ"], 4), round(m.bse["educ"], 4))
# Bloque 2. Primera etapa
pe = ols("educ ~ nearc4 + " + X); print("primera etapa", round(pe.params["nearc4"], 4), round(pe.bse["nearc4"], 4), " F =", round(pe.tvalues["nearc4"] ** 2, 2))
# Bloque 3. Forma reducida
fr = ols("lwage ~ nearc4 + " + X); print("forma reducida", round(fr.params["nearc4"], 4), round(fr.bse["nearc4"], 4))
# Bloque 4. VI (ivregress robust = HC0)
print("forma reducida / primera etapa =", round(fr.params["nearc4"] / pe.params["nearc4"], 4))
vi = IV2SLS.from_formula("lwage ~ 1 + " + X + " + [educ ~ nearc4]", d).fit(cov_type="robust")
print("VI", round(vi.params["educ"], 4), round(vi.std_errors["educ"], 4))
# Bloque 5. Sin controles
vi0 = IV2SLS.from_formula("lwage ~ 1 + [educ ~ nearc4]", d).fit(cov_type="robust")
print("VI sin controles", round(vi0.params["educ"], 4), round(vi0.std_errors["educ"], 4))
# Bloque 6. Balance del instrumento
for v in ["IQ", "KWW", "fatheduc", "motheduc"]:
    dv = d.dropna(subset=[v])
    a, b = ols(v + " ~ nearc4", dv), ols(v + " ~ nearc4 + " + X, dv)
    print(v, "sin:", round(a.params["nearc4"], 4), round(a.bse["nearc4"], 4), " con:", round(b.params["nearc4"], 4), round(b.bse["nearc4"], 4), " n =", len(dv))
