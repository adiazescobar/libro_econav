# Laboratorio de diferencias en diferencias (sesion 18): Ruta Empleo llega en dos olas. Caso ficticio.
# Primera hora: base de ejemplo. Segunda hora: cambie "ejemplo" por su version (v01, v02...).
# En VS Code, cada bloque "# %%" tiene encima "Run Cell". Paquetes: requirements.txt
# %%
import pandas as pd, numpy as np, statsmodels.api as sm
v = "ejemplo"
def twfe(d, y, X):
    """Efectos fijos de municipio y de anio (quitando la media de cada municipio); errores agrupados por municipio, como xtreg, fe."""
    Z = pd.concat([d[y], X, pd.get_dummies(d.anio, prefix="a", drop_first=True, dtype=float)], axis=1)
    Z = Z - Z.groupby(d.muni).transform("mean") + Z.mean()
    return sm.OLS(Z[y], sm.add_constant(Z.drop(columns=y))).fit(cov_type="cluster", cov_kwds={"groups": d.muni}, use_t=True)

# %% Paso 1. Abrir la base (entrada = 0: el municipio nunca recibe el programa)
d = pd.read_csv(f"ruta_empleo_did_{v}.csv")
print(d.muni.nunique(), "municipios,", d.anio.min(), "a", d.anio.max())
print(pd.crosstab(d.entrada[d.anio == 2014], d.urbano[d.anio == 2014]))

# %% Paso 2. Promedios por ola y anio
print(d.pivot_table(index="anio", columns="entrada", values="empleo").round(1))
# Entre los que nunca entran: rurales (0) y urbanos (1)
print(d[d.entrada == 0].pivot_table(index="anio", columns="urbano", values="empleo").round(1))

# %% Paso 3. Un solo numero: efectos fijos de municipio y de anio
d["d"] = ((d.entrada > 0) & (d.anio >= d.entrada)).astype(float)
r = twfe(d, "empleo", d[["d"]]); print(f"Efectos fijos: {r.params['d']:.2f} (EE {r.bse['d']:.2f})")

# %% Paso 4. Estudio de eventos: k = anios desde la entrada; referencia k = -1 (los que nunca entran van ahi)
d["k"] = np.where(d.entrada > 0, d.anio - d.entrada, -1)
ks = [k for k in range(-5, 6) if k != -1]
r = twfe(d, "empleo", pd.DataFrame({f"k{k}": (d.k == k).astype(float) for k in ks}))
for k in ks: print(f"k = {k:2d}: {r.params[f'k{k}']:5.2f}  IC [{r.conf_int().loc[f'k{k}', 0]:5.2f}; {r.conf_int().loc[f'k{k}', 1]:5.2f}]")

# %% Paso 5. Las comparaciones escondidas en el paso 3 (los pesos solo los da Stata)
m = lambda g, a0, a1: d.loc[(d.entrada == g) & d.anio.between(a0, a1), "empleo"].mean()
dd = lambda g, c, pre, post: (m(g, *post) - m(g, *pre)) - (m(c, *post) - m(c, *pre))
print(f"2016 frente a nunca: {dd(2016, 0, (2014, 2015), (2016, 2021)):.2f}")
print(f"2019 frente a nunca: {dd(2019, 0, (2014, 2018), (2019, 2021)):.2f}")
print(f"2016 frente a 2019 (antes de 2019): {dd(2016, 2019, (2014, 2015), (2016, 2018)):.2f}")
print(f"2019 frente a 2016 (los de 2016 como control): {dd(2019, 2016, (2016, 2018), (2019, 2021)):.2f}")

# %% Paso 6. Callaway-Sant'Anna: cada ola contra los que nunca entran, con el anio antes de entrar como base
w = d.pivot(index="muni", columns="anio", values="empleo")
u = d.groupby("muni")[["entrada", "urbano"]].first()
def att(g, t, con_urbano):
    cambio = w[t] - w[g - 1]
    trat, nunca = u.entrada == g, u.entrada == 0
    if not con_urbano:
        return cambio[trat].mean() - cambio[nunca].mean()
    # con urbano: a cada tratado se le resta el cambio promedio de los que nunca entran de su mismo tipo
    contra = cambio[nunca].groupby(u.urbano[nunca]).mean()
    return (cambio[trat] - u.urbano[trat].map(contra)).mean()
for con in (False, True):
    celdas = {(g, t): att(g, t, con) for g in (2016, 2019) for t in range(g, 2022)}
    # las dos olas tienen 40 municipios: el promedio simple de las celdas es el de Stata
    print(f"{'Con' if con else 'Sin'} urbano: {np.mean(list(celdas.values())):.2f}")
    if con:
        for k in range(6):
            x = [celdas[(g, g + k)] for g in (2016, 2019) if g + k <= 2021]
            print(f"   k = {k}: {np.mean(x):.2f}")

# %% Paso 7. La trampa: arreglar la tendencia urbana dentro del paso 3
UA = pd.get_dummies(d.anio, prefix="ua", drop_first=True, dtype=float).mul(d.urbano, axis=0)
r = twfe(d, "empleo", pd.concat([d[["d"]], UA], axis=1)); print(f"Efectos fijos + urbano x anio: {r.params['d']:.2f} (EE {r.bse['d']:.2f})")
