# Sesion 17. Cuando tendencias paralelas no es creible. Lee F17_did3.csv (lo exporta F17_did3.do) y reproduce los bloques 1-6.
import pandas as pd, numpy as np, statsmodels.api as sm, statsmodels.formula.api as smf
d = pd.read_csv("F17_did3.csv")
def ols(f, s):
    return smf.ols(f, s).fit(cov_type="cluster", cov_kwds={"groups": s.muni}, use_t=True)
def ver(r, c, nombre):
    print(f"{nombre}: {r.params[c]:.2f} (EE {r.bse[c]:.2f})")
s2 = d[d.anio.isin([2017, 2019])]
j2 = s2[s2.joven == 1]
# Bloque 1
print(pd.crosstab(d.loc[(d.anio == 2014) & (d.joven == 1), "urbano"], d.loc[(d.anio == 2014) & (d.joven == 1), "d"]))
r = ols("yA ~ d * post", j2); ver(r, "d:post", "DiD jovenes 2017-2019"); did = r.params["d:post"]
# Bloque 2: estudio de eventos con efectos fijos de municipio y anio (quitando la media de cada municipio), como xtreg, fe
j = d[d.joven == 1].reset_index(drop=True)
ks = [-4, -3, -2, 0, 1, 2]
A = pd.get_dummies(j.anio, prefix="a", drop_first=True, dtype=float)
def eventos(extra=None):
    Z = pd.concat([j.yA, pd.DataFrame({f"k{k}": ((j.d == 1) & (j.k == k)).astype(float) for k in ks}), A] + ([extra] if extra is not None else []), axis=1)
    Z = Z - Z.groupby(j.muni).transform("mean") + Z.mean()
    r = sm.OLS(Z.yA, sm.add_constant(Z.drop(columns="yA"))).fit(cov_type="cluster", cov_kwds={"groups": j.muni}, use_t=True)
    b = {k: r.params[f"k{k}"] for k in ks}; b[-1] = 0.0
    return b
b = eventos()
for k in sorted(b): print(f"k = {k:2d}: {b[k]:5.2f}")
pend = np.polyfit([-4, -3, -2, -1], [b[-4], b[-3], b[-2], b[-1]], 1)[0]
# Bloque 3: firmar y acotar el sesgo
print(f"Pendiente previa {pend:.2f}; sesgo en dos anios {2 * pend:.2f}; DiD menos sesgo {did - 2 * pend:.2f}")
print(f"Para que el efecto fuera cero: {did / 2:.2f} por anio, {did / 2 / pend:.1f} veces la de antes")
# Bloque 4: dentro de urbanos y rurales
w = d[d.joven == 1].pivot_table(index=["urbano", "anio"], columns="d", values="yA"); w["brecha"] = w[1] - w[0]; print(w.round(2))
ver(ols("yA ~ d * post", j2[j2.urbano == 1]), "d:post", "Urbanos")
ver(ols("yA ~ d * post", j2[j2.urbano == 0]), "d:post", "Rurales")
ver(ols("yA ~ d * post + urbano * post", j2), "d:post", "Con anio distinto para urbanos")
bu = eventos(A.mul(j.urbano, axis=0).add_prefix("u_"))   # efecto de anio distinto para urbanos
print("Estudio de eventos con anio distinto para urbanos:", {k: round(v, 2) for k, v in sorted(bu.items())})
# Bloque 5: escenario B
ver(ols("yB ~ d * post", j2), "d:post", "Escenario B, jovenes")
ver(ols("yB ~ d * post", s2[s2.joven == 0]), "d:post", "Escenario B, adultos")
# Bloque 6: triple diferencias
ver(ols("yB ~ d * post * joven", s2), "d:post:joven", "Triple diferencias")
