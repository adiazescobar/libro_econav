# Sesion 3. Regresion multiple y sesgo por variable omitida (base ficticia).
# Lee el CSV que crea F3_datos_y_salidas.do y reproduce sus coeficientes.
# Requiere: pip install numpy pandas statsmodels
import numpy as np
import pandas as pd
import statsmodels.formula.api as smf

d = pd.read_csv("F3_capacitacion.csv")

# MCO con matrices: beta = (X'X)^-1 X'y. Primero las cinco personas de la sesion 1.
X = np.column_stack([np.ones(5), [2, 4, 6, 8, 10]]); y = np.array([30, 28, 20, 22, 10])
print(np.linalg.inv(X.T @ X) @ X.T @ y, "\n")       # 35.8 y -2.3

larga = smf.ols("ingreso ~ capac + exper", d).fit(); print(larga.params, "\n")
corta = smf.ols("ingreso ~ capac", d).fit();         print(corta.params, "\n")
aux   = smf.ols("exper ~ capac", d).fit();           print(aux.params, "\n")

# Sesgo por variable omitida: corta = larga + b2 * delta (exacto en la muestra)
print(larga.params["capac"] + larga.params["exper"] * aux.params["capac"], "\n")

# Particion (Frisch-Waugh): la parte de capac que exper no explica
d["r_capac"] = smf.ols("capac ~ exper", d).fit().resid
print(smf.ols("ingreso ~ r_capac", d).fit().params, "\n")   # mismo 3.76

# La misma regresion larga con matrices
X = np.column_stack([np.ones(len(d)), d.capac, d.exper])
print(np.linalg.solve(X.T @ X, X.T @ d.ingreso))
