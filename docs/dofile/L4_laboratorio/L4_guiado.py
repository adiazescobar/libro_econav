# Laboratorio 4: la Beca Talento y la universidad cerca (caso ficticio). Variables instrumentales y regresion discontinua.
# Primera hora con la base de ejemplo; en la segunda, cambie "ejemplo" por su version (por ejemplo, v07).
# Antes: pip install -r requirements.txt
import pandas as pd
import statsmodels.formula.api as smf
from linearmodels.iv import IV2SLS
from rdrobust import rdrobust
from rddensity import rddensity
d = pd.read_csv("beca_universidad_ejemplo.csv")
rob = lambda f: smf.ols(f, d).fit(cov_type="HC1")

# Paso 1. La base y la regla: proporcion con beca bajo y desde 60
print(len(d)); d["elegible"] = (d.puntaje >= 60).astype(int)
print(pd.crosstab(d.elegible, d.beca, normalize="index"))
# Paso 2. Regresion discontinua difusa en 60: primera etapa, forma reducida y efecto
print(rdrobust(d.beca, d.puntaje, c=60))
print(rdrobust(d.matricula, d.puntaje, c=60))
print(rdrobust(d.matricula, d.puntaje, c=60, fuzzy=d.beca))
# Paso 3. Revisar la regresion discontinua: densidad, una caracteristica previa y un umbral falso
print(rddensity(d.puntaje, c=60).test)
print(rdrobust(d.privado, d.puntaje, c=60))
a = d[d.puntaje < 60]; print(rdrobust(a.matricula, a.puntaje, c=50))
# Paso 4. Variables instrumentales: la universidad cerca como instrumento de la matricula
print(rob("ingreso ~ matricula + urbano").summary().tables[1])
fs = rob("matricula ~ cerca + urbano"); print(fs.summary().tables[1]); print("F de la primera etapa:", fs.tvalues["cerca"] ** 2)
print(rob("ingreso ~ cerca + urbano").summary().tables[1])
print(IV2SLS.from_formula("ingreso ~ 1 + urbano + [matricula ~ cerca]", d).fit(cov_type="robust").summary.tables[1])
# Paso 5. Sin el control urbano: el instrumento y urbano estan relacionados
print(rob("cerca ~ urbano").summary().tables[1])
print(IV2SLS.from_formula("ingreso ~ 1 + [matricula ~ cerca]", d).fit(cov_type="robust").summary.tables[1])
