# Sesion 2. Formas funcionales con la base de inscritos (ficticia).
# Lee el mismo CSV que crea F1_datos_y_salidas.do y reproduce sus coeficientes.
d <- read.csv("F1_inscritos.csv")
d$ciudad <- factor(d$ciudad, levels = c("A", "B", "C"))   # A es la base
ocup <- subset(d, empleo == 1)                               # el ingreso solo existe para quien trabaja

coef(lm(horas ~ meses, data = d))                       # Sesion 1: pendiente
coef(lm(empleo ~ mujer, data = d))                      # 1. Dummy = diferencia de medias
tapply(d$empleo, d$mujer, mean)
coef(lm(empleo ~ meses, data = d))                      # 2. Modelo de probabilidad lineal
coef(lm(empleo ~ ciudad, data = d))                     # 3. Categorias (base A)
tapply(d$empleo, d$ciudad, mean)
coef(lm(log(ingreso) ~ meses, data = ocup))             # 4.1 Log-nivel
coef(lm(log(ingreso) ~ mujer, data = ocup))             # 4.2 Dummy con log: usar exp(b) - 1
coef(lm(horas ~ log(meses), data = d))                  # 4.3 Nivel-log
coef(lm(log(ingreso) ~ log(meses), data = ocup))        # 4.4 Log-log (elasticidad)
coef(lm(log(ingreso) ~ edad + I(edad^2), data = ocup))  # 5. Cuadratico
coef(lm(empleo ~ mujer * hijos5, data = d))             # 6.1 Dummy x dummy
coef(lm(log(ingreso) ~ meses * mujer, data = ocup))     # 6.2 Dummy x continua
coef(lm(log(ingreso) ~ meses * edad, data = ocup))      # 6.3 Continua x continua
