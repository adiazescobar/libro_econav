# Sesion 5. Errores estandar: clasico, robusto (HC1) y agrupado (CR1), con las formulas a mano.
# Lee los CSV del curso y reproduce los errores estandar de Stata.
# Requiere: pip install numpy pandas scipy
import numpy as np
import pandas as pd
from scipy.stats import t as dist_t


def ees(y, x, g=None):
    y = np.asarray(y, float)
    X = np.column_stack([np.ones(len(y)), np.asarray(x, float)])
    n, K = X.shape
    XtXi = np.linalg.inv(X.T @ X)
    b = XtXi @ X.T @ y
    u = y - X @ b
    clasico = (u @ u) / (n - K) * XtXi                     # sigma2 (X'X)^-1
    centro = (X * u[:, None] ** 2).T @ X                   # sum u_i^2 x_i x_i'
    robusto = n / (n - K) * XtXi @ centro @ XtXi           # HC1
    out = {"b": b[1], "clasico": np.sqrt(clasico[1, 1]), "robusto": np.sqrt(robusto[1, 1])}
    if g is not None:
        s = pd.DataFrame(X * u[:, None]).groupby(np.asarray(g)).sum().to_numpy()  # suma por grupo de x_i u_i
        G = s.shape[0]
        agrupado = G / (G - 1) * (n - 1) / (n - K) * XtXi @ (s.T @ s) @ XtXi    # CR1
        out["agrupado"] = np.sqrt(agrupado[1, 1])
    return out


# 1. Base del curso: clasico contra robusto
f1 = pd.read_csv("../F1_leer_regresion/F1_inscritos.csv")
print(ees(f1.empleo, f1.meses))   # 0,00293 y 0,00292
print(ees(f1.horas, f1.meses))    # 0,122 y 0,125

# 2. Barrios: 40 barrios de 25 personas, tratamiento por barrio
d = pd.read_csv("F5_barrios.csv")
print(ees(d.y, d.trat, d.barrio))  # b 1,755; clasico 0,287; robusto 0,287; agrupado 0,729

# 3. 1.000 muestras: cuantas veces el IC al 95% contiene el 2
# (otro generador aleatorio: las proporciones se parecen a las de Stata, no son identicas)
rng = np.random.default_rng(20270106)
barrio = np.repeat(np.arange(40), 25)


def una(porpersona=False):
    v = rng.normal(0, 2, 40)[barrio]
    trat = rng.permutation(np.repeat([0, 1], 500)) if porpersona else rng.permutation(np.repeat([0, 1], 20))[barrio]
    y = 10 + 2 * trat + v + rng.normal(0, 4, 1000)
    e = ees(y, trat, barrio)
    return (abs(e["b"] - 2) <= dist_t.ppf(.975, 998) * e["clasico"],
            abs(e["b"] - 2) <= dist_t.ppf(.975, 39) * e["agrupado"])


print(np.mean([una() for _ in range(1000)], axis=0))                # clasico cerca de 0,57; agrupado cerca de 0,95
print(np.mean([una(porpersona=True) for _ in range(1000)], axis=0))  # cerca de 0,95 y 0,95
