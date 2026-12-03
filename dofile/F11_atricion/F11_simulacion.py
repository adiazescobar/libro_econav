# Sesion 11. Atricion. Lee F11_simulacion.csv (lo exporta F11_simulacion.do) y reproduce los bloques 1-3 y 5-8.
# y esta vacio para quienes no se encontraron (r = 0).
import numpy as np, pandas as pd
import statsmodels.formula.api as smf
from scipy.stats import norm

d = pd.read_csv("F11_simulacion.csv")
q1, q0 = d.r[d.z == 1].mean(), d.r[d.z == 0].mean()
print(f"1. Encontrados: con oferta {q1:.3f}, sin oferta {q0:.3f}")
enc = d[d.r == 1]
print(f"2. Balance de x entre encontrados: {smf.ols('x ~ z', enc).fit().params['z']:.4f}")
m1, m0 = enc.y[enc.z == 1].mean(), enc.y[enc.z == 0].mean()
print(f"3. Comparacion entre encontrados: {m1 - m0:.2f}")
ymin, ymax = enc.y.min(), enc.y.max()
print(f"5. Manski: [{(q1*m1+(1-q1)*ymin)-(q0*m0+(1-q0)*ymax):.1f}, {(q1*m1+(1-q1)*ymax)-(q0*m0+(1-q0)*ymin):.1f}]")
p = (q1 - q0) / q1
yt = enc.y[enc.z == 1]
# Percentiles como _pctile de Stata (definicion 2 de Hyndman y Fan)
lo, hi = np.percentile(yt, 100*p, method="averaged_inverted_cdf"), np.percentile(yt, 100*(1-p), method="averaged_inverted_cdf")
print(f"6. Lee: recorte {p:.4f}; [{yt[yt <= hi].mean() - m0:.1f}, {yt[yt >= lo].mean() - m0:.1f}]")
ph = smf.logit("r ~ z*x", d).fit(disp=0).predict(d)
enc = enc.assign(ipw=1/ph[d.r == 1])
print(f"7. Reponderar por x: {smf.wls('y ~ z', enc, weights=enc.ipw).fit().params['z']:.2f}")
for f in ["r ~ z + x + w", "r ~ z + x"]:
    pr = smf.probit(f, d).fit(disp=0)
    xb = pr.fittedvalues
    d["imr"] = norm.pdf(xb) / norm.cdf(xb)
    b = smf.ols("y ~ z + x + imr", d[d.r == 1]).fit().params["z"]
    print(f"8. Heckman (dos etapas), seleccion {f}: {b:.2f}")
