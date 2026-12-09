# Sesion 23. Inferencia en controles sinteticos: placebos. Lee F22_sinteticos.csv y reproduce los bloques 1, 3 y 4.
# Como synth: cada anio previo se divide por su desviacion estandar entre las unidades de esa corrida y los pesos se redondean a tres decimales.
import pandas as pd, numpy as np
from scipy.optimize import minimize
d = pd.read_csv("F22_sinteticos.csv")
Y = d.pivot(index="anio", columns="id", values="ocup")

def sintetico(tratado, donantes, ultimo_pre):
    pre = Y.index <= ultimo_pre
    sd = Y.loc[pre, [tratado] + donantes].std(axis=1)
    y1 = (Y.loc[pre, tratado] / sd).values
    Y0 = Y.loc[pre, donantes].div(sd, axis=0).values
    J = len(donantes)
    r = minimize(lambda w: ((y1 - Y0 @ w) ** 2).sum(), np.full(J, 1 / J), method="SLSQP", bounds=[(0, 1)] * J,
                 constraints={"type": "eq", "fun": lambda w: w.sum() - 1}, options={"ftol": 1e-10, "maxiter": 3000})
    assert r.success, r.message
    w = pd.Series(r.x, index=donantes).round(3)
    return w, Y[tratado] - Y[donantes] @ w

# Bloque 1. Placebos en el espacio
filas = []
for j in Y.columns:
    donantes = [k for k in Y.columns if k not in (j, 1)] if j != 1 else [k for k in Y.columns if k != 1]
    _, b = sintetico(j, donantes, 2018)
    pre = b.index <= 2018
    filas.append({"id": j, "rmspe_pre": np.sqrt((b[pre] ** 2).mean()), "rmspe_post": np.sqrt((b[~pre] ** 2).mean()), "brecha_post": b[~pre].mean()})
t = pd.DataFrame(filas)
t["razon"] = t.rmspe_post / t.rmspe_pre
t = t.sort_values("razon", ascending=False).reset_index(drop=True)
t["puesto"] = t.index + 1
print(t.round(2).to_string(index=False))
p = int(t.loc[t.id == 1, "puesto"].iloc[0])
print(f"Montana: puesto {p} de {len(t)}, valor p = {p / len(t):.3f}")
# Bloque 3. Placebo en el tiempo: fecha falsa 2014, solo datos hasta 2018
Y = Y.loc[:2018]
w, b = sintetico(1, [k for k in Y.columns if k != 1], 2013)
print(w[w > 0].to_string()); print(f"brecha promedio 2014-2018 con fecha falsa: {b[b.index >= 2014].mean():.2f}")
# Bloque 4. Dejar uno fuera: sin el departamento 15
Y = d.pivot(index="anio", columns="id", values="ocup")
w, b = sintetico(1, [k for k in Y.columns if k not in (1, 15)], 2018)
print(w[w > 0].to_string())
print(f"sin el 15: RMSPE previo {np.sqrt((b[b.index <= 2018] ** 2).mean()):.3f}, brecha promedio 2019-2024 {b[b.index >= 2019].mean():.2f}")
