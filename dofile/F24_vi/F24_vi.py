# Sesion 24. Variables instrumentales. Lee F24_vi.csv (exportado por F24_vi.do) y reproduce los bloques 1-6.
import pandas as pd
import statsmodels.formula.api as smf
from linearmodels.iv import IV2SLS
d = pd.read_csv("F24_vi.csv")

# Bloque 1. MCO. Solo porque simulamos podemos ver la motivacion
print(d.groupby("d").motivado.mean())
for f in ["empleo ~ d", "empleo ~ d + urbano"]:
    print(smf.ols(f, d).fit(cov_type="HC1").summary().tables[1])
# Bloque 2. Primera etapa
pe = smf.ols("d ~ cerca + urbano", d).fit(cov_type="HC1"); print(pe.summary().tables[1])
print("F de la primera etapa =", round(pe.tvalues["cerca"] ** 2, 1))
# Bloque 3. Forma reducida
fr = smf.ols("empleo ~ cerca + urbano", d).fit(cov_type="HC1"); print(fr.summary().tables[1])
# Bloque 4. VI = forma reducida / primera etapa; ivregress robust usa HC0
print("forma reducida / primera etapa =", round(fr.params["cerca"] / pe.params["cerca"], 4))
print(IV2SLS.from_formula("empleo ~ 1 + urbano + [d ~ cerca]", d).fit(cov_type="robust").summary.tables[1])
# Bloque 5. Sin controlar por lo urbano
print((100 * pd.crosstab(d.urbano, d.cerca, normalize="index")).round(2))
print(IV2SLS.from_formula("empleo ~ 1 + [d ~ cerca]", d).fit(cov_type="robust").summary.tables[1])
# Bloque 6. Dos etapas a mano: mismo coeficiente, error estandar equivocado
d["dhat"] = pe.fittedvalues
print(smf.ols("empleo ~ dhat + urbano", d).fit(cov_type="HC1").summary().tables[1])
