# Sesion 25. Variables instrumentales 2. Lee F25_cumplidores.csv y F25_piloto.csv (exportados por F25_cumplidores.do) y reproduce los bloques 1-5.
import pandas as pd, numpy as np
import statsmodels.formula.api as smf
from linearmodels.iv import IV2SLS
d = pd.read_csv("F25_cumplidores.csv")
iv = lambda f: IV2SLS.from_formula(f, d).fit(cov_type="robust")

# Bloque 1. MCO
print(smf.ols("empleo ~ d + urbano", d).fit(cov_type="HC1").summary().tables[1])
# Bloque 2. Dos primeras etapas; por motivacion solo porque simulamos
print(smf.ols("d ~ cerca + sms + urbano", d).fit(cov_type="HC1").summary().tables[1])
for m in (0, 1):
    print("motivado =", m, smf.ols("d ~ cerca + sms + urbano", d[d.motivado == m]).fit().params[["cerca", "sms"]].round(4).to_dict())
# Bloque 3. VI con cada instrumento
for f in ["empleo ~ 1 + urbano + [d ~ cerca]", "empleo ~ 1 + urbano + sms + [d ~ cerca]", "empleo ~ 1 + urbano + cerca + [d ~ sms]",
          # Bloque 4. Los dos juntos
          "empleo ~ 1 + urbano + [d ~ cerca + sms]"]:
    r = iv(f); print(f, "  VI =", round(r.params["d"], 4), " EE =", round(r.std_errors["d"], 4))

# Bloque 5. 1.000 pilotos de 200 jovenes, solo con el recordatorio
p = pd.read_csv("F25_piloto.csv")
def mco(y, X):
    b, *_ = np.linalg.lstsq(X, y, rcond=None)
    e = y - X @ b
    V = (e @ e) / (len(y) - X.shape[1]) * np.linalg.inv(X.T @ X)
    return b, np.sqrt(np.diag(V))
filas = []
for k, x in p.groupby("piloto"):
    uno = np.ones(len(x))
    Xz = np.column_stack([uno, x.sms, x.urbano]); Xd = np.column_stack([uno, x.d, x.urbano])
    (pe, se), (fr, _), (bm, _) = mco(x.d.values, Xz), mco(x.empleo.values, Xz), mco(x.empleo.values, Xd)
    filas.append({"b_vi": fr[1] / pe[1], "f": (pe[1] / se[1]) ** 2, "b_mco": bm[1]})
r = pd.DataFrame(filas)
# averaged_inverted_cdf: el mismo metodo de percentiles de Stata
q = [.05, .25, .5, .75, .95]
print(pd.DataFrame({c: np.quantile(r[c], q, method="averaged_inverted_cdf") for c in r}, index=q).round(4))
print("F < 10:", (r.f < 10).sum(), "  |VI| > 0,5:", (r.b_vi.abs() > .5).sum())
print(np.quantile(r.b_vi[r.f >= 10], [.05, .5, .95], method="averaged_inverted_cdf").round(4))
