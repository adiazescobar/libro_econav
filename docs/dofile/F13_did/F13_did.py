# Sesion 13. Diferencias en diferencias. Lee F13_did.csv (lo exporta F13_did.do) y reproduce los bloques 1-5.
import pandas as pd, statsmodels.formula.api as smf
d = pd.read_csv("F13_did.csv")
med = lambda y, g, trat, a: d.loc[(d[g] == trat) & (d.anio == a), y].mean()
# Bloques 1 y 2
t1, t0, c1, c0 = med("yA", "dA", 1, 2019), med("yA", "dA", 1, 2017), med("yA", "dA", 0, 2019), med("yA", "dA", 0, 2017)
print(f"Medias: sin programa {c0:.2f} -> {c1:.2f}; con programa {t0:.2f} -> {t1:.2f}")
print(f"Con-sin 2019 {t1 - c1:.2f}; antes-despues {t1 - t0:.2f}; DiD {(t1 - t0) - (c1 - c0):.2f}")
# Bloque 3: regresion con interaccion, errores agrupados por municipio
s = d[d.anio.isin([2017, 2019])]
print(smf.ols("yA ~ dA * post", s).fit(cov_type="cluster", cov_kwds={"groups": s.muni}, use_t=True).summary().tables[1])
# Bloques 4 y 5: medias por anio y brecha
for g in ["A", "B"]:
    w = d.pivot_table(index="anio", columns="d" + g, values="y" + g)
    w["brecha"] = w[1] - w[0]
    print(w.round(2))
for base in [2017, 2016]:
    s = d[d.anio.isin([base, 2019])]
    r = smf.ols("yB ~ dB * post", s).fit(cov_type="cluster", cov_kwds={"groups": s.muni}, use_t=True)
    print(f"Escenario B, base {base}: DiD {r.params['dB:post']:.2f} (EE {r.bse['dB:post']:.2f})")
