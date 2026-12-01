# Sesion 4. Supuestos de MCO: error de medicion (datos simulados).
# Lee el CSV que crea F4_datos_y_salidas.do y reproduce sus coeficientes.
# Verdadero beta1 = 3, Var(x) = 4, varianza del error de medicion en x = 1.
# Requiere: pip install numpy pandas statsmodels
import numpy as np
import pandas as pd
import statsmodels.formula.api as smf

d = pd.read_csv("F4_medicion.csv")

print(smf.ols("y ~ x", d).fit().params, "\n")          # 1. x verdadero: cerca de 3
print(smf.ols("y ~ x_medida", d).fit().params, "\n")   # 2. x con error: hacia 2,4
print(smf.ols("y_medida ~ x", d).fit().params, "\n")   # 3. y con error: cerca de 3

# Residuos y errores
m = smf.ols("y ~ x_medida", d).fit()
print(np.corrcoef(m.resid, d.x_medida)[0, 1])                   # 0 por construccion
print(np.corrcoef(d.y - 5 - 3 * d.x_medida, d.x_medida)[0, 1])  # -0,26
