# Sesion 30. Un programa, varias preguntas. Lee F30_beca.csv (exportado por F30_integracion.do) y reproduce los bloques 1-4.
# Requiere pip install rdrobust linearmodels. El bloque 4 con pesos de cumplidores necesita la motivacion: solo en el do-file.
import pandas as pd
import statsmodels.formula.api as smf
from linearmodels.iv import IV2SLS
from rdrobust import rdrobust
d = pd.read_csv("F30_beca.csv"); d["elegible"] = (d.puntaje >= 60).astype(int)
rob = lambda f, data: smf.ols(f, data).fit(cov_type="HC1")

# Bloque 1. Becados frente a no becados, sin y con controles
print(rob("matricula ~ beca", d).params["beca"], rob("matricula ~ beca + puntaje + estrato_alto", d).params["beca"])
# Bloque 2. En el umbral: efecto de ofrecer la beca (forma reducida) y de recibirla (difusa)
print(rdrobust(d.matricula, d.puntaje, c=60))
print(rdrobust(d.matricula, d.puntaje, c=60, fuzzy=d.beca))
# Bloque 3. La visita, asignada aleatoriamente entre los elegibles
e = d[d.elegible == 1]
for v in ["estrato_alto", "puntaje", "beca", "matricula"]:
    m = rob(f"{v} ~ visita", e); print(v, round(m.params["visita"], 4), round(m.bse["visita"], 4))
print(IV2SLS.from_formula("matricula ~ 1 + [beca ~ visita]", e).fit(cov_type="robust").summary.tables[1])
# Bloque 4. Los parametros verdaderos (solo en la simulacion; el CSV usa puntaje redondeado)
print(d.efecto.mean(), d.efecto[d.beca == 1].mean(),
      d.efecto[(d.puntaje - 60).abs() < 1].mean(), d.efecto[(d.puntaje - 55).abs() < 1].mean())
