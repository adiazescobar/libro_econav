# Sesion 4. Supuestos de MCO: error de medicion (datos simulados).
# Lee el CSV que crea F4_datos_y_salidas.do y reproduce sus coeficientes.
# Verdadero beta1 = 3, Var(x) = 4, varianza del error de medicion en x = 1.
d <- read.csv("F4_medicion.csv")

coef(lm(y ~ x, data = d))            # 1. x verdadero: cerca de 3
coef(lm(y ~ x_medida, data = d))     # 2. x con error: se encoge hacia 3 x 0,8 = 2,4
coef(lm(y_medida ~ x, data = d))     # 3. y con error: sigue cerca de 3

# Residuos y errores
m <- lm(y ~ x_medida, data = d)
cor(resid(m), d$x_medida)                 # 0 por construccion de MCO
cor(d$y - 5 - 3 * d$x_medida, d$x_medida) # el error de verdad si se correlaciona (-0,26)
