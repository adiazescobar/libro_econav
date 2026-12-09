# Sesion 19. Emparejamiento exacto. Lee F19_emparejamiento.csv (lo exporta F19_emparejamiento.do) y reproduce los bloques 1-7.
# El error estandar de teffects (Abadie-Imbens) solo lo da Stata.
import pandas as pd, statsmodels.formula.api as smf
d = pd.read_csv("F19_emparejamiento.csv")

def att_celdas(datos, y, D):
    """Diferencia de medias dentro de cada celda educ x mujer, promediada con el numero de inscritos."""
    t = datos.groupby(["educ", "mujer", D])[y].agg(["mean", "count"]).unstack(D)
    t["dif"] = t[("mean", 1)] - t[("mean", 0)]
    t = t.dropna()                       # celdas sin inscritos o sin pareja
    return t, (t["dif"] * t[("count", 1)]).sum() / t[("count", 1)].sum()

# Bloque 1: quien se inscribe y la comparacion ingenua
print(d.pivot_table(index="educ", columns="mujer", values="d").round(2))
r = smf.ols("empleo ~ d", d).fit(cov_type="HC1"); print(f"Ingenua: {r.params['d']:.4f} (EE {r.bse['d']:.4f})")
# Bloque 2: balance
print(pd.crosstab(d.educ, d.d, normalize="columns").round(4)); print(pd.crosstab(d.mujer, d.d, normalize="columns").round(4))
# Bloques 3 y 4: dentro de celdas
t, att = att_celdas(d, "empleo", "d"); print(t.round(4)); print(f"ATT emparejamiento exacto: {att:.4f}")
# Bloque 5: regresion con celdas y sus pesos
d["celda"] = d.educ.astype(str) + "_" + d.mujer.astype(str)
r = smf.ols("empleo ~ d + C(celda)", d).fit(cov_type="HC1"); print(f"Regresion con celdas: {r.params['d']:.4f} (EE {r.bse['d']:.4f})")
c = d.groupby("celda").d.agg(["mean", "count"])
c["peso_att"] = c["count"] * c["mean"]; c["peso_reg"] = c["count"] * c["mean"] * (1 - c["mean"])
print((c[["peso_att", "peso_reg"]] / c[["peso_att", "peso_reg"]].sum()).round(4))
# Bloque 6: con edad exacta y municipio
g = d.groupby(["educ", "mujer", "edad", "muni"]).d
d["nc"] = g.transform(lambda x: (1 - x).sum())
print("celdas:", g.ngroups, " inscritos sin pareja:", int(((d.d == 1) & (d.nc == 0)).sum()))
# Bloque 7: escenario B (motivacion no observada)
r = smf.ols("empleoB ~ dB", d).fit(cov_type="HC1"); print(f"Ingenua B: {r.params['dB']:.4f}")
print(f"ATT emparejamiento exacto B: {att_celdas(d, 'empleoB', 'dB')[1]:.4f}")
