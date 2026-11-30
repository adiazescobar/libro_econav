# Sesion 2. Formas funcionales con la base de inscritos (ficticia).
# Lee el mismo CSV que crea F1_datos_y_salidas.do y reproduce sus coeficientes.
# Requiere: pip install pandas statsmodels
import numpy as np
import pandas as pd
import statsmodels.formula.api as smf

d = pd.read_csv("F1_inscritos.csv")
ocup = d[d.empleo == 1]  # el ingreso solo existe para quien trabaja

def coef(formula, datos):
    print(formula)
    print(smf.ols(formula, data=datos).fit().params.round(7), "\n")

coef("horas ~ meses", d)                                         # Sesion 1: pendiente
coef("empleo ~ mujer", d)                                        # 1. Dummy = diferencia de medias
print(d.groupby("mujer").empleo.mean(), "\n")
coef("empleo ~ meses", d)                                        # 2. Modelo de probabilidad lineal
coef("empleo ~ C(ciudad, Treatment('A'))", d)                    # 3. Categorias (base A)
coef("np.log(ingreso) ~ meses", ocup)                            # 4.1 Log-nivel
coef("np.log(ingreso) ~ mujer", ocup)                            # 4.2 Dummy con log: usar exp(b) - 1
coef("horas ~ np.log(meses)", d)                                 # 4.3 Nivel-log
coef("np.log(ingreso) ~ np.log(meses)", ocup)                    # 4.4 Log-log (elasticidad)
coef("np.log(ingreso) ~ edad + I(edad**2)", ocup)                # 5. Cuadratico
coef("empleo ~ mujer * hijos5", d)                               # 6.1 Dummy x dummy
coef("np.log(ingreso) ~ meses * mujer", ocup)                    # 6.2 Dummy x continua
coef("np.log(ingreso) ~ meses * edad", ocup)                     # 6.3 Continua x continua
