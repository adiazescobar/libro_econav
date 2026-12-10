# Sesion 33. Repaso: Tutorias Ya. Lee F33_tutorias.csv (exportado por F33_repaso.do) y reproduce los bloques 1-5.
# Requiere pip install statsmodels rdrobust rddensity. El bloque 6 usa la calidad y el choque: solo en el do-file.
import pandas as pd
import statsmodels.formula.api as smf
from rdrobust import rdrobust
from rddensity import rddensity
d = pd.read_csv("F33_tutorias.csv"); d["post"] = (d.anio >= 2025).astype(int)
clu = lambda f, data: smf.ols(f, data).fit(cov_type="cluster", cov_kwds={"groups": data.colegio})

# Bloque 1. Diferencias en diferencias 2x2: 2024 frente a 2025
m = clu("puntaje ~ tutoria * post", d[d.anio.isin([2024, 2025])]); print("DiD 2x2", round(m.params["tutoria:post"], 3), round(m.bse["tutoria:post"], 3))
# Bloque 2. Estudio de eventos: cada ano frente a 2024
m = clu("puntaje ~ C(anio, Treatment(2024)) * tutoria", d)
print(m.params.filter(like=":tutoria").round(3))
# Bloque 3. Promedios por grupo y ano
print(d.pivot_table("puntaje", "anio", "tutoria").round(1))
# Bloque 4. Diferencias en diferencias con base 2021-2023
m = clu("puntaje ~ tutoria * post", d[(d.anio != 2024) & (d.anio <= 2025)]); print("DiD base 2021-2023", round(m.params["tutoria:post"], 3), round(m.bse["tutoria:post"], 3))
# Bloque 5. Regresion discontinua en 2025
r = d[d.anio == 2025].copy(); r["brecha"] = 50 - r.p2024
print(rdrobust(r.puntaje, r.brecha, c=0))
print(rddensity(X=r.brecha, c=0))
