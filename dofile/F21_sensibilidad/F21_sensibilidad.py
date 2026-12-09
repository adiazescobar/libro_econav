# Sesion 21. Diagnostico y sensibilidad. Lee F21_sensibilidad.csv (lo exporta F21_sensibilidad.do) y reproduce los bloques 1-6.
# Los errores estandar de teffects solo los da Stata.
import pandas as pd, numpy as np, statsmodels.formula.api as smf
d = pd.read_csv("F21_sensibilidad.csv")
X = "educ + edad + meses + mujer"
def ipw(y, t, x=X):
    ps = smf.logit(f"{t} ~ {x}", d).fit(disp=0).predict(d)
    w = np.where(d[t] == 1, 1, ps / (1 - ps))
    return smf.wls(f"{y} ~ {t}", d, weights=w).fit().params[t], ps, w
# Bloque 1. IPW en los dos escenarios
for e in "AB": print(f"IPW {e}: {ipw('empleo' + e, 'd' + e)[0]:.4f}")
# Bloque 2. Placebo con el empleo del anio anterior
for e in "AB": print(f"Placebo {e}: {ipw('previo', 'd' + e)[0]:.4f}")
# Bloque 3. Empleo previo en el score
print(f"B con previo en el score: {ipw('empleoB', 'dB', X + ' + previo')[0]:.4f}")
# Bloque 4. IPWRA: regresion del resultado en los no inscritos, ponderada, predicha para los inscritos
_, ps, w = ipw("empleoB", "dB")
c = d.dB == 0
m0 = smf.wls(f"empleoB ~ {X}", d[c], weights=w[c]).fit()
t = d[d.dB == 1]
print(f"IPWRA B: {(t.empleoB - m0.predict(t)).mean():.4f}")
# Bloque 5. De donde sale el sesgo en B
m1 = d.motivado[d.dB == 1].mean(); m0b = np.average(d.motivado[c], weights=w[c])
print(f"motivados: inscritos {m1:.3f}  no inscritos ponderados {m0b:.3f}  brecha {m1 - m0b:.3f}  sesgo aprox {0.20 * (m1 - m0b):.4f}")
# Bloque 6. Sensibilidad en A
ipwA = ipw("empleoA", "dA")[0]
for g in [.1, .2, .3, .5]: print(f"brecha {g}: la variable tendria que subir el empleo {100 * ipwA / g:.1f} puntos")
print(smf.ols(f"empleoA ~ {X}", d[d.dA == 0]).fit().params[["educ", "meses"]].round(4))
print(d.groupby("dA")[["educ", "meses"]].mean().round(2))
