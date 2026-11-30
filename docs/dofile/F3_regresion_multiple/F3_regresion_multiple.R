# Sesion 3. Regresion multiple y sesgo por variable omitida (base ficticia).
# Lee el CSV que crea F3_datos_y_salidas.do y reproduce sus coeficientes.
d <- read.csv("F3_capacitacion.csv")

# MCO con matrices: beta = (X'X)^-1 X'y. Primero las cinco personas de la sesion 1.
X <- cbind(1, c(2, 4, 6, 8, 10)); y <- c(30, 28, 20, 22, 10)
solve(t(X) %*% X) %*% t(X) %*% y          # 35.8 y -2.3

larga <- lm(ingreso ~ capac + exper, data = d); coef(larga)
corta <- lm(ingreso ~ capac, data = d);         coef(corta)
aux   <- lm(exper ~ capac, data = d);           coef(aux)

# Sesgo por variable omitida: corta = larga + b2 * delta (exacto en la muestra)
coef(larga)["capac"] + coef(larga)["exper"] * coef(aux)["capac"]

# Particion (Frisch-Waugh): la parte de capac que exper no explica
d$r_capac <- resid(lm(capac ~ exper, data = d))
coef(lm(ingreso ~ r_capac, data = d))      # mismo 3.76 de la regresion larga

# La misma regresion larga con matrices
X <- cbind(1, d$capac, d$exper)
solve(t(X) %*% X, t(X) %*% d$ingreso)
