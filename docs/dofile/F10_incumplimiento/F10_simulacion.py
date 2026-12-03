# F10_simulacion.py
# Sesion 10: lee la muestra que exporta F10_simulacion.do (F10_simulacion.csv) y reproduce los bloques 1 a 4 y 7.
# El bloque 5 (ivregress) da el mismo coeficiente que el cociente de Wald; sus errores estandar se ven en la unidad de VI.

# %%
import pandas as pd
import statsmodels.formula.api as smf

s = pd.read_csv("F10_simulacion.csv")
ols = lambda f, data: smf.ols(f, data=data).fit(cov_type="HC1")

# %% 1. as-treated, 2. per-protocol, 3. ITT
print(ols("y ~ d", s).params["d"])
pp = s[((s.z == 1) & (s.d == 1)) | ((s.z == 0) & (s.d == 0))]
print(ols("y ~ z", pp).params["z"])
itt = ols("y ~ z", s).params["z"]; print(itt)

# %% 4. Primera etapa y Wald
fe = ols("d ~ z", s).params["z"]
print(f"Primera etapa = {fe:.4f}   ITT / primera etapa = {itt / fe:.4f}")

# %% 7. Lo que los datos dicen de cada tipo
pi_s = s.d[s.z == 0].mean(); pi_n = 1 - s.d[s.z == 1].mean(); pi_c = 1 - pi_s - pi_n
print(f"Siempre: {pi_s:.3f}   Nunca: {pi_n:.3f}   Cumplidores: {pi_c:.3f}")
print(f"Siempre, con programa: {s.y[(s.z == 0) & (s.d == 1)].mean():.1f}   Nunca, sin programa: {s.y[(s.z == 1) & (s.d == 0)].mean():.1f}")
yd, yn = s.y * s.d, s.y * (1 - s.d)
y1c = (yd[s.z == 1].mean() - yd[s.z == 0].mean()) / pi_c
y0c = (yn[s.z == 0].mean() - yn[s.z == 1].mean()) / pi_c
print(f"Cumplidores: con programa {y1c:.1f}, sin programa {y0c:.1f}, diferencia {y1c - y0c:.2f}")
