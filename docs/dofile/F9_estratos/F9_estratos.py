# Sesion 9. Estratos con probabilidades distintas (version Python).
# Lee la muestra que exporta F9_estratos.do (F9_muestra.csv) y reproduce sus tres estimadores.
# Requiere: pip install pandas statsmodels
import pandas as pd
import statsmodels.formula.api as smf

d = pd.read_csv("F9_muestra.csv")
rob = dict(cov_type="HC1", use_t=True)

# (a) Diferencia de promedios sin instituciones
print(smf.ols("y ~ D", d).fit(**rob).params["D"])
# (b) Efectos fijos de institucion
fe = smf.ols("y ~ D + C(inst)", d).fit(**rob)
print(fe.params["D"], fe.bse["D"])
# (c) ATE: diferencia dentro de cada institucion, promediada con el tamano de cada una.
#     Solo instituciones con tratados y controles.
ok = d.groupby("inst").D.transform("std") > 0
dd = d[ok]
m = dd.groupby(["inst", "D"]).y.mean().unstack()
n = dd.groupby("inst").size()
print(((m[1] - m[0]) * n).sum() / n.sum())

# Los pesos implicitos de los efectos fijos: n_s * p_s * (1 - p_s)
g = d.groupby("inst").agg(n=("D", "size"), p=("D", "mean"))
g["peso_fe"] = g.n * g.p * (1 - g.p) / (g.n * g.p * (1 - g.p)).sum()
g["peso_ate"] = g.n / g.n.sum()
print(g.round(3))
