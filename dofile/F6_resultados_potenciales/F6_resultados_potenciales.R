# Sesion 6. Resultados potenciales: lo que se ve y lo que no se ve.
# Lee el CSV que crea F6_datos_y_salidas.do. Solo en una simulacion se conocen y0 e y1 de cada persona.
d <- read.csv("F6_inscritos.csv")
tau <- d$y1 - d$y0

# 1. Lo que se ve
coef(lm(y ~ d, data = d))                     # diferencia de medias: 297,78

# 2. Lo que no se ve
ate <- mean(tau); att <- mean(tau[d$d == 1]); atu <- mean(tau[d$d == 0]); p <- mean(d$d)
sesgo <- mean(d$y0[d$d == 1]) - mean(d$y0[d$d == 0])
c(ATE = ate, ATT = att, ATU = atu, seleccion = sesgo, heterogeneos = (1 - p) * (att - atu))
ate + sesgo + (1 - p) * (att - atu)           # 297,78 otra vez

# 3. Si el programa se hubiera sorteado
coef(lm(y_sorteo ~ z, data = d))              # 140,43, cerca del ATE (148,86)
