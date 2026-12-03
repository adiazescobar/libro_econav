# Sesion 16. DiD con muchos anios. Lee F16_twfe.csv (lo exporta F16_twfe.do) y reproduce los bloques 1-6.
import pandas as pd, numpy as np, statsmodels.api as sm
d = pd.read_csv("F16_twfe.csv")

def twfe(y, X):
    """Efectos fijos de municipio y anio (quitando la media de cada municipio); errores agrupados por municipio, como xtreg, fe."""
    Z = pd.concat([d[y], X, pd.get_dummies(d.anio, prefix="a", drop_first=True, dtype=float)], axis=1)
    Z = Z - Z.groupby(d.muni).transform("mean") + Z.mean()
    return sm.OLS(Z[y], sm.add_constant(Z.drop(columns=y))).fit(cov_type="cluster", cov_kwds={"groups": d.muni}, use_t=True)

# Bloque 1: medias por grupo y anio
print(d.pivot_table(index="anio", columns="cohorte", values="yD").round(2))
# Bloque 2: efecto constante
r = twfe("yC", d[["d"]]); print(f"Escenario C: {r.params['d']:.2f} (EE {r.bse['d']:.2f})")
# Bloque 3: estudio de eventos, referencia k = -1 (los que nunca entran tambien)
ks = [k for k in range(-5, 6) if k != -1]
E = pd.DataFrame({f"k{k}": (d.k == k).astype(float) for k in ks})
r = twfe("yD", E)
for k in ks: print(f"k = {k:2d}: {r.params[f'k{k}']:5.2f}  IC [{r.conf_int().loc[f'k{k}', 0]:5.2f}; {r.conf_int().loc[f'k{k}', 1]:5.2f}]")
# Bloque 4: un solo numero
r = twfe("yD", d[["d"]]); print(f"Escenario D, efectos fijos: {r.params['d']:.2f} (EE {r.bse['d']:.2f})")
# Bloque 5: las cuatro comparaciones 2x2 (los pesos solo los da Stata)
m = lambda g, a0, a1: d.loc[(d.cohorte == g) & d.anio.between(a0, a1), "yD"].mean()
dd = lambda g, c, pre, post: (m(g, *post) - m(g, *pre)) - (m(c, *post) - m(c, *pre))
print(f"2016 frente a nunca: {dd(2016, 0, (2014, 2015), (2016, 2021)):.2f}")
print(f"2019 frente a nunca: {dd(2019, 0, (2014, 2018), (2019, 2021)):.2f}")
print(f"2016 frente a 2019 (antes de 2019): {dd(2016, 2019, (2014, 2015), (2016, 2018)):.2f}")
print(f"2019 frente a 2016 (los de 2016 como control): {dd(2019, 2016, (2016, 2018), (2019, 2021)):.2f}")
# Bloque 6: cada grupo contra los que nunca entran, con el anio antes de entrar como base (Callaway y Sant'Anna)
att = {(g, t): dd(g, 0, (g - 1, g - 1), (t, t)) for g in (2016, 2019) for t in range(g, 2022)}
print(f"Un numero: {np.mean(list(att.values())):.2f}")   # los dos grupos tienen 50 municipios: promedio simple de las celdas
for k in range(6):
    v = [att[(g, g + k)] for g in (2016, 2019) if g + k <= 2021]
    print(f"k = {k}: {np.mean(v):.2f}  ({len(v)} grupo{'s' if len(v) > 1 else ''})")
