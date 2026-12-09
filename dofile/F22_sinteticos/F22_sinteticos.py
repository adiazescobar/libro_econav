# Sesion 22. Controles sinteticos. Lee F22_sinteticos.csv (lo exporta F22_sinteticos.do) y reproduce los bloques 1-4.
# Los pesos minimizan el error al cuadrado de 2008-2018 con pesos no negativos que suman 1. Como synth, cada anio se divide
# antes por su desviacion estandar entre los 21 departamentos (customV iguales).
import pandas as pd, numpy as np, statsmodels.formula.api as smf
from scipy.optimize import minimize
d = pd.read_csv("F22_sinteticos.csv")
m = d[d.montana == 1]
# Bloque 1. Antes y despues en Montana
print(f"Montana antes-despues: {m[m.post == 1].ocup.mean() - m[m.post == 0].ocup.mean():.2f}")
# Bloque 2. Diferencias en diferencias contra el promedio de los 20
print(f"DiD: {smf.ols('ocup ~ montana * post', d).fit().params['montana:post']:.4f}")
Y = d.pivot(index="anio", columns="id", values="ocup")
print((Y[1] - Y.drop(columns=1).mean(axis=1)).round(2).to_string())
# Bloque 3. Control sintetico
pre = Y.index <= 2018
sd = Y.loc[pre].std(axis=1)
y1, Y0 = (Y.loc[pre, 1] / sd).values, Y.loc[pre].drop(columns=1).div(sd, axis=0).values
J = Y0.shape[1]
r = minimize(lambda w: ((y1 - Y0 @ w) ** 2).sum(), np.full(J, 1 / J), method="SLSQP",
             bounds=[(0, 1)] * J, constraints={"type": "eq", "fun": lambda w: w.sum() - 1},
             options={"ftol": 1e-14, "maxiter": 2000})
w = pd.Series(r.x, index=Y.drop(columns=1).columns).round(3)   # synth arma la serie con los pesos a tres decimales
print(w[w > 0.001].round(3).to_string())
# Bloque 4. Brecha antes y despues
sint = Y.drop(columns=1) @ w
brecha = Y[1] - sint
print(pd.DataFrame({"montana": Y[1], "sintetica": sint, "brecha": brecha}).round(2).to_string())
print(f"RMSPE antes: {np.sqrt((brecha[pre] ** 2).mean()):.3f}   brecha promedio 2019-2024: {brecha[~pre].mean():.2f}")
