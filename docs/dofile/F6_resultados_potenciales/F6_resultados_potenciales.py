# Sesion 6. Resultados potenciales: lo que se ve y lo que no se ve.
# Lee el CSV que crea F6_datos_y_salidas.do. Solo en una simulacion se conocen y0 e y1 de cada persona.
# Requiere: pip install pandas statsmodels
import pandas as pd
import statsmodels.formula.api as smf

d = pd.read_csv("F6_inscritos.csv")
tau = d.y1 - d.y0

# 1. Lo que se ve
print(smf.ols("y ~ d", d).fit().params)          # diferencia de medias: 297,78

# 2. Lo que no se ve
ate, att, atu, p = tau.mean(), tau[d.d == 1].mean(), tau[d.d == 0].mean(), d.d.mean()
sesgo = d.y0[d.d == 1].mean() - d.y0[d.d == 0].mean()
print(dict(ATE=ate, ATT=att, ATU=atu, seleccion=sesgo, heterogeneos=(1 - p) * (att - atu)))
print(ate + sesgo + (1 - p) * (att - atu))       # 297,78 otra vez

# 3. Si el programa se hubiera sorteado
print(smf.ols("y_sorteo ~ z", d).fit().params)   # 140,43, cerca del ATE (148,86)
