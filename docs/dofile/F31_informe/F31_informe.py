# Sesion 31. Revisar un informe con las cuatro preguntas. Lee F31_primer_empleo.csv (exportado por F31_informe.do).
# Requiere pip install statsmodels linearmodels. El bloque 6 necesita variables que solo existen en la simulacion: solo en el do-file.
import numpy as np
import pandas as pd
import statsmodels.formula.api as smf
from linearmodels.iv import IV2SLS
d = pd.read_csv("F31_primer_empleo.csv")
def rob(f, data, v):
    m = smf.ols(f, data).fit(cov_type="HC1"); return round(m.params[v], 4), round(m.bse[v], 4)
def clu(f, data, v):
    m = smf.ols(f, data).fit(cov_type="cluster", cov_kwds={"groups": data.municipio}); return round(m.params[v], 4), round(m.bse[v], 4)

# Bloque 1. Lo que dice el informe (afirmacion A): participantes frente a no participantes
print("A", rob("empleo ~ participa", d, "participa"))
# Bloque 2. La comparacion que permite la asignacion aleatoria: municipios con y sin oferta
print("balance educ", clu("educ ~ oferta", d, "oferta"))
print("ITT robusto", rob("empleo ~ oferta", d, "oferta"), "agrupado", clu("empleo ~ oferta", d, "oferta"))
# Bloque 3. Participar: ITT dividido por cuanto sube la participacion (afirmacion B)
print("participacion", clu("participa ~ oferta", d, "oferta"))
vi = IV2SLS.from_formula("empleo ~ 1 + [participa ~ oferta]", d).fit(cov_type="clustered", clusters=d.municipio)
print("VI", round(vi.params["participa"], 4), round(vi.std_errors["participa"], 4))
# Bloque 4. Salario entre quienes trabajan (afirmacion C)
s = d[d.empleo == 1]
print("salario robusto", rob("salario ~ oferta", s, "oferta"), "agrupado", clu("salario ~ oferta", s, "oferta"))
# Bloque 5. Cotas de Lee: suponer que la oferta no saca a nadie del empleo
q1, q0 = d.empleo[d.oferta == 1].mean(), d.empleo[d.oferta == 0].mean()
p = (q1 - q0) / q1; m0 = s.salario[s.oferta == 0].mean()
w1 = s.salario[s.oferta == 1].to_numpy()
lo, hi = np.quantile(w1, [p, 1 - p], method="inverted_cdf")
print(f"Recortar {p:.3f}. Lee: [{w1[w1 <= hi].mean() - m0:.0f}, {w1[w1 >= lo].mean() - m0:.0f}]")
