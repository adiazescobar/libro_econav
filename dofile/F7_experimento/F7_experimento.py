# Sesion 7. Analisis del experimento de palabras (mismo CSV que lee F7_experimento.do).
# D = 1: lista con definiciones; D = 0: texto que usa las palabras. Resultado: aciertos (0 a 6).
# Requiere: pip install pandas statsmodels scipy
import pandas as pd
import statsmodels.formula.api as smf
from scipy import stats

d = pd.read_csv("F7_experimento.csv")
d.columns = ["usuario", "nombre", "libros_r", "econ_r"] + [f"p{j}" for j in range(1, 7)] + ["D", "aciertos"]
d["libros"] = d.libros_r.map({"a": 0, "b": 1, "c": 2, "d": 3})
d["econ"] = (d.econ_r == "a").astype(int)
print(d.D.value_counts())

# 1. Balance
for v in ["libros", "econ"]:
    print(v, stats.ttest_ind(d.loc[d.D == 1, v], d.loc[d.D == 0, v]))
m0 = smf.ols("D ~ libros + econ", d).fit(cov_type="HC1", use_t=True)
print(m0.f_test("libros = 0, econ = 0"))  # prueba conjunta

# 2. El efecto
print(d.groupby("D").aciertos.mean())
print(smf.ols("aciertos ~ D", d).fit(cov_type="HC1", use_t=True).summary().tables[1])
print(smf.ols("aciertos ~ D + libros + econ", d).fit(cov_type="HC1", use_t=True).summary().tables[1])
