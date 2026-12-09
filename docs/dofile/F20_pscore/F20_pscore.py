# Sesion 20. Propensity score. Lee F20_pscore.csv (lo exporta F20_pscore.do) y reproduce los bloques 1-7.
# Los errores estandar de teffects (emparejamiento e IPW) solo los da Stata.
import pandas as pd, numpy as np, statsmodels.formula.api as smf
d = pd.read_csv("F20_pscore.csv")
X = ["educ", "edad", "meses", "mujer"]
# Bloque 1: ingenua, balance y celdas exactas
print(f"Ingenua: {smf.ols('empleo ~ d', d).fit(cov_type='HC1').params['d']:.4f}")
print(d.groupby("d")[X].mean().round(2))
nc = d.groupby(X).d.transform(lambda x: (1 - x).sum())
print("inscritos sin pareja exacta:", int(((d.d == 1) & (nc == 0)).sum()), "de", int(d.d.sum()))
# Bloque 2: propensity score (logit)
d["ps"] = smf.logit("d ~ educ + edad + meses + mujer", d).fit(disp=0).predict(d)
print(d.groupby("d").ps.describe()[["mean", "min", "max"]].round(4))
# Bloque 3: quintiles del propensity score (como xtile)
d["q"] = np.searchsorted(np.percentile(d.ps, [20, 40, 60, 80]), d.ps, side="left") + 1
t = d.groupby(["q", "d"]).empleo.agg(["mean", "count"]).unstack("d")
dif = t[("mean", 1)] - t[("mean", 0)]
print(pd.DataFrame({"n0": t[("count", 0)], "n1": t[("count", 1)], "dif": dif.round(4)}))
print(f"ATT por quintiles: {(dif * t[('count', 1)]).sum() / t[('count', 1)].sum():.4f}")
# Bloque 4: vecino mas cercano en el propensity score, con reemplazo; empates incluidos (como teffects psmatch)
c = d[d.d == 0]; ps0 = c.ps.values; y0 = c.empleo.values
def pareja(p):
    dist = np.abs(ps0 - p); return y0[dist <= dist.min() * (1 + 1e-12) + 1e-15].mean()
tr = d[d.d == 1]
print(f"Emparejamiento por propensity score: {(tr.empleo - tr.ps.apply(pareja)).mean():.4f}")
# Bloque 5: IPW para el ATT: inscritos peso 1, no inscritos ps/(1-ps)
d["w"] = np.where(d.d == 1, 1, d.ps / (1 - d.ps))
print(f"IPW: {smf.wls('empleo ~ d', d, weights=d.w).fit().params['d']:.4f}")
# Bloque 6: diferencias estandarizadas antes y despues de ponderar (como tebalance: varianza ponderada de los controles)
a, b = d[d.d == 1], d[d.d == 0]
for x in X:
    mb = np.average(b[x], weights=b.w)
    vb = np.average((b[x] - mb) ** 2, weights=b.w) * b.w.sum() ** 2 / (b.w.sum() ** 2 - (b.w ** 2).sum())
    print(x, round((a[x].mean() - b[x].mean()) / np.sqrt((a[x].var() + b[x].var()) / 2), 4),
          round((a[x].mean() - mb) / np.sqrt((a[x].var() + vb) / 2), 4))
# Bloque 7: pesos extremos y tamano efectivo
w = d.w[d.d == 0]
print("peso maximo:", round(w.max(), 2), " tamano efectivo:", round(w.sum() ** 2 / (w ** 2).sum(), 1), "de", len(w))
